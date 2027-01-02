# Descubrimiento y reducción de escenarios de la campaña — piloto finito

**Resultado del ejercicio Custodio 01.** Se aplica la secuencia propuesta en la [investigación SD + scenario planning](docs/deep-research-report_sd_shell.md#): trayectorias del modelo → familias de comportamiento → consecuencias que importan a la decisión → reglas interpretables → narrativas. No se reabre el modelo ni se amplía la malla.

**Fuente exacta:** [artefacto CI campana-contrato](https://github.com/yudocyudoc/buffalo-modelico/actions/runs/53289103243/artifacts/18461763148), 1,412,250 filas, SHA-256 de trayectorias.csv `9037dafe63fb8020710b96907369d674d1b7b27de6b69335effa5a630149128c`. 6 realizaciones no nulas × 3 acciones, 28 días. Se leyó el archivo completo y se usaron los 29 cierres diarios; el control nulo se excluye del descubrimiento, no de las comprobaciones previas. Se verifican independientemente los 12 resultados económicos incrementales del [experimento de Neon](https://github.com/yudocyudoc/buffalo-lab/blob/f8afcb6f2ded9db407c9affb1c975b0a688971e3/docs/EXPERIMENTO_DUENO_SINTETICO_CAMPANA.md).

## 1. Qué significa reducir incertidumbre en este ejercicio

No eliminamos mundos que no nos gusten ni inferimos la probabilidad de una historia. Reducimos el número de clases que el dueño necesita considerar, **conservando los miembros y las consecuencias que cambian la decisión**. La pregunta es si distintas condiciones generan patrones operativos y categorías económicas equivalentes respecto de las alternativas consideradas.

La malla de seis realizaciones es demasiado pequeña y correlacionada para ajustar y validar PRIM, CART o un agrupamiento estadístico de trayectorias. Se aplica un descubrimiento finito por igualdad de rasgos temporales y refinamiento económico; es una implementación mínima de la lógica de Scenario Discovery, no una afirmación de haber ajustado el algoritmo completo de Dynamic Scenario Discovery de Kwakkel et al. Las reglas se verifican dentro del diseño, sin extrapolación.

### Criterios de clasificación

1. **Patrón dinámico primario (A1):** signos del acumulado incremental de contribución antes de pauta a los días 7, 14, 21, 28; secuencia booleana diaria de ingreso inferior a A0 (diferencia < −$0.50); secuencia diaria de falta de café (incremento de bebidas no atendidas por café > 0.01). Los límites de ruido son los de los análisis de Neon y no se consideran umbrales causales. Se usa la secuencia exacta, no solo el conteo de episodios.
2. **Consecuencia económica de A1 y A1+pan:** con los costos hipotéticos del dueño (pan $12/pza, café $200/kg, leche $28/L, avena $42/L, pauta $10,000), clasificar separadamente cada alternativa en pérdida superior a $2,000, resultado no positivo dentro de tolerancia, ganancia positiva inferior a $250, o ganancia material ≥ $250. Son los umbrales declarados en el experimento previo; no se asignan probabilidades.
3. Una clase final reúne únicamente realizaciones con igual patrón primario y categorías económicas de **ambas** acciones. Se mantienen intervalos mínimo–máximo, secuencias completas y miembros, incluidos los cambios de signo de la contribución marginal de más pan. Se comprueba también una versión estricta que conserva la secuencia exacta de A1+pan.
4. El acumulado antes de pauta es ingreso incremental menos costo físico de compras neto del ajuste de inventario útil desde el estado inicial. No se inventa una fecha de pago de publicidad. Se resta la pauta completa únicamente al horizonte de 28 días. No se interpreta como caja ni utilidad diaria.

Estas son decisiones metodológicas explícitas de esta prueba retrospectiva; no fueron criterios preregistrados antes de conocer los datos. No se afirma validación fuera de muestra.

## 2. Tres familias de comportamiento temporal

| Familia obtenida | Miembros | Signos de contribución antes de pauta en semanas 1–4 (A1) | Días A1 con ingreso inferior | Días A1 con falta de café |
|---|---|---|---|---|
| Contracción persistente | Bajo | − − − − | 28/28 | 4/28 |
| Captación con interrupciones | Medio, MedioVida2, MedioCarga, MedioSinRespaldo | + + + + | 6/28 | 7/28 |
| Captación alta con mayor escasez | Alto | + + + + | 7/28 | 9/28 |

Los cuatro miembros intermedios tienen **los mismos días exactos** de ingreso inferior (2, 9, 12, 15, 22, 27) y de falta de café (2, 7, 9, 12, 15, 22, 27) para A1. En Alto, 7 también es día de ingreso inferior; aparecen dos días adicionales con falta de café (18, 20). En Bajo, el ingreso queda por debajo de la referencia todos los días, incluso cuando no falta café. El patrón financiero anterior a la pauta revela que vender menos todos los días y tener ingresos intermitentes no son el mismo problema.

La contribución acumulada **antes de pauta** en semana 4 es −$746 para Bajo, +$8,844 a +$10,043 para la familia intermedia, y +$18,679 para Alto. Estos saldos todavía no han pagado publicidad; no equivalen al resultado final neto.

## 3. Cuatro escenarios económicos finales

| Escenario | Condición en el diseño | ΔJ(A1) MXN | ΔJ(A1+pan) MXN | Consecuencia |
|---|---|---:|---:|---|
| 1. Descuento a la clientela habitual | Bajo | −10,745.62 | −11,961.34 | Pérdida supera la tolerancia declarada en ambas |
| 2. Captación que no recupera la pauta | Medio, MedioCarga, MedioSinRespaldo | [−1,156.47, −447.38] | [−1,168.40, −449.04] | Ambas dentro de tolerancia, pero sin ganancia |
| 3. Captación en equilibrio frágil | MedioVida2 | +43.42 | +29.75 | Ambas positivas, pero sin materialidad |
| 4. Captación que supera la pauta | Alto | +8,678.90 | +8,572.02 | Ganancia material en ambas; A1 tiene mayor contribución |

**6 → 4** clases finales, reducción del 33.3 % en la cantidad de casos a narrar, cobertura de los seis miembros del diseño. No se ha reducido 33.3 % la incertidumbre del mundo. Se evita una reducción engañosa a dos clases según la acción seleccionada: A0 bajo el contrato en los escenarios 1, 2 y 3, A1 en 4 (admisibilidad de negocio, no API). La pérdida intolerable y la pequeña ganancia positiva no son la misma historia.

Dentro de la clase 2, el efecto de aumentar pan (ΔJ(A1+pan)−ΔJ(A1)) va de −$11.93 a +$181.45. No se reemplaza por una media ni se afirma dominancia. Los máximos y mínimos se conservan para ambas políticas y para los rasgos operativos seleccionados. En particular, los paquetes rechazados por falta de pan varían de cero a 9.57 con A1 y de cero a 2.74 con A1+pan. La variante sin respaldo sigue siendo visible.

### ¿Qué se perdería con cuatro clases?

En A1+pan, MedioCarga tiene ingreso inferior también el día 22 (6 días en total), mientras Medio y MedioSinRespaldo solo tienen 5 días. Si el usuario necesita conservar **las secuencias exactas de ambas acciones**, se refina el escenario 2 en dos subclases: Medio + MedioSinRespaldo, y MedioCarga. Resultado: 5 clases, no 4. Las dos versiones se guardan en el JSON; el expediente principal conserva cuatro historias con la variante de mayor carga explícita. Una clase no sustituye un miembro ni una trayectoria.

## 4. Qué incertidumbres separan los escenarios

Regiones descriptivas en la malla experimental, **inferidas después de clasificar**, no probabilidades:

| Clase final | Regla corta sobre las condiciones simuladas | Cobertura | Densidad |
|---|---|---:|---:|
| 1 | incremento = 0 % | 1/1 | 1/1 |
| 2 | incremento = 10 %, pan de un día | 3/3 | 3/3 |
| 3 | incremento = 10 %, pan de dos días | 1/1 | 1/1 |
| 4 | incremento = 25 % | 1/1 | 1/1 |

Cobertura = miembros de la clase encontrados por la regla / miembros de esa clase. Densidad = coincidencias correctas / todas las coincidencias de la regla. Los valores 100 % son **ajuste dentro de seis realizaciones**, no capacidad predictiva. No se utilizarán como test de generalización.

**Advertencia científica importante:** los ejes `inc`, `agrega` y `nuevoPaquete` reproducen exactamente las tres clases dinámicas. En la malla, más afluencia co-varía con mayor aceptación de paquetes. No podemos aislar cuál de estos ejes es el responsable del patrón. Para el escenario intermedio sí se varió la vida del pan manteniendo los parámetros comerciales fijos: en esa comparación simulada es decisiva para cambiar de pérdida a ligera ganancia, pero la vida útil real no está identificada. No se confunde este resultado con evidencia comercial o prueba de una vida útil de dos días.

### Sensibilidad a las preferencias económicas

Reclasificar la misma contribución antes de pauta con presupuestos hipotéticos de $9,000, $10,000 y $11,000 y umbrales de materialidad de $0, $250 y $500 produce 4–5 clases. Por ejemplo, con pauta $9,000 y umbral $500, MedioSinRespaldo se separa de Medio; con pauta $11,000 y umbral $250, MedioCarga se separa por superar la pérdida tolerable en ambas políticas. No es una simulación de qué sucede si se compra otra cantidad de publicidad: se mantiene **fija** la respuesta comercial. La reducción depende de la pregunta y de los umbrales del dueño, no de un número universal de historias.

Frontera exacta dentro de la clase 2 a costos fijos: A1 recupera la pauta en todos los miembros observados si esta fuera ≤ $8,843.53, y no en ninguno si es superior a $9,552.62; entre ambos hay resultados mixtos. A1+pan tiene fronteras correspondientes de $8,831.60 y $9,550.96. Solo es válido **manteniendo la respuesta simulada** y los demás costos constantes. No es una estimación de elasticidad publicitaria.

## 5. Narrativas y señales, no pronóstico

| Escenario | Historia plausible bajo sus condiciones | Señal a observar en una prueba real |
|---|---|---|
| 1 | Los descuentos desplazan compras que ya se habrían realizado; la afluencia no cambia y el ingreso diario cae persistentemente. | Entradas, compras que ya eran habituales, precio neto por transacción. |
| 2 | La captación crea actividad adicional, pero los episodios de escasez limitan la contribución y no se recupera la pauta. | Entradas junto a faltantes por franja, compra alternativa/rechazo del paquete y costo consumido. |
| 3 | El mismo patrón de afluencia y escasez de bebidas, con vida alternativa del pan, deja una ganancia económicamente inmaterial. | Inventario útil de pan por lote al cierre y siguiente apertura; no basta observar afluencia ni café. |
| 4 | La demanda adicional y la aceptación de los paquetes convierten suficiente volumen en contribución, aunque aumenten los episodios de desabasto. | Entradas, mezcla de compras, insumos faltantes y contribución incremental acumulada. |

**Señales no discriminantes:** el día 2 hay ingreso inferior y falta de café en las seis realizaciones de A1, por lo que un día malo no distingue los escenarios. Los casos 2 y 3 también tienen la misma secuencia primaria de 28 días. No se ha identificado un indicador anticipado validado que los separe: la diferencia se reconoce en el valor de inventario de pan y en las consecuencias económicas. Los días concretos de la simulación no son fechas a pronosticar en una campaña real. Comparar contra A0 exige un comparador válido o una estimación de referencia; no es una observación directa del contrafactual.

## 6. Reproducción y cierre

- [Código de reducción](descubrir_escenarios.py) y [resultado estructurado, incluyendo series diarias y rangos](resultado_descubrimiento.json).
- Descargar el artefacto CI original y extraerlo; ejecutar `python descubrir_escenarios.py /ruta/al/artefacto --salida resultado_descubrimiento.json`.
- Se verifica SHA-256, completitud de 29 cierres y variables requeridas, reconciliación de los 12 resultados de contribución con Neon (tolerancia 0.015 MXN por redondeo), cobertura de los seis miembros, homogeneidad de clases, conservación de extremos y cobertura/densidad de las reglas dentro del diseño. Se conserva el resultado de sensibilidad más fina.
- La incertidumbre subyacente no se ha eliminado: continúa sin observarse la respuesta real a pauta/descuento, la caducidad efectiva y el servicio dinámico. No se afirma un escenario más probable. No se gastaron avances SDSC ni se cambió OpenModelica o el núcleo del contrato.

**Resultado:** el informe narrativo previo pasa de tres historias editoriales a cuatro clases justificadas por las trayectorias y consecuencias económicas. La clasificación más útil depende de qué diferencias se requieren conservar; el refinamiento a cinco es necesario si se quieren conservar las secuencias diarias de ambas alternativas. No se necesita ampliar la investigación para declarar este resultado experimental.
