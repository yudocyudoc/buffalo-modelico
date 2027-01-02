# Por qué fallaron M-03 y M-04

Los cuadernos [M-03](../../m_03_caja_corresponde.ipynb) y [M-04](../../m_04_por_que_regresa.ipynb) guardan sus resultados. Aquí está lo que se averiguó después, con las mismas cafeterías. **Nada de esto cuenta como acierto:** los números 75 y 53 ya se habían visto.

## M-03 · La caja, número 75

Correspondió en cuatro de seis mundos. Falló en «otro cajero» y en «doble».

### «Otro cajero»: la persona nueva no está siempre

El modelo suponía dos cajeros a toda hora. En SDSC la persona nueva descansa, falta y toma su pausa.

| Segundo cajero | Abandonan | Fila |
| --- | --- | --- |
| Siempre presente (M-03) | 45 | 861 |
| Con los turnos reales | 62 | 1,074 |
| Y media hora de pausa | 63 | 1,297 |
| **SDSC** | **81** | **1,307** |

Con un cajero la pausa casi no se ve, porque se interrumpe si llega alguien. Con dos se toma completa. Eso no está en los registros de antes de contratar: hay que preguntarlo.

### Exagera a quienes no se forman

En la base cuenta 770 contra 424, y con otro cajero **invierte el sentido**: SDSC baja 31 y el modelo sube 24.

- Cerca de la mitad del exceso es un error de medición. Se usaron de 74 a 100 segundos por artículo en la barra; lo correcto ronda los 68. Al corregirlo, la base baja a 594.
- El resto **sigue sin explicación**, y el sentido sigue invertido. No es que la barra se acelere con más pedidos: su ritmo casi no cambia.

### La poda no es estable

Comparando los sorteos 906, 907 y 75, siempre hacen falta el trabajo interno de la caja, ver la fila, la barra y los tiempos variables. Siempre sobra el trabajo interno de la barra. La paciencia medida, la de la mañana, llegar juntos y el apoyo cambian de veredicto según el sorteo.

## M-04 · El regreso de la gente, número 53

La explicación se sostuvo: 2.0 puntos de error contra 2.5 de la mejor rival. Falló en «dos horas» y en «doble».

| Tercer mes | Dos horas | Doble | Error en los cinco cambios |
| --- | --- | --- | --- |
| SDSC | −12.7 % | −12.3 % | |
| M-04 | −18.7 % | −31.7 % | 4.1 puntos |
| Clientela separada en cinco horarios, mismos números | −11.1 % | −31.5 % | 3.6 |
| Además, no encontrar mesa no cuenta como mala visita | −11.9 % | −15.1 % | 1.1 |

- **Dos horas:** la caída está entre las 12 y las 14 h (−53 y −57 %), y en la mañana casi no hay. Tratar a la clientela como una sola la exagera.
- **Doble:** no encontrar mesa aleja mucho menos que hartarse de la fila.
- «Tardan» pasa de 280 a 47 días con estas correcciones. Ninguno de los dos valores debe usarse todavía.

`python m04_por_horario.py` reproduce estos números.

## Límites

- El código del diagnóstico de M-03 no se conservó como archivo; solo quedan sus números.
- Se hizo con una copia en Python de los modelos, que da los mismos resultados que OpenModelica en estos casos.
- Para separar la falta de mesa se usó `conteo`, una fuente que un negocio no tiene.
