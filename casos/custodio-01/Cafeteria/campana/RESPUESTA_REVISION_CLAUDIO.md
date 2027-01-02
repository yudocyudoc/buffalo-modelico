# Respuesta a la revisión independiente de Claudio

**Fuente:** [REVISION_CLAUDIO.md](https://github.com/yudocyudoc/buffalo-modelico/blob/72f223992155af021826e129200519804aa5f5da/casos/custodio-01/Cafeteria/campana/revision/REVISION_CLAUDIO.md) y [tablas de comprobación](https://github.com/yudocyudoc/buffalo-modelico/blob/72f223992155af021826e129200519804aa5f5da/casos/custodio-01/Cafeteria/campana/revision/RESULTADOS.md). Claudio reprodujo los resultados en OpenModelica y añadió contrastes y sensibilidades en su rama aislada. Este documento no ejecuta otra corrida ni modifica el modelo o el contrato.

## Dictamen

El experimento original es reproducible y sirve para probar el flujo de investigación → simulación → evaluación → descubrimiento de escenarios. **No permite cerrar la pregunta de negocio.** Las cuatro clases del informe de descubrimiento son una clasificación del diseño original, no familias robustas frente a incertidumbre del inventario inicial, abastecimiento y demanda temporal. La revisión demuestra que esta distinción tiene consecuencias materiales.

### Hallazgos que cambian el dictamen

| Hallazgo | Consecuencia para el ejercicio |
|---|---|
| Café inicial de 3.3–4.1 kg: caso +10 % cambia de −8,828 a +10,803 MXN | No hay estabilidad de signo en las perturbaciones probadas. El −447 MXN original sigue siendo reproducible para 3.7 kg, pero no representa robustamente el caso. El error medio del modelo de 0.68 kg no es una estimación de error de medición del conteo inicial. El rango de sensibilidad no es intervalo de confianza. |
| Regla de reposición de café de 2024, sin campaña: +7,361 MXN contra A0 original | Alternativa material omitida. El modelo sugiere interacción abasto–campaña. No prueba que el cambio sea realizable en SDSC o óptimo, ni incorpora todos los costos de capital, almacenamiento y de otros alimentos. |
| Más café + campaña: +3,545 MXN para el caso +10 %, relativo a la base con más café; +27,030 para +25 % | El efecto incremental debe compararse con la política de café correspondiente, no atribuirse a publicidad la mejora de abasto. No son utilidades reales. |
| Otros alimentos sin costo ni limitación: +2,765 MXN de los +10,341 MXN de ingresos del caso medio | La contribución con O=0 es una frontera optimista bajo aquella especificación, no un costo completo; debe conservarse un término de costo incremental desconocido o datos explícitos de costo/disponibilidad. |
| Perfil futuro promediado: 4 medias horas de carga alta vs 14 en el periodo real | El promedio elimina variabilidad relevante para escasez, pedidos y servicio. No es un estrés de días reales. |
| Puertas de validación | Comparación de una tabla por tramos con registros no valida dinámica de servicio; el comparador ingenuo de pan importa. El contraste endógeno nuevo de café (6 de 7 entregas en el día correcto) es valioso, pero retrospectivo y no ciego. |
| Salidas observadas y grupos sin pago | Las variables no son equivalentes ni identifican abandono causal. No debe defenderse la penalización por carga como relación empírica de abandono. |
| Estructura de implementación | La transición discreta conserva stocks y balance de flujos integrados, por lo que no carece de dinámica stock-flujo en sentido matemático. Sin embargo, no cumple la preferencia metodológica de este proyecto por niveles y flujos explícitos, conectables e inspeccionables en OMEdit. La objeción de Claudio es pertinente. |

### Qué pasa con la reducción de escenarios

La reducción 6→3 patrones→4 clases se conserva como resultado de **ese** diseño y esos umbrales. No se debe usar para afirmar que existen cuatro futuros económicos estables: el barrido de stock inicial de Claudio cruza distintas bandas de pérdida y ganancia en el caso intermedio. Tampoco se deben asignar probabilidades a las perturbaciones ni tomar el caso alto como robusto en todos los futuros posibles: resultó positivo solo en las perturbaciones ensayadas y con costos parciales. La revisión mejora la pregunta de reducción: primero representar las incertidumbres físicamente relevantes; después comprimir las trayectorias sin esconder cambios de signo y de política.

## Alcance propuesto para una única iteración correctiva (pendiente de autorización)

1. Refactorizar la estructura explícita de stocks de pan, café, leche, avena y pedidos en tránsito, con flujos y conexiones inspeccionables en OMEdit, preservando el inventario/gasto fijo de café previamente contrastados. Antes de cambiar política, comprobar equivalencia con las corridas de referencia en las mismas condiciones y explicar cualquier diferencia. No introducir bucles comerciales hipotéticos.
2. Conservar días y franjas reales como perfiles de estrés emparejados, no reemplazar su variabilidad por un promedio. Contrastar política de reposición y disponibilidad contra registros con el comparador sencillo, sin llamar abandono a la ausencia de pago.
3. Comparar un factorial mínimo 2×2 con el mismo perfil/estado: A0, solo más café (regla histórica 2024), campaña con abasto vigente, campaña con más café. Es necesario volver a correr A1 después del cambio de representación para que la comparación sea homogénea. El café individual es contrafactual en el modelo, no una acción acreditada en SDSC.
4. Usar la economía sintética declarada únicamente como ejercicio experimental. El costo incremental de otros alimentos no puede fijarse implícitamente a cero: debe quedar como parámetro condicional hasta disponer de costo declarado. No inventar costos de un dueño real. Calcular cruces de afluencia por barrido con intervalos/irregularidades de la malla, no declarar un único 11 % universal.
5. Reutilizar P0 y el contrato de Neon sin cambios; después aplicar nuevamente el descubrimiento de escenarios y verificar si sus clases se conservan ante las sensibilidades materiales, sin forzar su número. Si no hay estabilidad, documentar el límite y cerrar, no iniciar una cadena de nuevos modelos.

No se autoriza por esta nota una campaña real, una ampliación del método ni consumo de avances SDSC. No debe usarse el informe original como recomendación de inversión.
