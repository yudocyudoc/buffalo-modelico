set datafile separator ","
set terminal pngcairo size 1400,930 enhanced font "Sans,12"
set output "comparacion.png"
set multiplot layout 2,2 title "Contraste de salón: mismas oportunidades base, mismas plazas"
set xlabel "Mesas de cuatro divididas en dos"
set grid
set key outside bottom center horizontal
set ylabel "Grupos entregados"
plot "resumen.csv" using (strcol(2) eq "dedicada" && column(1)==2 ? column(3):1/0):5 with linespoints title "dedicada", "" using (strcol(2) eq "compartida" && column(1)==2 ? column(3):1/0):5 with linespoints title "compartida", "" using (strcol(2) eq "compartida_lenta" && column(1)==2 ? column(3):1/0):5 with linespoints title "limpieza 2x", "" using (strcol(2) eq "retorno" && column(1)==2 ? column(3):1/0):5 with linespoints title "retorno hipotético", "" using (strcol(2) eq "barra_lenta" && column(1)==2 ? column(3):1/0):5 with linespoints title "barra lenta"
set ylabel "Grupos perdidos por mesa"
# Explicit columns for each panel (no postprocessing)
plot for [i=1:5] "resumen.csv" using (column(1)==2 && strcol(2) eq word("dedicada compartida compartida_lenta retorno barra_lenta",i) ? column(3):1/0):6 with linespoints title word("dedicada compartida limpieza_2x retorno barra_lenta",i)
set ylabel "Limpieza (min-persona)"
plot for [i=1:5] "resumen.csv" using (column(1)==2 && strcol(2) eq word("dedicada compartida compartida_lenta retorno barra_lenta",i) ? column(3):1/0):12 with linespoints title word("dedicada compartida limpieza_2x retorno barra_lenta",i)
set ylabel "Espera media (min)"
plot for [i=1:5] "resumen.csv" using (column(1)==2 && strcol(2) eq word("dedicada compartida compartida_lenta retorno barra_lenta",i) ? column(3):1/0):15 with linespoints title word("dedicada compartida limpieza_2x retorno barra_lenta",i)
unset multiplot
