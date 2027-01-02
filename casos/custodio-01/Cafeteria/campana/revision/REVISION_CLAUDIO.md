# Revisión del ejercicio de campaña

Se revisó la rama `custodio-01-campana` (`98b2498`) y el adaptador de Neon (`f8afcb6`). No se cambió nada de ellos. Las comprobaciones corren en OpenModelica sobre el mismo `Operativa.mo`; las tablas completas están en [RESULTADOS.md](RESULTADOS.md). No se gastaron avances.

## Lo que se sostiene

- Los resultados se repiten: −10,746, −447 y +8,679 MXN en los casos I, II y III.
- **El café limita la campaña.** El ejercicio no comprobó la regla de pedidos, porque en su contraste recibe las entregas reales. Aquí se dejó que el modelo decidiera los pedidos del 10 al 30 de enero con la gente real: 0.68 kg de diferencia media por noche contra los conteos; 8 llegadas contra 7 registradas, 6 el mismo día. Es un contraste con datos ya vistos, no una prueba a ciegas.

## Lo que no se sostiene

1. **El signo del caso II no está determinado.** Con 3.6 kg de café inicial da −393 MXN; con 3.5 da +10,803; con 3.4 da −8,750. El modelo se equivoca 0.68 kg por noche, así que −447 no es un resultado. El caso III sí queda positivo en todas las pruebas, entre 8,193 y 19,704.
2. **Falta la alternativa que más cambia el resultado: el café.** Con la regla de café de 2024 y lo demás igual, la cafetería gana 7,361 MXN más sin campaña. Sobre esa base, el caso II pasa a +3,545. La API no permite mover solo el café.
3. **Dos de las tres puertas no prueban el modelo.** Las de grupos sin pago comparan una tabla fija con los registros, y la del tramo lleno se ajustó con 13 grupos. La del pan la pasa también el promedio de enero (277 piezas en 26 días).
4. **No contesta cuánta gente hace falta,** que el planteamiento v0.3 pedía calcular primero. Con la mezcla del caso II y los costos supuestos, el cruce está cerca de 11 %, con la misma fragilidad del punto 1.
5. **Parte del ingreso va sin costo.** En el caso II, 2,765 de los 10,341 MXN son otros alimentos, sin costo ni límite de existencias. Cualquier costo empeora ese resultado.
6. **El futuro no tiene días pesados.** Usa el promedio por día de la semana: 4 medias horas con más de 15 personas en 28 días. Del 1 al 28 de enero hubo 14.
7. **No es todavía dinámica de sistemas en Modelica.** Es una función que avanza una lista de 49 números cada media hora. No hay niveles ni flujos como componentes, ni diagrama que revisar en OMEdit, y no reutiliza `Cafeteria`.
8. **Los costos no son del dueño.** Pan, café, leche, avena, pérdida tolerable y mejora mínima vienen de un archivo de pruebas de Neon. Los 10,000 MXN eran un ejemplo de `CAMPANA.md`.

## Correcciones a lo mío

- "Campaña con más pan" la pedí yo. Aporta poco porque el límite es el café.
- En `CAMPANA.md` escribí que en horas llenas se va más gente sin pagar. Los registros tienen un conteo directo de salidas (`observacion`) que no usé: 5.5 salidas por cada 100 personas en las medias horas tranquilas y 3.4 en las llenas. "Sin pago observado" no es abandono.
- Los 85 MXN de `CAMPANA.md` no son el ticket promedio: son el precio de una bebida más un pan. Por eso no se pudieron reproducir.

## Cómo repetirlo

En la carpeta `campana`:

    bash revision/preparar_revision.sh
    omc revision/revision.mos

El primero solo prepara tablas con la preparación original del ejercicio; el cálculo es del segundo.
