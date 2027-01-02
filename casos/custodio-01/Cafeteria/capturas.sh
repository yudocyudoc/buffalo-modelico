#!/bin/bash
# Abre el paquete en OMEdit y guarda los diagramas; abre OMPlot y guarda las gráficas. Solo para el servidor sin monitor.
D="$1"; rm -f "$D"/*.png; OMEdit /tmp/Cafeteria/package.mo > /tmp/omedit.log 2>&1 & sleep 40
W=$(xdotool search --onlyvisible --name "OMEdit - OpenModelica" | tail -1); xdotool windowsize $W 1890 1170 windowmove $W 0 0; sleep 2
c(){ xdotool mousemove $1 $2; sleep .4; xdotool click ${3:-1}; sleep 1; }
c 1881 904; c 12 191; sleep 2
for par in "insumo 263" "negocio 311"; do set -- $par
  xdotool mousemove 90 $2; sleep .4; xdotool click --repeat 2 --delay 120 1; sleep 12; xdotool mousemove 1000 1000; xdotool key ctrl+9; sleep 3; import -window root "$D/$1.png"
done
kill %1; sleep 2
omc /tmp/Cafeteria/graficas.mos; sleep 12; i=0
for w in $(xdotool search --onlyvisible --name "OMPlot"); do i=$((i+1)); xdotool windowactivate $w; xdotool windowsize $w 1300 560; sleep 2; import -window $w "$D/grafica$i.png"; done
import -window root "$D/todo.png"; echo "$i graficas"
