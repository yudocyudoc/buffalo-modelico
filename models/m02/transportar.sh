#!/usr/bin/env bash
set -euo pipefail
src="$1"; out="$2"; mes="$3"
export LC_ALL=C
# Solo seleccion/serializacion; no estadistica ni reconstruccion en shell.
awk -F, -v mes="$mes" '
function seg(h,a){split(h,a,":");return 3600*a[1]+60*a[2]+a[3]}
function t(f,h){return (substr(f,9,2)-1)*86400+seg(h)}
FNR==1{f=FILENAME;sub(/^.*\//,"",f);next}
substr($1,1,7)!=mes{next}
f=="sensor.csv"{print 1,t($1,$2),$3,0,0}
f=="observacion.csv"{print 2,t($1,$2),$3,0,0}
f=="cobros.csv" && $5!="app" && $6=="cobro" && $3~/^T[0-9]+$/{print 3,t($1,$2),substr($3,2)+0,0,0}
f=="turnos.csv" && $3=="caja"{print 4,t($1,$4),t($1,$5),0,0}
f=="muestra.csv"{print 5,t($1,$2),$3,0,0}
f=="conteo.csv"{print 6,t($1,$2),$3,$4,$5}
' "$src"/{sensor,observacion,cobros,turnos,muestra,conteo}.csv > "$out"
test -s "$out"
