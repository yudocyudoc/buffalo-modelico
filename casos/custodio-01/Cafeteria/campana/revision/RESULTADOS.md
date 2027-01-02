# Comprobaciones en OpenModelica sobre `Operativa.mo`

## Los mismos casos, recalculados

| Caso | Contribución contra A0 | Ingreso contra A0 | De ese ingreso, otros alimentos sin costo | Bebidas sin café | Días con falta de café | Medias horas con más de 15 personas |
| --- | --- | --- | --- | --- | --- | --- |
| A0 sin campaña | 0 | 0 | 0 | 201.7 | 4 | 4 |
| I sin captación | -10746 | -746 | 0 | 201.7 | 4 | 4 |
| II +10 % | -447 | 10341 | 2765 | 344.2 | 7 | 4 |
| III +25 % | 8679 | 20291 | 5692 | 609.2 | 9 | 12 |

A0: ingreso 205470, contribución 174056, otros alimentos 32525

## Solo el café con la regla de 2024 (tope 26.0 kg, pide en 11.25 kg); lo demás igual

| Caso | Contribución contra su propio A0 | Contra el A0 del informe | Ingreso contra su propio A0 | Bebidas sin café | sin leche | sin avena |
| --- | --- | --- | --- | --- | --- | --- |
| A0 sin campaña | 0 | 7361 | 0 | 74.0 | 0.0 | 32.2 |
| I sin captación | -10803 | -3442 | -803 | 74.0 | 0.0 | 32.2 |
| II +10 % | 3545 | 10906 | 14767 | 97.2 | 30.1 | 48.1 |
| III +25 % | 27030 | 34391 | 41019 | 133.6 | 10.8 | 56.6 |

## Contribución contra A0 al subir la gente de 1 en 1 %, mezcla del caso II y 10,000 de pauta

| Gente de más, % | Contribución | Ingreso | Días con falta de café | Bebidas sin café |
| --- | --- | --- | --- | --- |
| 0 | -11074 | -1074 | 4 | 201.7 |
| 1 | -9834 | 260 | 5 | 213.2 |
| 2 | -8585 | 1520 | 5 | 225.8 |
| 3 | -7451 | 2734 | 5 | 239.3 |
| 4 | -6312 | 3972 | 5 | 252.4 |
| 5 | -5225 | 5206 | 6 | 265.5 |
| 6 | -4632 | 5874 | 6 | 281.7 |
| 7 | -3516 | 7073 | 7 | 297.1 |
| 8 | -2430 | 8232 | 7 | 313.7 |
| 9 | -1409 | 9320 | 7 | 329.6 |
| 10 | -447 | 10341 | 7 | 344.2 |
| 11 | 539 | 11388 | 7 | 359.1 |
| 12 | 2375 | 13396 | 8 | 378.0 |
| 13 | 1932 | 13184 | 8 | 398.3 |
| 14 | 2703 | 14018 | 8 | 417.0 |
| 15 | 3639 | 14912 | 8 | 409.4 |
| 16 | 4374 | 15700 | 9 | 427.7 |
| 17 | 5228 | 16608 | 9 | 444.6 |
| 18 | 6001 | 17432 | 9 | 462.3 |
| 19 | 6781 | 18264 | 9 | 480.5 |
| 20 | 8192 | 19785 | 9 | 504.3 |
| 21 | 8987 | 20637 | 9 | 521.9 |
| 22 | 8815 | 20415 | 9 | 535.4 |
| 23 | 9591 | 21246 | 9 | 553.7 |
| 24 | 10286 | 21994 | 9 | 573.5 |
| 25 | 11128 | 22890 | 9 | 589.9 |
| 26 | 12160 | 24124 | 9 | 628.4 |
| 27 | 13813 | 25957 | 9 | 646.2 |
| 28 | 14564 | 26779 | 9 | 667.2 |
| 29 | 24319 | 37531 | 8 | 498.6 |
| 30 | 25320 | 38613 | 8 | 513.9 |

## Los casos II y III con otro café inicial (el conteo fue 3.7 kg)

