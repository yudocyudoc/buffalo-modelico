#!/usr/bin/env bash
set -euo pipefail
MOD=$(realpath "$1"); CORE=$(realpath "$2"); TRANS=$(realpath "$3"); RES=$(realpath "$4"); SRC=$(realpath "$5"); OUT=$(realpath -m "$6")
mkdir -p "$OUT"
for caso in ${CASOS:-vivo-reforma vivo-roma vivo-del-valle vivo-hospital vivo-universitaria}; do
 case "$caso" in
 vivo-reforma) n2=3; n4=1;; vivo-roma) n2=3; n4=4;; vivo-del-valle) n2=4; n4=3;;
 vivo-hospital) n2=4; n4=0;; vivo-universitaria) n2=2; n4=3;; *) exit 1;;
 esac
 test -f "$SRC/$caso/OBS_M01_OK"
 dir="$OUT/$caso"; mkdir -p "$dir"
 (cd "$dir"; rm -f *.dat entradas_*.txt *.csv)
 bash "$TRANS/transportar64.sh" "$SRC/$caso" "$dir" 01 31
 bash "$MOD/transportar_m01.sh" "$SRC/$caso" "$dir"
 (
 cd "$dir"
 n=$(cat n.txt)
 cat > prep.mos <<MOS
loadModel(Modelica,{"4.0.0"});
loadFile("$RES/Preparar65.mo"); getErrorString();
loadString("model Datos extends Preparar65.Preparacion(n=$n,D=31); end Datos;");
getErrorString();
simulate(Datos,stopTime=1,numberOfIntervals=1,fileNamePrefix="prep"); getErrorString();
MOS
 timeout --kill-after=10s 180s omc prep.mos > prep.log 2>&1
 grep -q PREPARACION_DS_OK prep.log && test -s entradas_300.txt || { tail -c 12000 prep.log; exit 1; }
 cat > reparto.mos <<MOS
loadModel(Modelica,{"4.0.0"});
loadFile("$CORE/Salon63DS.mo"); getErrorString();
loadFile("$TRANS/Transferencia64.mo"); getErrorString();
loadFile("$MOD/M01.mo"); getErrorString();
simulate(M01.Preparar,stopTime=1,numberOfIntervals=1,fileNamePrefix="prep2"); getErrorString();
MOS
 timeout --kill-after=10s 180s omc reparto.mos > reparto.log 2>&1
 grep REPARTO_M01_OK reparto.log || { tail -c 12000 reparto.log; exit 1; }
 for modo in POS sensor; do
  fuente=entradas_300.txt; [ "$modo" = POS ] || fuente=entradas_sensor.txt
  cat > sim.mos <<MOS
loadModel(Modelica,{"4.0.0"});
loadFile("$CORE/Salon63DS.mo"); getErrorString();
loadFile("$TRANS/Transferencia64.mo"); getErrorString();
loadFile("$MOD/M01.mo"); getErrorString();
loadString("model Corrida extends M01.FotoMes(N2=$n2,N4=$n4,fuente=\"$fuente\",salida=\"$modo.dat\",fotos=\"fotos_$modo.dat\"); end Corrida;");
getErrorString(); checkModel(Corrida); getErrorString();
simulate(Corrida,stopTime=2678400,numberOfIntervals=8928,tolerance=1e-6,method="dassl",fileNamePrefix="mes",variableFilter="time|negocio.balanceGrupos"); getErrorString();
MOS
  rm -f mes_res.mat
  timeout --kill-after=10s 420s omc sim.mos > "sim_$modo.log" 2>&1
  grep -q MES64_OK "sim_$modo.log" && grep -q FOTOS_M01_OK "sim_$modo.log" && test "$(wc -l < "fotos_$modo.dat")" = 8928 && test "$(wc -l < "$modo.dat")" = 31 || { tail -c 12000 "sim_$modo.log"; exit 1; }
  echo "$caso $modo $(grep MES64_OK "sim_$modo.log")"
 done
 cat > eval.mos <<MOS
loadModel(Modelica,{"4.0.0"});
loadFile("$CORE/Salon63DS.mo"); getErrorString();
loadFile("$TRANS/Transferencia64.mo"); getErrorString();
loadFile("$MOD/M01.mo"); getErrorString();
simulate(M01.Evaluacion,stopTime=1,numberOfIntervals=1,fileNamePrefix="eval"); getErrorString();
MOS
 timeout --kill-after=10s 180s omc eval.mos > eval.log 2>&1
 grep -q EVAL_M01_OK eval.log && test -s colas.csv && test -s diario.csv || { tail -c 12000 eval.log; exit 1; }
 echo "=== $caso ==="; cat colas.csv diario.csv; grep -E 'MEDICION_M01|ESPERA_M01' eval.log
 )
done
