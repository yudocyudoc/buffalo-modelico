#!/bin/bash
# Solo cambia de formato los registros y llama a la preparación original con otras fechas. Corre en la carpeta campana.
set -e; E=../../evidencia; r(){ gunzip -c "$E/$1.json.gz" | jq -r "$2"; }
python3 preparar_operativa.py > /dev/null
python3 - <<'P'
import preparar_operativa as p
from datetime import date
from pathlib import Path
p.VAL_START=date(2025,1,10); p.VAL_END=date(2025,1,30)
p.prepare(Path("../../evidencia"),Path("salida10"))
P
sed -i 's/package Casos$/package Casos10/; s/end Casos;/end Casos10;/; s#"salida/#"salida10/#' salida10/Casos.mo
# conteo y recepción por día; -1 es que no se contó
{ echo "#1"; echo "double registro(21,7)"; r inventario '[.[]|select(.fecha>="2025-01-10" and .fecha<="2025-01-30")] as $t|def v($f;$i;$k;$n): ([$t[]|select(.fecha==$f and .insumo==$i and .tipo==$k)|.cantidad]|if length==0 then $n else add end); range(10;31) as $d|("2025-01-"+($d|tostring)) as $f|[$d-9.5,v($f;"cafe";"conteo";-1),v($f;"leche";"conteo";-1),v($f;"avena";"conteo";-1),v($f;"cafe";"compra";0),v($f;"leche";"compra";0),v($f;"avena";"compra";0)]|@tsv'; } > registro.txt
N=$(($(wc -l < salida10/referencia.csv)-1))
{ echo "#1"; echo "double ventas($N,3)"; awk -F, 'NR==1{for(i=1;i<=NF;i++)c[$i]=i;next}{print ($1-0.5)/48,$c["panes"],$c["cafe"]}' salida10/referencia.csv; } > ventas.txt
K='((.fecha[8:10]|tonumber)*48+(.hora[0:2]|tonumber)*2+(if (.hora[3:5]|tonumber)>=30 then 1 else 0 end)+1)'
r observacion ".[]|[$K,.formados,.salidas]|@tsv" > observacion.txt
r sensor ".[]|select(.fecha>=\"2025-01-01\" and .fecha<=\"2025-01-28\")|[$K,.entradas]|@tsv" > entradas.txt
echo "na:=$(wc -l < observacion.txt); nb:=$(wc -l < entradas.txt);" > tamanos.mos
