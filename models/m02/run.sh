#!/usr/bin/env bash
set -euo pipefail
MOD=$(realpath "$1"); SRC=$(realpath "$2"); OUT=$(realpath -m "$3")
mkdir -p "$OUT/control"
(
cd "$OUT/control"
cat > control.mos <<MOS
loadModel(Modelica,{"4.0.0"});
loadFile("$MOD/M02.mo"); getErrorString();
checkModel(M02.Control); getErrorString();
simulate(M02.Control,stopTime=300,numberOfIntervals=300,tolerance=1e-8); getErrorString();
MOS
timeout --kill-after=10s 180s omc control.mos > control.log 2>&1
grep CONTROL_M02_OK control.log || { tail -c 12000 control.log; exit 1; }
)
for caso in ${CASOS:-vivo-reforma vivo-roma vivo-del-valle vivo-hospital vivo-universitaria}; do
 dir="$OUT/$caso"; mkdir -p "$dir"
 bash "$MOD/transportar.sh" "$SRC/$caso" "$dir/ajuste.dat" 2024-01
 (
 cd "$dir"
 rm -f parametros.dat conversion.dat
 cat > ajustar.mos <<MOS
loadModel(Modelica,{"4.0.0"});
loadFile("$MOD/M02.mo"); getErrorString();
simulate(M02.Preparacion,stopTime=1,numberOfIntervals=1); getErrorString();
MOS
 timeout --kill-after=10s 180s omc ajustar.mos > ajustar.log 2>&1
 grep AJUSTE_M02 ajustar.log || { tail -c 12000 ajustar.log; exit 1; }
 test -s parametros.dat && test -s conversion.dat
 )
 for mes in ${MESES:-2025-01 2025-02}; do
  D=31; [ "$mes" != 2025-02 ] || D=28
  w="$dir/$mes"; mkdir -p "$w"
  cp "$dir"/{parametros,conversion}.dat "$w/"
  bash "$MOD/transportar.sh" "$SRC/$caso" "$w/contraste.dat" "$mes"
  (
  cd "$w"
  rm -f flujo.txt eventos*.txt pred.dat comparacion.csv
  read -r grupo admitidos tc ng < parametros.dat
  cat > ejecutar.mos <<MOS
loadModel(Modelica,{"4.0.0"});
loadFile("$MOD/M02.mo"); getErrorString();
loadString("model Prep extends M02.Preparacion(archivo=\"contraste.dat\",D=$D,ajuste=false); end Prep;"); getErrorString();
simulate(Prep,stopTime=1,numberOfIntervals=1); getErrorString();
loadString("model Corrida extends M02.Mes(D=$D,tc=$tc); end Corrida;"); getErrorString();
checkModel(Corrida); getErrorString();
simulate(Corrida,stopTime=$((D*86400)),numberOfIntervals=$((D*288)),tolerance=1e-6,variableFilter="time",fileNamePrefix="mes",method="dassl"); getErrorString();
MOS
  timeout --kill-after=10s 600s omc ejecutar.mos > ejecutar.log 2>&1
  for m in M02_ENTRADAS MES_M02_OK; do grep -q "$m" ejecutar.log || { tail -c 15000 ejecutar.log; exit 1; }; done
  test "$(wc -l < pred.dat)" = "$((D*288+1))"
  cat > evaluar.mos <<MOS
loadModel(Modelica,{"4.0.0"});
loadFile("$MOD/M02.mo"); getErrorString();
loadString("model Eval extends M02.Evaluacion(D=$D); end Eval;"); getErrorString();
simulate(Eval,stopTime=1,numberOfIntervals=1); getErrorString();
MOS
  timeout --kill-after=10s 180s omc evaluar.mos >> ejecutar.log 2>&1
  grep -q EVAL_M02_OK ejecutar.log || { tail -c 15000 ejecutar.log; exit 1; }
  echo "=== $caso $mes ==="
  grep -E 'M02_ENTRADAS|REGLA_M02|MES_M02_OK' ejecutar.log
  cat comparacion.csv
  )
 done
done
