#!/bin/bash
# Abre el paquete en OMEdit y guarda los diagramas; abre OMPlot y guarda las gráficas. Solo para el servidor sin monitor.
D="$1"; OMEdit /tmp/Cafeteria/package.mo > /tmp/omedit.log 2>&1 & sleep 40
W=$(xdotool search --onlyvisible --name "OMEdit - OpenModelica" | tail -1); xdotool windowsize $W 1890 1170 windowmove $W 0 0; sleep 2
c(){ xdotool mousemove $1 $2; sleep .4; xdotool click 1; sleep 1; }
c 1881 904; c 12 191; sleep 2
for par in "diagrama_insumo 263" "diagrama_cafe 311" "diagrama_negocio 359" "diagrama_cafe_registrado 527"; do set -- $par
  xdotool mousemove 90 $2; sleep .4; xdotool click --repeat 2 --delay 120 1; sleep 12; xdotool mousemove 1000 1000; xdotool key ctrl+9; sleep 3; import -window root "$D/$1.png"
done
kill %1; sleep 2
cd /tmp/Cafeteria; n=(leche_al_cerrar cafe_al_cerrar nivel_de_leche cafe_referencia cafe_gasto_fijo)
for q in 1 2 3 4 5; do grep "^plot" graficas.mos | sed -n ${q}p > una.mos; omc una.mos; sleep 8
  for k in 1 2 3 4 5; do w=$(xdotool search --onlyvisible --name "OMPlot" | tail -1); [ -n "$w" ] && break; sleep 3; done
  xdotool windowsize $w 1300 560; sleep 2; import -window $w "$D/${n[$((q-1))]}.png"; killall OMPlot; sleep 3
done
