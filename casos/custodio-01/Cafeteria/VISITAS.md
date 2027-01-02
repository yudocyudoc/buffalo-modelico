# ¿Por qué entra menos gente?

Solo con registros, sin gastar avances. Cálculos y gráficas en OpenModelica ([Visitas](package.mo), `visitas.mos`); números completos en [visitas.md](corrida/visitas.md). Entre paréntesis, dos errores estándar.

**Respuesta corta:** sí entra menos gente, cerca de 15 % menos que hace un año. **No se puede asegurar que haya empezado en noviembre, y la causa sigue sin conocerse.** En enero el hueco está en la tarde y a media mañana, no temprano.

![Entradas de cada semana contra lo esperado](corrida/visitas_semana.png)

## Lo que está respaldado

Contra lo esperado por día de la semana, festivo, lluvia y avance del mes:

| | 28 oct a 15 dic | 16 dic a 6 ene | 7 a 30 ene |
| --- | --- | --- | --- |
| Entradas, sensor | −12 % (±5) | −21 % (±10) | −11 % (±4) |
| Folios, caja | −11 % (±5) | −17 % (±10) | −12 % (±6) |
| Sentados, salón | −10 % (±7) | −17 % (±11) | −5 % (±6) |

- **Son entradas, no solo ventas.** Caja y salón bajan con el sensor, así que tampoco es una falla del sensor.
- **No es una racha.** Las 14 semanas desde el 28 de octubre quedan por debajo de lo esperado; antes, la racha más larga fue de 5.
- **No es la temporada.** Enero de 2025 contra enero de 2024: −15 % (±5).
- **Son los mismos clientes, pero menos.** No cambian la forma de pago, las piezas por folio ni los precios.

## Lo que no se puede separar: un golpe o una baja lenta

| Forma | Explica de lo que el calendario no explica |
| --- | --- |
| Escalón a mediados de octubre, −15 % (±5) | 11.8 % |
| Baja pareja todo el año | 10.4 % |
| Desgaste con memoria de 240 días | 9.7 % |
| Desgaste con memoria de 120 días | 8.3 % |
| Desgaste con memoria de 30 días | 3.0 % |

Las tres primeras ajustan casi igual. De enero a octubre la gente **ya venía bajando**, −13 % por año (±10); lo tapaba la lluvia. Solo se descarta un desgaste de memoria corta.

## Dónde está el hueco

![Mañana y tarde](corrida/visitas_franja.png)

| Lunes a sábado, enero contra enero | |
| --- | --- |
| 7 a 10 h | −1 % (±9) |
| 10 a 13 h | −20 % (±11) |
| 13 a 16 h | −4 % (±19) |
| 16 a 20 h | **−24 % (±7)** |

En noviembre la mañana también había bajado (−17 %, ±11) y en enero regresó. No hay explicación para eso.

## Explicaciones rivales

| Explicación | Qué dicen los registros | Veredicto |
| --- | --- | --- |
| Lluvia y temperatura | La temperatura de noviembre cambiaría −0.5 %; la lluvia ya está descontada | Descartada |
| Empeoró el servicio | Fila, mesas llenas y espera en barra siguen igual o mejor; lo ocurrido en las cuatro semanas anteriores explicaría 0.2 % | Sin evidencia |
| Cambió el precio, el horario o el menú | Son los mismos todo el año | Descartada |
| La falta de leche fue gastando la clientela | Una memoria larga cabe en la forma de la baja. En contra: la leche pega igual a toda hora y la gente falta por la tarde, no temprano | **Abierta, con un dato en contra** |
| Pasa menos gente por la calle | Solo hay conteo de enero de 2025, sin nada con qué compararlo | **Abierta** |
| Pasa la misma gente y entra menos | En enero la calle varía 3 % de un día a otro y las entradas 14 %, sin relación entre ellas (24 días) | **Abierta** |

La espera en barra, la forma de pago, las piezas por folio, los precios y el horario se revisaron directo en los registros, con `jq` y `awk`. Todo lo demás lo calcula OpenModelica.

## Por qué no hay modelo todavía

Ningún mecanismo se distingue de los demás. Un modelo con clientela que se gasta y regresa ajustaría, y una baja lenta que viene de fuera también.

**La observación que haría falta:** mantener la leche y contar a la vez entradas y peatones.

- Si la leche fue gastando la clientela, la gente debería regresar. Los 26 días de enero no alcanzan para verlo: con memoria de 120 días habría regresado 2 %, y el error es de 7 %. Se vería con unos **60 días con leche, o 106 si la memoria es de 240**.
- Si bajan los peatones, la causa está en la calle. Si no bajan y las entradas sí, está en lo que hace que la gente entre.
- Preguntar a los clientes de la tarde, o a los vecinos, qué cambió. Eso no está en la API.

## Una corrección

En el reporte del caso y en la conversación se dijo que las entradas estaban casi planas hasta octubre y que por eso la leche no podía explicar la baja. Era una lectura de días secos sin descontar el calendario. **Con el calendario descontado, ya venían bajando**, y esa razón para descartar la leche no se sostiene.
