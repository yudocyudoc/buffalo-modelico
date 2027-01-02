#!/bin/bash
# capturas.sh DESTINO "diagramas" "graficas": abre OMEdit y OMPlot y guarda la pantalla. Solo para el servidor sin monitor.
D="$1"; if [ -n "$2" ]; then
  OMEdit /tmp/Cafeteria/package.mo > /tmp/omedit.log 2>&1 & sleep 40
  W=$(xdotool search --onlyvisible --name "OMEdit - OpenModelica" | tail -1); xdotool windowsize $W 1890 1170 windowmove $W 0 0; sleep 2
  c(){ xdotool mousemove $1 $2; sleep .4; xdotool click 1; sleep 1; }
  c 1881 904; c 12 191; sleep 2
  for par in $2; do
    xdotool mousemove 90 ${par#*:}; sleep .4; xdotool click --repeat 2 --delay 120 1; sleep 12; xdotool mousemove 1000 1000; xdotool key ctrl+9; sleep 3; import -window root "$D/${par%:*}.png"
  done
  kill %1; sleep 2
fi
cd /tmp/Cafeteria; n=(leche_al_cerrar cafe_al_cerrar nivel_de_leche cafe_referencia cafe_gasto_fijo visitas_semana visitas_franja)
for q in $3; do grep "^plot" graficas.mos | sed -n ${q}p > una.mos; w=""
  for k in 1 2 3 4; do omc una.mos; sleep 9; w=$(xdotool search --onlyvisible --name "OMPlot" | tail -1); [ -n "$w" ] && break; done
  xdotool windowsize $w 1300 560; sleep 2; import -window $w "$D/${n[$((q-1))]}.png"; killall OMPlot; sleep 3
done
