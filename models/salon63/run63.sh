#!/usr/bin/env bash
set -euo pipefail
W=$(realpath "$1")
SRC=$(realpath "$2")
OUT=$(realpath -m "$3")
mkdir -p "$OUT"
for caso in ${CASOS:-vivo-reforma vivo-roma vivo-del-valle vivo-hospital vivo-universitaria}; do
 case "$caso" in
 vivo-reforma) m='2,2,2,4,0,0,0,0,0,0,0,0';;
 vivo-roma) m='2,2,2,4,4,4,4,0,0,0,0,0';;
 vivo-del-valle) m='2,2,2,2,4,4,4,0,0,0,0,0';;
 vivo-hospital) m='2,2,2,2,0,0,0,0,0,0,0,0';;
 vivo-universitaria) m='2,2,4,4,4,0,0,0,0,0,0,0';;
 esac
 dir="$OUT/$caso"; mkdir -p "$dir"
 bash "$W/transportar63.sh" "$SRC/$caso" "$dir"
 (
 cd "$dir"
 n=$(cat n.txt)
 rm -f observado.csv resumen.csv diario.csv horario.csv estudio_res.csv
 cat > ejecutar.mos <<MOS
loadModel(Modelica, {"4.0.0"});
getErrorString();
loadFile("$W/Salon63.mo");
getErrorString();
loadString("model Caso extends Salon63.Estudio(n=$n,mesas={$m}); end Caso;");
getErrorString();
simulate(Caso,stopTime=1,numberOfIntervals=1,outputFormat="csv",fileNamePrefix="estudio");
getErrorString();
MOS
 timeout --kill-after=10s 8m omc ejecutar.mos > ejecucion.log 2>&1 || { tail -c 8000 ejecucion.log; exit 1; }
 test -s estudio_res.csv && grep -q SALON_63_OK ejecucion.log && test -s resumen.csv || { tail -c 8000 ejecucion.log; exit 1; }
 echo "=== $caso ==="
 grep -E 'minutos_estancia|SALON_63_OK' ejecucion.log
 cat observado.csv resumen.csv
 )
done
