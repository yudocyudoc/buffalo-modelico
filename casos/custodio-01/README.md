# Custodio 01 · Un día de cada tres, sin leche

Cafetería sintética de SDSC consultada solo por la API del custodio. Enero de 2024 a enero de 2025. Trabajo del 1 de enero de 2027.

**Pregunta:** ¿qué le pasa a este negocio y qué conviene hacer?

**Respuesta corta:** compraban leche de más, se echaba a perder y eso los dejaba sin leche un día de cada tres. Bajar el tope de compra lo corrigió: la venta por persona que entra subió 17 % [11, 23]. Sigue sin explicación por qué entra menos gente desde noviembre.

![Leche al cierre y venta diaria](resultados/leche.png)

## Qué creíamos

Nada en particular. Veníamos de estudiar filas (M-03) y el regreso de la gente (M-04), y era fácil suponer que aquí también sería la fila. No lo fue: casi nunca hay cuatro grupos formados.

## Qué dicen los registros

**El ciclo de la leche se repite todo 2024, cada tres días:**

1. Llegan 110 litros.
2. Se usan unos 24 en dos días.
3. Al tercer día el resto ya no sirve. La leche amanece en cero, y solo entonces se pide otra vez.

| En 2024 | |
| --- | --- |
| Días sin bebidas con leche | 122 de 366 |
| Leche comprada / usada | 13,420 / 3,361 litros |
| Venta en un día sin leche | −49 % (±2), sin efecto de día de la semana, festivos ni lluvia |
| Gente que entra ese día | no baja (+6 % ±4) |
| Venta que faltó en el año | 469,708 MXN, 19.5 % de la venta |

La leche tirada no aparece como merma: esa tabla solo registra comida.

## Qué se hizo

Punto de pedido y tope de compra al 30 %, durante 28 días (`POST /experimento`, acción `abasto`). Todas las peticiones, también las 20 rechazadas, están en [solicitudes.json](solicitudes.json). Las 22 de abasto encajan con una regla sencilla: la API acepta solo si el factor del tope es igual o mayor que el del punto, y el que no se manda vale 1.

| | Octubre a diciembre | Con el cambio, 4 al 30 de enero |
| --- | --- | --- |
| Días sin leche | 30 de 92 | 1 de 27, el de arranque |
| Leche comprada, L por día | 37.1 | 15.4 |
| Leche tirada, L por día | 28.1 | 3.0 |
| Folios por cada 100 que entran | 53.2 | 58.4 |
| Venta por persona que entra, MXN | 51.9 | 60.6 |
| Venta por día, MXN | 6,323 | 7,337 |

A igual entrada de gente, son 1,059 MXN más por día.

## Las predicciones, contra lo que pasó

La [predicción 1](prediccion_1.json) se escribió para otro plan, que la API rechazó. La [predicción 2](prediccion_2.json) es la del plan aplicado.

| Predicción | Resultado | |
| --- | --- | --- |
| 1 · Días sin leche: 5 o menos de 28 | 1 de 27 | se cumplió |
| 1 · Folios por 100 entradas: 58 a 61 | 58.4 | se cumplió |
| 1 · Venta: +15 a +20 % | +17 % por persona que entra | se cumplió |
| 1 · Entradas: sin cambio claro | 121.0 contra 121.9 | se cumplió |
| 1 · El café no debe faltar | **en cero 2 de 27 días** | **falló** |
| 2 · Leche tirada: 2 a 3 L por día | 3.0 | se cumplió |
| 2 · Leche comprada: 10 a 17 L por día | 15.4 | se cumplió |
| 2 · El hueco solo se cierra si el punto actual es la mitad del tope o más | se cerró con un punto de 44 a 50 % | **el límite estaba mal** |

**El último error importa.** Mi balance suponía que el pedido se decide al abrir. Los registros muestran que se decide **al cerrar**: piden cuando quedan 14.5 litros o menos, y nunca con 16.5 o más. Con el supuesto equivocado y el punto real, habría anunciado que el hueco seguía. El resultado salió bien en parte por suerte. Con el pedido al cierre, el balance reproduce los dos periodos:

| | Compra, L por día | Tira, L por día | Días en cero |
| --- | --- | --- | --- |
| Antes: registros / balance | 36.7 / 35.4 | 27.5 / 27.1 | 33 % / 32 % |
| Con el cambio, desde el 5 de enero: registros / balance | 16.0 / 15.5 | 3.2 / 2.6 | 0 % / 1 % |

## Qué queda abierto

