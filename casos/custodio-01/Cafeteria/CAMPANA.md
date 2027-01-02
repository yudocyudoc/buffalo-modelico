# "Quiero más gente": publicidad un mes y paquete de café con pan al 30 %

El dueño no llega con un problema, llega con una decisión. Da por hecho que su operación está bien y que solo le faltan clientes. Aquí se revisa eso con lo que ya hay, sin gastar avances de la API.

## De dónde sale cada cifra

- **Contadas en los registros** que entregó la API (carpeta `evidencia`): tickets con bebida y pan, pan comprado, vendido y sobrante, grupos que se van sin pagar.
- **Calculadas por el modelo `Cafeteria`:** las ventas de la tabla siguiente. Solo se puede comparar con la realidad la primera: el modelo da 6,514 MXN por día en 2024 y los registros 6,589. Las demás no han ocurrido.
- **Supuestas:** 10, 25 y 50 % más gente, los 10,000 MXN de publicidad y el 60 % de margen. Nadie los midió.

Aquí no hay un modelo de la campaña. `gente` solo multiplica a quienes entran: "como pedían" con 10 % más es 6,514 × 1.1. Lo único que el modelo agrega es cuánta leche, avena y café alcanza.

## Lo que dice el modelo

`campana.mos` corre el modelo `Cafeteria` con la gente de 2024 y con 10, 25 y 50 % más, bajo cuatro formas de pedir. Tabla completa en [`corrida/campana.md`](corrida/campana.md).

| Venta, MXN por día | Sin campaña | +10 % de gente | +25 % | +50 % |
| --- | --- | --- | --- | --- |
| Como pedían | 6,514 | 7,165 | 8,152 | 10,448 |
| Todo al 30 % (lo que ya se aplicó) | 7,435 | 8,112 | 8,632 | 9,670 |
| Pedir leche cada noche sin contar lo que caduca | 8,400 | 9,215 | 10,397 | 12,244 |

- Tener leche, sin campaña, vende más que una campaña que traiga 25 % más gente a la operación de 2024.
- Con 10 % más gente, cada persona de más deja 51 MXN como pedían y 63 con leche.
- Con "todo al 30 %" y más gente se acaba el café: 8 % del tiempo con la gente de 2024, 13 % con 25 % más, 20 % con 50 % más.
- El modelo todavía no tiene caja, barra, mesas ni pan. Por eso estas ventas son un techo cuando hay mucha gente.

## Lo que dicen los registros (conteos directos)

| Qué | Medida |
| --- | --- |
| Folios que ya llevan bebida y pan dulce, 2024 | 8.7 al día, 85 MXN en promedio |
| Lo que cuesta darles 30 % a esos mismos folios | 223 MXN por día |
| Americano con pan: precio normal y con descuento | 80 y 56 MXN; quien hoy solo toma americano deja 6 MXN más y se lleva un pan |
| Pan dulce comprado, vendido y sobrante por día | 15.5, 11.2 y 3.7 |
| Días en que no sobró pan dulce | 151 de 366 |
| Si pidieran 4 panes más cada día, cuántos habría | 2.0 |
| Si pidieran 8 más | 3.1 |

Grupos que se van sin pagar según cuánta gente entra en esa media hora, muestra de enero de 2025 (1,461 grupos):

| Entran en media hora | Grupos | Se van sin pagar | Espera de los que pagan |
| --- | --- | --- | --- |
| 0 a 6 | 619 | 8 % (±2) | 4.4 min |
| 7 a 10 | 433 | 8 % (±3) | 4.8 min |
| 11 a 15 | 313 | 13 % (±4) | 5.2 min |
| 16 o más | 96 | 24 % (±9) | 5.6 min |

La muestra dice si pagaron, no por qué se fueron.

## Cuándo sería rentable

Los registros no traen costos ni margen; son preguntas para el dueño. Con `C` lo que gasta en publicidad en el mes y `m` la parte de cada peso vendido que le queda después de insumos:

    personas de más por día  ≥  (223 + C/30) / (m × venta por persona de más)

Ejemplo con números supuestos, C = 10,000 MXN y m = 0.6: 18 personas más por día como pedían (14 % más gente) y 15 con leche (11 %). Supone que la gente nueva gasta como la actual y no usa el descuento; si lo usa, hacen falta más.

## Lo que falta para contestar completo

Pan, caja, barra y mesas dentro de `Negocio`, a lo largo del día, y revisar que el modelo repita la tabla de grupos que se van antes de usarlo con más gente.
