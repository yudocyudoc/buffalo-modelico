# M-02 · ¿El modelo explica el sistema?
**Pregunta de validez**, no de maximizar el ajuste. Subproblema: la caja de una cafetería. M-01 reprodujo compras pero no las colas ni los abandonos. Comprobamos si la representación continua es suficiente y si una cola de eventos aporta evidencia de un mecanismo. El resto de la cafetería no se sustituye en esta prueba: no se puede certificar su comportamiento global a partir de este módulo.

## Protocolo fijado antes de ejecutar
| Puerta | Evidencia necesaria | Si falla |
|---|---|---|
| V0 · Verificación matemática | Conservación, no negatividad, pulso de 3 grupos con 1 y 2 cajeros | Error de implementación: no interpretar resultados |
| V1 · Medición | Sensor de entradas (personas), muestra de tamaño de grupo, fotos en grupos, cobros por folio sin duplicar partes, turnos | No identificar parámetros que no se midieron; informar incertidumbre |
| V2 · Comportamiento | Contraste de medias de fila, frecuencia de fila ≥2, ventas presenciales registradas y abandonos | Modelo no suficiente para explicar caja en ese dominio |
| V3 · Transferencia | Enero 2024 estima parámetros; enero 2025 es diagnóstico ya conocido; febrero 2025 no se usa para estimar, ni seleccionar constantes | No declarar que el modelo se transfiere |
| V4 · Intervención externa | Modificación pareada de capacidad (misma historia y entradas externas), predicción congelada de efecto sobre filas, abandonos, cobros y resto del negocio, comparada con SDSC | No recomendar el cambio |
| V5 · Decisión | Las diferencias entre estructuras compatibles no alteran una decisión dentro de su costo y riesgo | Mantener rivales o medir la diferencia que decide |

**M-02 cubre V0–V3 solamente.** El pulso controlado verifica el programa; no es evidencia de V4. El próximo experimento, si hay candidatos admisibles, será una intervención en el mundo externo. No se debe dar por certificado el modelo de negocio.

## Alternativas factoriales
| Representación | 45 s fijos | Estimación de cobros Jan 2024 |
|---|---|---|
| Nivel continuo M-01 (misma ley de servicio y abandono) | A | B |
| Grupos enteros FIFO: servicio de duración fija, paciencia de 480 s | C | D |

```text
Sensor → estimar grupos con muestra 2024 → admitir fracción histórica
                                          |
                               ┌──────────┴──────────┐
                               |                     |
                        [Nivel continuo]      [Grupos esperando]
                        cobra / abandona           ↓ inicio
                                              [En atención]
                                                    ↓ fin
                                                 Cobros
```

**No es la cafetería entera**: la proporción que alcanza caja se calcula desde enero 2024 (descuento de no-formación y falta de mesa), y se mantiene fija. No reproduce su retroalimentación, ni barra, ni recambio. Este recorte permite examinar la cola, pero no atribuir causalmente errores de ventas totales a caja. Se simula con las entradas contemporáneas, no es un pronóstico ex ante. Las compras y abandonos del mes de evaluación no alimentan la simulación. Los turnos indican capacidad programada, no disponibilidad real. Cada grupo discreto tiene hora intraintervalo simulada, nunca una hora inventada presentada como observación. Dos realizaciones predefinidas, misma masa redondeada acumulada.

La mediana de intervalos entre los primeros dos cobros por folio en una ventana de 5 min con foto de ≥2 esperando y un cajero programado es **un proxy**, no un cronometraje. Se exigen diez intervalos positivos para probar la alternativa medida; si no hay, se conserva 45 s y se marca el contraste medido como no acreditado. Se descartan devoluciones y pagos remotos. La muestra histórica puede no representar todo el día. Cambia también la semántica del abandono entre flujo y cola FIFO (hazard frente a límite de espera): no atribuir un eventual éxito solo a la discretización.

## ¿Cuándo dejamos de modificar?
Se fijan tolerancias de ingeniería, no verdades estadísticas: error absoluto ≤30 % en masa total de fotos de fila y frecuencia de fotos ≥2 (mínimo de 5 conteos), ≤10 % en folios pagados y ≤30 % en abandonos (mínimo de 5). Además no debe perder ante la regla de conversión histórica con las mismas entradas en pagos y abandonos. Se reportan MAE, aciertos y falsas alarmas, pero la posición exacta de llegadas dentro de 5 min no está observada; no exigimos acertar el segundo de cada episodio. El umbral es provisional y no debe cambiarse después de ver el resultado. Ambas realizaciones deben pasar para admitir una representación discreta, no escoger la afortunada. Reportar cada cafetería y mes sin compensaciones.

- Si V0 falla: corregir exclusivamente el error de ejecución, no las hipótesis.
- Si V1–V3 fallan: registrar el residuo. No hacer rondas de ajuste sobre febrero; formular una causa distinguible y solicitar evidencia independiente. Si no hay evidencia que pueda separarla, **detener expansión** y declarar límite.
- Si V0–V3 pasan: **congelar y dejar de mejorar por ajuste**; solo procede examinar V4 en una intervención independiente.
- Si V4 y V5 pasan para la pregunta y escala específicas: dejar de modificar el modelo para esa decisión. Si distintas estructuras admisibles producen la misma decisión, no es necesario resolver cuál es verdadera.
- Reabrir por cambio de propósito, evidencia nueva, error material, o decisión que difiera entre modelos. No por una pequeña mejora numérica del ajuste.

Los modelos de espera no son intercambiables con las fotos de artículos de barra. El campo sensor de fila tampoco es el conteo manual usado como referencia. Se preservan todos los registros originales de siete fuentes y solo se amplía la agenda de observación. No leer tablas de verdad de SDSC.
