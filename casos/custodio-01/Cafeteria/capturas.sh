#!/bin/bash
# Abre el paquete en OMEdit y guarda la pantalla. Solo para el servidor sin monitor.
D="$1"; OMEdit /tmp/Cafeteria/package.mo > /tmp/omedit.log 2>&1 & sleep 45
W=$(xdotool search --onlyvisible --name "OMEdit - OpenModelica" | tail -1); xdotool windowsize $W 1890 1170 windowmove $W 0 0; sleep 2
c(){ xdotool mousemove $1 $2; sleep .3; }
c 13 232; import -window root "$D/p1.png"; xdotool click 1; sleep 2; import -window root "$D/p2.png"
c 90 304; xdotool click --repeat 2 --delay 120 1; sleep 15; import -window root "$D/p3.png"