- **Cada vez entra menos gente.** Sin lluvia, festivos ni día de la semana, noviembre queda 13 % (±8) abajo de enero y diciembre 22 % (±7). La leche no lo explica: faltó igual todo el año, y en los 28 días la entrada no subió. No hay conteo histórico de peatones, así que no se sabe si pasa menos gente o si entra menos de la que pasa.
- **El café y la avena.** La API mueve todos los insumos juntos. El café llegó a cero dos días y la avena 12. En un negocio real se cambiaría solo la leche y la avena.
- **Un solo negocio, 27 días, contra su propio pasado.** No hay un gemelo sin el cambio.

![Entradas por mes contra enero](resultados/entradas.png)

## ¿Qué regla evita el hueco sin dejar sin café?

Ya está en OpenModelica, con leche de hoy y de ayer, pedidos en camino y los cuatro insumos atados a la misma política: [C-02](c_02_abasto.ipynb), con sus [resultados](modelo/resultados.json) y el modelo [Abasto.mo](modelo/Abasto.mo).

![Qué deja cada regla](modelo/politicas.png)

| Simulación con la gente de 2024 | Venta, MXN por día | Leche perdida, L por día | Sin leche | Sin avena | Sin café |
| --- | --- | --- | --- | --- | --- |
| La original | 6,514 | 27.4 | 33 % | 50 % | 0 % |
| Todo al 30 %, lo aplicado en enero | 7,368 | 3.1 | 2 % | 32 % | 8 % |
| Todo al 40 %, lo mejor de la API | 7,764 | 5.6 | 6 % | 27 % | 2 % |
| Solo leche y avena al 30 % | 8,070 | 2.3 | 1 % | 31 % | 0 % |
| Cada noche, contando solo lo que servirá | 8,402 | 1.5 | 0 % | 1 % | 0 % |

- **Corresponde:** medido con enero a junio de 2024, acierta todos los días con y sin leche de julio a diciembre (175 de 175) y se aparta 6 % en la venta diaria. El café se desfasa unos días.
- **Con 2024 no se podía asegurar que el cambio funcionaría.** El punto de la leche no se ve en esa historia, y según su valor quedaban de 0 a 35 % de días sin leche.
- **El problema de fondo:** al cerrar, la regla cuenta leche que caduca esa noche.
- La [predicción 3](modelo/prediccion_3.json), para 28 días al 40 %, está congelada y **sin ejecutar**.

## Siguiente pregunta

¿Vale la pena gastar un avance en el 40 %? Prueba el modelo, pero en 28 días no se notaría en la venta (−3.5 a +8.5 %). La regla que más cambia la venta no existe en la API: habría que agregarla a SDSC.

## Cómo se trabajó, y sus límites

- El mundo se eligió al azar, sin ver cuál es. La sesión se abrió con 1,000 puntos y 12 avances para tener todas las fuentes, en lugar de los 6 y 2 normales. Quedan 9 avances.
- No se leyó el generador. Para encender el custodio se vieron nombres de archivos, argumentos de línea de comandos y las firmas de la fachada. Quien investigó ya había leído una versión anterior de SDSC.
- Tres de los 12 avances se usaron: un día para saber si la sesión avanzaba, un día con factor neutro y los 28 días del cambio.
- El archivo de la sesión contiene la configuración del mundo. **No está aquí** y quien investiga no debe abrirlo: lo guarda Enrique como `custodio-01_sesion_privada.zip`. Para seguir el caso, descomprimirlo y ejecutar `python codigo/custodio.py servir RUTA_SDSC CARPETA`, con SDSC en la revisión de abajo.

## Reproducir

```bash
pip install numpy pandas matplotlib
python codigo/analizar.py        # todos los números y las figuras, desde evidencia/
python codigo/balance_leche.py   # el primer balance, en Python; lo reemplaza C-02
```

| Carpeta | Contenido |
| --- | --- |
| `evidencia/` | Las 16 fuentes de la API al corte 2025-01-30, comprimidas |
| `resultados/` | `resultados.json`, `balance.json`, `dias.csv` y las figuras |
| `c_02_abasto.ipynb` | El modelo en OpenModelica: abre en Colab, o corre con el flujo `C-02 abasto nativo` de GitHub Actions |
| `modelo/` | `Abasto.mo`, diagramas, figuras, `resultados.json`, `politicas.csv` y la predicción 3 |
| `codigo/` | `analizar.py`, `balance_leche.py`, `descargar.py` y `custodio.py` (encender uno nuevo) |
| `estado_inicial.json`, `estado_final.json` | Respuestas de `GET /estado` |

SDSC: rama `investigacion/clientela-evidencia`, revisión `fe1b70964ffde85d0dab4263cc2a3a7eafe6ade7`.
