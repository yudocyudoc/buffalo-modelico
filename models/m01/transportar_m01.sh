#!/usr/bin/env bash
set -euo pipefail
src="$1"; out="$2"
mkdir -p "$out"
export LC_ALL=C
# Transporte de fuentes observadas, sin imputacion ni estadistica.
for year in 2024 2025; do
 awk -F, -v y="$year" '
 function seg(h,a){split(h,a,":");return 3600*a[1]+60*a[2]+a[3]}
 NR==1{if($1!="fecha"||$2!="hora"||$3!="formados"||$4!="articulos_pendientes")exit 2;next}
 substr($1,1,7)==y "-01" {print (substr($1,9,2)-1)*86400+seg($2),$3,$4,$5}
 ' "$src/observacion.csv" > "$out/observacion$year.dat"
done
awk -F, '
 function seg(h,a){split(h,a,":");return 3600*a[1]+60*a[2]+a[3]}
 NR==1{if($1!="fecha"||$2!="hora"||$3!="entradas"||$4!="personas_en_fila")exit 2;next}
 substr($1,1,7)=="2025-01" {print (substr($1,9,2)-1)*86400+seg($2),$3,$4}
 ' "$src/sensor.csv" > "$out/sensor25.dat"
awk -F, '
 function seg(h,a){split(h,a,":");return 3600*a[1]+60*a[2]+a[3]}
 NR==1{if($1!="fecha"||$2!="hora"||$3!="integrantes"||$5!="espera_min")exit 2;next}
 substr($1,1,7)=="2025-01" {print (substr($1,9,2)-1)*86400+seg($2),$3,($4=="True"||$4=="true"||$4=="1"?1:0),($5==""?-1:$5)}
 ' "$src/muestra.csv" > "$out/muestra25.dat"
for f in observacion2024.dat observacion2025.dat sensor25.dat muestra25.dat; do test -s "$out/$f"; done