| Café inicial, kg | II contra A0 | III contra A0 | Días con falta de café: A0 | II | III |
| --- | --- | --- | --- | --- | --- |
| 3.3 | -8828 | 10151 | 5 | 8 | 10 |
| 3.4 | -8750 | 11903 | 5 | 8 | 9 |
| 3.5 | 10803 | 19704 | 6 | 7 | 9 |
| 3.6 | -393 | 8193 | 4 | 7 | 9 |
| 3.7 | -447 | 8679 | 4 | 7 | 9 |
| 3.8 | -377 | 8756 | 4 | 7 | 9 |
| 3.9 | -557 | 8818 | 4 | 7 | 10 |
| 4.0 | -150 | 9172 | 4 | 7 | 10 |
| 4.1 | -69 | 9338 | 4 | 7 | 10 |

## La regla de pedidos contra los conteos de enero (10 al 30)

Entra la gente real; los pedidos los decide el modelo.

| Día | Café al cerrar: contado, kg | modelo | Café recibido: registro | modelo | Bebidas: vendidas | modelo |
| --- | --- | --- | --- | --- | --- | --- |
| 10 | 4.0 | 3.7 | 0.0 | 0.0 | 103 | 98 |
| 11 | 1.5 | 1.1 | 0.0 | 0.0 | 119 | 126 |
| 12 | 0.8 | 0.1 | 0.0 | 0.0 | 35 | 35 |
| 13 | 5.4 | 5.0 | 6.2 | 6.7 | 85 | 80 |
| 14 | 3.6 | 3.0 | 0.0 | 0.0 | 90 | 90 |
| 15 | 1.7 | 0.7 | 0.0 | 0.0 | 96 | 104 |
| 16 | 0.0 | 3.2 | 0.0 | 4.8 | 88 | 107 |
| 17 | 3.6 | 0.5 | 6.1 | 0.0 | 130 | 131 |
| 18 | 1.4 | 2.4 | 0.0 | 4.6 | 109 | 123 |
| 19 | 0.3 | 1.2 | 0.0 | 0.0 | 56 | 50 |
| 20 | 4.3 | 4.0 | 6.4 | 5.4 | 121 | 118 |
| 21 | 2.5 | 1.8 | 0.0 | 0.0 | 99 | 100 |
| 22 | 0.1 | -0.0 | 0.0 | 0.0 | 120 | 84 |
| 23 | 3.1 | 3.2 | 5.4 | 6.0 | 121 | 131 |
| 24 | 0.4 | 0.5 | 0.0 | 0.0 | 136 | 130 |
| 25 | 2.8 | 2.5 | 4.7 | 4.6 | 115 | 124 |
| 26 | 1.4 | 0.9 | 0.0 | 0.0 | 67 | 67 |
| 27 | 3.9 | 3.9 | 4.9 | 5.3 | 121 | 108 |
| 28 | 1.5 | 1.4 | 0.0 | 0.0 | 122 | 118 |
| 29 | 0.0 | 0.0 | 0.0 | 0.0 | 69 | 66 |
| 30 | 3.7 | 4.0 | 6.3 | 6.4 | 125 | 116 |

Café: 0.68 kg de diferencia media por noche. Llegadas de café: 7 en registros, 8 en el modelo, 6 el mismo día. Noches con menos de 0.35 kg: 4 contadas, 3 en el modelo, 2 la misma noche. Leche: 5.9 L de diferencia media.

Bebidas en 21 días: 2127 vendidas, 2108 en el modelo. Pan: 223 y 216. Medias horas con más de 15 personas en estos 21 días reales: 11.

## Salidas contadas en `observacion`, 1 al 28 de enero

| Entran en media hora | Medias horas | Personas | Salidas contadas | Salidas por cada 100 que entran |
| --- | --- | --- | --- | --- |
| 0 a 6 | 479 | 1370 | 75 | 5.5 |
| 7 a 10 | 128 | 1051 | 19 | 1.8 |
| 11 a 15 | 59 | 752 | 7 | 0.9 |
| 16 o más | 14 | 263 | 9 | 3.4 |
