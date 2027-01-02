#!/bin/bash
# Tabla diaria para estudiar el café: piezas preparadas (comandas), piezas cobradas (pos), conteo, recibido y pedido. Solo junta y suma; -1 es "no contaron".
set -e; cd "$(dirname "$0")"; E=../evidencia; r(){ gunzip -c "$E/$1.json.gz" | jq -r "$2"; }
{ r contexto '.[]|["d",.fecha]|@tsv'
  r comandas '.[]|["k",.fecha,.articulo,1]|@tsv'
  r pos '.[]|["v",.fecha,.articulo,.cantidad]|@tsv'
  r inventario '.[]|select(.insumo=="cafe")|[(if .tipo=="conteo" then "c" elif .tipo=="compra" then "r" else "otro" end),.fecha,"",.cantidad]|@tsv'
  r pedidos_insumos '.[]|select(.insumo=="cafe")|["p",.fecha,"",.cantidad]|@tsv'; } | awk -F'\t' '
BEGIN{n=split("latte capuchino cortado latte_frio latte_avena americano espresso cafe_del_dia",A," ")}
$1=="d"{D[$2]=1} $1=="k"||$1=="v"{q[$1,$2,$3]+=$4} $1=="c"{c[$2]=$4;h[$2]=1} $1=="r"{s[$2]+=$4} $1=="p"{p[$2]+=$4} $1=="otro"{print "tipo nuevo" > "/dev/stderr";exit 1}
END{z=0;for(d in D)o[++z]=d;for(i=1;i<=z;i++)for(j=i+1;j<=z;j++)if(o[j]<o[i]){t=o[i];o[i]=o[j];o[j]=t}
print "#1";print "double cafe(" z ",20) # dia | preparadas: latte capuchino cortado latte_frio latte_avena americano espresso cafe_del_dia | cobradas: las mismas | conteo kg | recibido kg | pedido kg"
for(i=1;i<=z;i++){d=o[i];l=i-1;for(j=1;j<=n;j++)l=l " " q["k",d,A[j]]+0;for(j=1;j<=n;j++)l=l " " q["v",d,A[j]]+0;print l " " (d in h?c[d]:-1) " " s[d]+0 " " p[d]+0}}' > cafe.txt
