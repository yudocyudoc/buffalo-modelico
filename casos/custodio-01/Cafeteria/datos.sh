#!/bin/bash
# Pasa los registros de la API a la tabla que lee OpenModelica. Solo junta y suma por día; -1 es "esa noche no contaron".
set -e; cd "$(dirname "$0")"; E=../evidencia; r(){ gunzip -c "$E/$1.json.gz" | jq -r "$2"; }
{ r sensor '.[]|["e",.fecha,"",.entradas]|@tsv'
  r pos '.[]|["v",.fecha,.articulo,.cantidad,.precio_unitario]|@tsv'
  r inventario '.[]|[(if .tipo=="conteo" then "c" else "r" end),.fecha,.insumo,.cantidad,.tipo]|@tsv'
  r pedidos_insumos '.[]|["p",.fecha,.insumo,.cantidad]|@tsv'; } | awk -F'\t' '
BEGIN{split("latte capuchino cortado latte_frio",a," ");for(i in a)G[a[i]]=1;G["latte_avena"]=2;split("americano espresso cafe_del_dia",b," ");for(i in b)G[b[i]]=3;split("chapata cuernito_jamon gelatina_yogurt pan_dulce",c," ");for(i in c)G[c[i]]=4;I["leche"]=1;I["avena"]=2;I["cafe"]=3;I["vasos"]=4}
{D[$2]=1}
$1=="e"{x[$2]+=$4}
$1=="v"{if(!($3 in G)){print "artículo sin grupo: " $3 > "/dev/stderr";exit 1}q[$2,G[$3]]+=$4;m[$2,G[$3]]+=$4*$5}
$1=="c"{k[$2,I[$3]]=$4;hay[$2,I[$3]]=1}
$1=="r"&&$5=="compra"{s[$2,I[$3]]+=$4}
$1=="p"{p[$2,I[$3]]+=$4}
END{n=0;for(d in D)n++;print "#1";print "double datos(" n ",22) # dia entran | bebidas con leche, con avena, café solo, comida | MXN de cada una | conteo al cerrar: leche L, avena L, café kg, vasos | recibido | pedido";
 PROCINFO["sorted_in"]="@ind_str_asc";t=0;cmd="sort";for(d in D)o[++z]=d;for(i=1;i<=z;i++)for(j=i+1;j<=z;j++)if(o[j]<o[i]){h=o[i];o[i]=o[j];o[j]=h}
 for(i=1;i<=z;i++){d=o[i];l=(i-1) " " x[d]+0;for(j=1;j<=4;j++)l=l " " q[d,j]+0;for(j=1;j<=4;j++)l=l " " m[d,j]+0;for(j=1;j<=4;j++)l=l " " ((d,j) in hay?k[d,j]:-1);for(j=1;j<=4;j++)l=l " " s[d,j]+0;for(j=1;j<=4;j++)l=l " " p[d,j]+0;print l}}' > datos.txt
