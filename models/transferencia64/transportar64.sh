#!/usr/bin/env bash
# Solo transporte de registros a matriz de texto. Calculos y reconstruccion en Modelica.
set -euo pipefail
src=$1
out=$2
mes=$3
D=$4
mkdir -p "$out"
export LC_ALL=C
awk -F, -v mes="$mes" -v D="$D" '
function dia(f) {return substr(f,9,2)+0+(substr(f,1,4)=="2025"?D:0)}
function seg(h,a) {split(h,a,":"); return (a[1]+0)*3600+(a[2]+0)*60+(a[3]+0)}
function id(x) {if(x !~ /^T[0-9]+$/){print "Folio inesperado " x > "/dev/stderr"; exit 2} return substr(x,2)+0}
function valido(f) {return (substr(f,1,7)=="2024-" mes || substr(f,1,7)=="2025-" mes)}
FNR==1 {f=FILENAME; sub(/^.*\//,"",f); if(f=="pos.csv"&&$1!="ticket_id" || f=="canales.csv"&&$2!="ticket_id" || f=="comandas.csv"&&$2!="ticket_id" || f=="salon.csv"&&$6!="sentados" || f=="conteo.csv"&&$5!="sin_mesa" || f=="turnos.csv"&&$3!="puesto" || f=="muestra.csv"&&$5!="espera_min"){print "Cabecera inesperada " f > "/dev/stderr"; exit 2} next}
f=="pos.csv" && valido($2) {print 1,dia($2),seg($3),id($1),$5,$6,0,0}
f=="canales.csv" && valido($1) {c=($3=="salon"?1:($3=="llevar"?2:3)); print 2,dia($1),0,id($2),$4,c,0,0}
f=="comandas.csv" && valido($3) {print 3,dia($3),0,id($2),0,0,0,0}
f=="salon.csv" && valido($1) {print 4,dia($1),seg($2),$3,$4,$5,$6,$7}
f=="conteo.csv" && valido($1) {print 5,dia($1),seg($2),$3,$4,$5,0,0}
f=="turnos.csv" && valido($1) {r=($3=="caja"?1:($3=="barra"?2:0)); print 6,dia($1),seg($4),seg($5),r,0,0,0}
f=="muestra.csv" && valido($1) {print 7,dia($1),seg($2),$3,($4=="True"||$4=="true"||$4=="1"?1:0),($5==""?-1:$5),0,0}
' "$src"/{pos,canales,comandas,salon,conteo,turnos,muestra}.csv > "$out/filas.txt"
n=$(wc -l < "$out/filas.txt")
test "$n" -gt 0
{ printf '#1\ndouble datos(%s,8)\n' "$n"; cat "$out/filas.txt"; } > "$out/registros.txt"
echo "$n" > "$out/n.txt"
