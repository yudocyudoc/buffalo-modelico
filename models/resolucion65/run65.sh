#!/usr/bin/env bash
set -euo pipefail
MOD=$(realpath "$1"); CORE=$(realpath "$2"); TRANS=$(realpath "$3"); SRC=$(realpath "$4"); OUT=$(realpath -m "$5")
mkdir -p "$OUT"
for caso in ${CASOS:-vivo-reforma vivo-roma vivo-del-valle vivo-hospital vivo-universitaria}; do
 case "$caso" in
 vivo-reforma) n2=3; n4=1;; vivo-roma) n2=3; n4=4;; vivo-del-valle) n2=4; n4=3;;
 vivo-hospital) n2=4; n4=0;; vivo-universitaria) n2=2; n4=3;; *) exit 1;;
 esac
 test -f "$SRC/$caso/PREFIJO_OK"
 for mes in ${MESES:-01}; do
  dir="$OUT/$caso/$mes"; mkdir -p "$dir"
  D=$(date -d "2024-$mes-01 +1 month -1 day" +%d); D=$((10#$D))
  wA=$(date -d "2024-$mes-01" +%u); wA=$((wA-1))
  wB=$(date -d "2025-$mes-01" +%u); wB=$((wB-1))
  bash "$TRANS/transportar64.sh" "$SRC/$caso" "$dir" "$mes" "$D"
  (
  cd "$dir"
  rm -f entradas_*.txt *.dat evaluacion.csv diagnostico.csv prep_res.csv
  n=$(cat n.txt)
  cat > prep.mos <<MOS
loadModel(Modelica,{"4.0.0"});
loadFile("$MOD/Preparar65.mo"); getErrorString();
loadString("model Datos extends Preparar65.Preparacion(n=$n,D=$D); end Datos;");
getErrorString();
simulate(Datos,stopTime=1,numberOfIntervals=1,fileNamePrefix="prep"); getErrorString();
MOS
  timeout --kill-after=10s 180s omc prep.mos > prep.log 2>&1
  grep -q PREPARACION_DS_OK prep.log || { tail -c 12000 prep.log; exit 1; }
  test "$(grep -c MASA65_OK prep.log)" = 4 || { tail -c 12000 prep.log; exit 1; }
  grep MASA65_OK prep.log
  for modo in 900 300 60 30; do
    cat > sim.mos <<MOS
loadModel(Modelica,{"4.0.0"});
loadFile("$CORE/Salon63DS.mo"); getErrorString();
loadFile("$TRANS/Transferencia64.mo"); getErrorString();
loadString("model Corrida extends Transferencia64.Mes(N2=$n2,N4=$n4,fuente=\"entradas_$modo.txt\",salida=\"$modo.dat\"); end Corrida;");
getErrorString(); checkModel(Corrida); getErrorString();
simulate(Corrida,stopTime=$((D*86400)),numberOfIntervals=$((D*96)),tolerance=1e-6,method="dassl",fileNamePrefix="mes",variableFilter="time|z.*|negocio.balanceGrupos"); getErrorString();
MOS
    rm -f mes_res.mat
    timeout --kill-after=10s 420s omc sim.mos > "sim_$modo.log" 2>&1
    grep -q MES64_OK "sim_$modo.log" && test -s "$modo.dat" && test "$(wc -l < "$modo.dat")" = "$D" || { tail -c 12000 "sim_$modo.log"; exit 1; }
    echo "$caso $mes $modo $(grep MES64_OK "sim_$modo.log")"
  done
  cat > eval.mos <<MOS
loadModel(Modelica,{"4.0.0"});
loadFile("$TRANS/Transferencia64.mo"); getErrorString();
loadFile("$MOD/Resolucion65.mo"); getErrorString();
loadString("model Evaluar extends Resolucion65.Evaluacion(D=$D); end Evaluar;");
getErrorString();
simulate(Evaluar,stopTime=1,numberOfIntervals=1,fileNamePrefix="eval"); getErrorString();
MOS
  timeout --kill-after=10s 90s omc eval.mos > eval.log 2>&1
  grep -q EVAL65_OK eval.log && test -s evaluacion.csv || { tail -c 12000 eval.log; exit 1; }
  echo "=== $caso $mes ==="; cat evaluacion.csv diagnostico.csv; grep CONTROL65 eval.log
  )
 done
done
