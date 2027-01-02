#!/bin/bash
# Tabla diaria para estudiar las visitas. Solo junta, suma y promedia por día; -1 es "no se midió".
set -e; cd "$(dirname "$0")"; E=../evidencia; r(){ gunzip -c "$E/$1.json.gz" | jq -r "$2"; }
{ r contexto '.[]|["x",.fecha,({"lunes":0,"martes":1,"miércoles":2,"jueves":3,"viernes":4,"sábado":5,"domingo":6}[.dia_semana]),.festivo,.lluvia_mm,.temp_max]|@tsv'
  r sensor '.[]|["e",.fecha,(.hora[0:2]|tonumber),.entradas,.personas_en_fila]|@tsv'
  r pos '.[]|["v",.fecha,.ticket_id,.articulo,.cantidad,(.hora[0:2]|tonumber)]|@tsv'
  r salon '.[]|["s",.fecha,.sentados,(if .ocupadas>=.mesas then 1 else 0 end)]|@tsv'
  r banqueta '.[]|["b",.fecha,.peatones]|@tsv'; } | awk -F'\t' '
$1=="x"{D[$2]=1;w[$2]=$3;f[$2]=$4;l[$2]=$5;t[$2]=$6}
$1=="e"{n[$2]++;e[$2]+=$4;q[$2]+=$5;b=$3<10?1:$3<13?2:$3<16?3:4;h[$2,b]+=$4}
$1=="v"{b=$6<10?1:$6<13?2:$6<16?3:4;if(!($3 in T)){T[$3]=1;k[$2]++;kb[$2,b]++}pb[$2,b]+=$5;if($4=="latte"||$4=="capuchino"||$4=="cortado"||$4=="latte_frio"){m[$2]+=$5;mb[$2,b]+=$5}}
$1=="s"{s[$2]+=$3;u[$2]+=$4;z[$2]++}
$1=="b"{p[$2]+=$3;hp[$2]=1}
END{c=0;for(d in D)o[++c]=d;for(i=1;i<=c;i++)for(j=i+1;j<=c;j++)if(o[j]<o[i]){a=o[i];o[i]=o[j];o[j]=a}
split("31 29 31 30 31 30 31 31 30 31 30 31",M," ");print "#1";print "double visitas(" c ",30) # dia | dia de semana 0 lunes | festivo | lluvia mm | temp max | avance del mes 0 a 1 | entradas | 7-10 | 10-13 | 13-16 | 16-20 | fila media | mesas llenas, parte del dia | folios | sentados | hubo bebidas con leche | peatones | mes | folios por franja | piezas por franja | piezas con leche por franja"
for(i=1;i<=c;i++){d=o[i];mm=substr(d,6,2)+0;print i-1,w[d],f[d],l[d],t[d],(substr(d,9,2)-.5)/M[mm],e[d],h[d,1]+0,h[d,2]+0,h[d,3]+0,h[d,4]+0,q[d]/n[d],u[d]/z[d],k[d],s[d]/z[d],(m[d]>5)?1:0,(d in hp)?p[d]:-1,(substr(d,1,4)-2024)*12+mm,kb[d,1]+0,kb[d,2]+0,kb[d,3]+0,kb[d,4]+0,pb[d,1]+0,pb[d,2]+0,pb[d,3]+0,pb[d,4]+0,mb[d,1]+0,mb[d,2]+0,mb[d,3]+0,mb[d,4]+0}}' > visitas.txt
