#!/usr/bin/env bash
set -euo pipefail
W=$(realpath "$1"); SRC=$(realpath "$2"); OUT=$(realpath -m "$3")
mkdir -p "$OUT/control"
cd "$OUT/control"
cat > control.mos <<MOS
loadModel(Modelica,{"4.0.0"});
getErrorString();
loadFile("$W/Salon63DS.mo");
getErrorString();
checkModel(Salon63DS.Control);
getErrorString();
simulate(Salon63DS.Control,stopTime=14400,numberOfIntervals=240,tolerance=1e-7,outputFormat="csv",fileNamePrefix="control");
getErrorString();
MOS
rm -f control_res.csv
timeout --kill-after=10s 180s omc control.mos > control.log 2>&1
test -s control_res.csv && grep -q CONTROL_DS_OK control.log || { tail -c 10000 control.log; exit 1; }
grep CONTROL_DS_OK control.log
for caso in ${CASOS:-vivo-reforma vivo-roma vivo-del-valle vivo-hospital vivo-universitaria}; do
 case "$caso" in
 vivo-reforma) n2=3; n4=1;;
 vivo-roma) n2=3; n4=4;;
 vivo-del-valle) n2=4; n4=3;;
 vivo-hospital) n2=4; n4=0;;
 vivo-universitaria) n2=2; n4=3;;
 *) echo "Caso desconocido $caso"; exit 1;;
 esac
 dir="$OUT/$caso"; mkdir -p "$dir"
 bash "$W/transportar63.sh" "$SRC/$caso" "$dir"
 (
 cd "$dir"
 n=$(cat n.txt); rm -f demanda.txt observado.csv prep_res.csv resumen.csv
 cat > prep.mos <<MOS
loadModel(Modelica,{"4.0.0"});
getErrorString();
loadFile("$W/Preparar63DS.mo");
getErrorString();
loadString("model Datos extends Preparar63DS.Preparacion(n=$n); end Datos;");
getErrorString();
simulate(Datos,stopTime=1,numberOfIntervals=1,outputFormat="csv",fileNamePrefix="prep");
getErrorString();
MOS
 timeout --kill-after=10s 180s omc prep.mos > prep.log 2>&1
 test -s demanda.txt && grep -q PREPARACION_DS_OK prep.log || { tail -c 10000 prep.log; exit 1; }
 # El motor se compila una vez; OMC integra las ecuaciones por cada conjunto de parametros.
 cat > construir.mos <<MOS
loadModel(Modelica,{"4.0.0"});
getErrorString();
loadFile("$W/Salon63DS.mo");
getErrorString();
checkModel(Salon63DS.Experimento);
getErrorString();
buildModel(Salon63DS.Experimento,stopTime=7257600,numberOfIntervals=8064,tolerance=1e-6,method="dassl",outputFormat="csv",fileNamePrefix="ds",variableFilter="time|ventas.*|entregas.*|espera.*|negocio.salon.libres.*|negocio.salon.ocupadas.*|negocio.salon.sucias.*|negocio.demanda.clientes|negocio.demanda.esperaRecordada|negocio.balanceGrupos|negocio.servicio.esperaCaja|negocio.servicio.esperaBarra");
getErrorString();
MOS
 rm -f ds
 timeout --kill-after=10s 180s omc construir.mos > construir.log 2>&1
 test -x ds || { tail -c 12000 construir.log; exit 1; }
 echo "periodo,escenario,partidas,oportunidades,entregas,sin_mesa,sin_mesa_grande,no_forma,abandona,salon,recambios,limpieza_labor_min,ocupacion_mesa_min,sucias_mesa_min,cola_caja_actividad_min,cola_barra_actividad_min,espera_proxy_min,ingreso_proxy" > resumen.csv
 run() {
   local esc=$1 k=$2 ajuste=$3 tag=$4 log="run_$4.log"
   echo "== $caso $tag =="
   timeout --kill-after=10s 120s ./ds "-override=N2=$n2,N4=$n4,k=$k,esc=$esc,ajuste=$ajuste" "-r=$tag.csv" > "$log" 2>&1 || { tail -c 10000 "$log"; exit 1; }
   grep -q SALON_DS_OK "$log" && test -s "$tag.csv" || { tail -c 10000 "$log"; exit 1; }
   grep SALON_DS_OK "$log"
 }
 run 1 0 true ajuste
 for esc in ${ESCENARIOS:-1 2 3 4 5 6}; do
   for ((k=0;k<=n4;k++)); do run "$esc" "$k" false "e${esc}_k${k}"; done
 done
 echo "=== $caso ==="
 cat observado.csv resumen.csv
 )
done
