# Buffalo · OpenModelica y contrato matemático
**Documento 3 de 3 · Versión 0.3 · 2 de enero de 2027 · Borrador técnico**

## 1. Finalidad y límites

OpenModelica formaliza las hipótesis dinámicas y simula consecuencias condicionadas. El contrato matemático contrasta esas consecuencias con observaciones, caracteriza incertidumbres, evalúa acción y riesgo, estima qué información es discriminante o útil para decidir y ayuda a delimitar la continuación de la investigación. Ninguno garantiza por sí solo que una estructura represente la realidad.

Este documento no propone una arquitectura de agentes, un contrato v1.3 universal ni una reescritura del v1.2. El núcleo matemático de decidir.py se reutiliza sin modificarlo; **no es un contrato enchufable directamente a la campaña**. Implementar exclusivamente un adaptador delgado, aislado dentro de buffalo-modelico (ruta propuesta: casos/custodio-01/Cafeteria/campana/adaptador/, rama nueva derivada de custodio-01-sin-leche), siguiendo el precedente de transferencia_abasto. Mantener intactos prototipos/contratacion/, sus pruebas y el adaptador de abasto. Los nombres de carpeta/rama son propuestas, no cambios realizados. Obtener decidir.py y sus dependencias por referencia a una revisión identificable de buffalo-lab; registrar el commit exacto antes de ejecutar. No editar el núcleo ni duplicar su lógica.

La integración metodológica es SD → exploración EMA → descubrimiento de familias de comportamiento (Dynamic Scenario Discovery) → evaluación y narrativas de Scenario Planning como salida. El contrato interviene transversalmente, también en contraste y selección de señales; no modifica la metodología SD.

## 2. Modelo dinámico incremental

Reutilizar Cafeteria/package.mo de buffalo-modelico (rama custodio-01-sin-leche), sus insumos, regla de abasto y flujos de consumo/caducidad. El modelo ya utiliza componentes de SystemDynamics en Modelica. La evaluación previa campana.mos multiplica la entrada por 1.10, 1.25 o 1.50 y calcula disponibilidad de insumos; **no representa el mecanismo de publicidad, promoción ni saturación de caja/barra/mesas/pan**. Tampoco identifica causalidad de la caída de visitas. Debe conservarse como referencia de sensibilidad, no como estimador del efecto de pauta.

### Línea base y separación de conocimiento

t = 0 al cierre del 30 de enero de 2025, política punto y tope al 30 %, primer día 31 de enero y último 27 de febrero; confirmar estado efectivo con el custodio. Las tres alternativas comparten estado y exógenas; A0 y A1 mantienen idéntica política operativa y A1+pan modifica únicamente el pedido de pan además de la campaña. No comparar campaña de 2025 con operación de 2024 como si fueran pares. A0 y A1 conservan idéntica regla de pedido de pan dulce y pan_factor verificados al corte. Modelar disponibilidad por balance físico y competencia de paquetes con ventas habituales, no por un sobrante promedio fijo. A1+pan es la tercera alternativa principal: variar solo pan_factor respecto de A1, incluir compras y merma adicionales y comparar con A0 y A1.

- Componente comercial: sensibilidad a captación por pauta/descuento y canibalización. No hay identificación directa de esa respuesta en el caso; representar rangos con evidencia externa y escenarios condicionados. 
- Componente operativo: reutilizar y contrastar pan, café, leche, y capacidad/congestión. Los registros permiten contrastar mecanismos y resultados dentro de lo observado. CAMPANA.md reporta 151/366 días sin sobrante de pan (no identifica hora de agotamiento); en la muestra de enero la proporción de grupos sin pago observado llega a 24 % ± 9 en el tramo de 16+ **personas** entrando por media hora. El tramo contiene solo 96 grupos de los 1,461 observados. Se mide ausencia de pago observado, no un abandono causal por espera; la espera a entrega se registra solo si hubo compra. El canal observacion tiene conteos de salidas y debe contrastarse separadamente. No es una tasa causal transferible a cualquier carga. Los porcentajes de agotamiento de café bajo demanda incrementada son resultados simulados, no registros. 
- Evaluar si estas restricciones modifican la frontera lineal de CAMPANA.md, incluida la posibilidad de respuestas no monótonas o pérdidas. No presuponer que exista concavidad, saturación o un punto de equilibrio único. Si el cálculo sencillo basta, reportarlo.

### Construcción por capas (solo ampliar si cambia las conclusiones)

| Capa | Representación mínima | Contraste principal |
|---|---|---|
| Referencia | Demanda presencial base por calendario/franja; política operativa vigente; insumos existentes | Afluencia, ventas, agotamiento e inventario fuera de calibración |
| Campaña | Entrada de demanda adicional condicionada por publicidad/paquete, respuesta nula incluida, selección de compras y sustitución | Evidencia externa y observaciones de redención/entradas si se dispone |
| Pan/producto | Stock útil de pan, recepción, venta/consumo y merma cuando disponibilidad restringe paquetes | Compras, conteos, ventas, días de agotamiento |
| Servicio | Capacidad de atención y grupos sin pago observado; abandono solo como mecanismo respaldado o hipótesis; detalle de cola si es necesario para representar el cuello | Espera de compradores, grupos sin pago y carga por franja |
| Persistencia | Stock de clientes activos o potenciales exclusivamente si se justifica con evidencia y es pertinente al horizonte | Visitas repetidas observadas o escenarios explícitamente hipotéticos |

Stocks representan cantidades acumulables con unidad y estado inicial. Flujos modifican stocks en unidades/tiempo; precio, gasto publicitario, tasa de conversión y coeficientes son variables auxiliares o parámetros, no stocks. Un modelo de clientela no es obligatorio: una perturbación exógena de afluencia puede responder preguntas condicionales, pero no predecir qué efecto producirá la pauta. Si no hay evidencia de una relación presupuesto → visitas, representar escenarios de impacto y umbrales, no inventar una función de respuesta.

Ejemplo conceptual de ecuaciones (no modelo implementado):

- Inventario de pan útil (piezas): dI/dt = recepción - consumo - merma, con eventos de reposición si se necesita.
- Demanda presencial: entradas base + entradas inducidas, incluyendo interacción publicidad/descuento cuando haya respaldo. No sumar porcentajes de estudios independientes.
- Ventas de paquete: compras elegibles atendidas, restringidas por disponibilidad de ambos productos y capacidad; distinguir compradores de café+pan existentes, compradores de café solo que agregan pan al migrar al paquete, otros desplazamientos y clientes incrementales; cada venta consume las piezas de su composición.
- Si existe evidencia de una acumulación temporal de clientela: dC/dt = incorporación - pérdida, ambas en clientes/tiempo, con una relación no duplicada entre clientela y tasa de visita. La estructura y sus funciones deben justificarse y contrastarse; si no, mantener persistencia como escenario hipotético.

La dinámica de sistemas es el enfoque central. Teoría de colas/eventos discretos solo complementan cuando la granularidad necesaria para capacidad y espera supera la aproximación agregada. No sustituir sin justificación el modelo de stocks y flujos por regresiones o ecuaciones de demanda aisladas.

### Procedimiento de modelado

1. Medir en registros y revisar hipótesis al descubrir discrepancias; documentar unidades, estado inicial y función de cada enlace.
2. Representar estructuras rivales compatibles. Separar parámetros medidos, identificados, transferidos, inciertos y supuestos exploratorios.
3. Comparar series temporales e indicadores por franjas; utilizar separación temporal calibración/validación cuando el material lo permita. Los indicadores seleccionados deben corresponder con registros reales de la fuente sintética y no con variables ocultas de SDSC.
4. Validación técnica: balance de masa y no negatividad, pruebas de unidades/condiciones extremas, campaña nula y recuperación del modelo base, no venta de paquetes sin insumos, continuidad al activar/desactivar la campaña, tolerancias y eventos. Revisar gráficas, residuales y comportamiento fuera de calibración; compilación correcta no equivale a validez empírica.
5. Ejecutar A0/A1/A1+pan desde el mismo estado e insumos exógenos para cada mundo o realización. Exportar trayectorias reproducibles. Pauta sola y descuento solo quedan fuera de la primera fase. Mantener en la salida las incertidumbres no resueltas.
6. Revisar hipótesis cuando el contrato o la observación detecten una incompatibilidad material. No modificar parámetros sin evidencia para hacer coincidir el resultado.

### Puerta de validación antes de la campaña

Reproducir primero los conteos publicados (151/366 días sin sobrante, 8.7 folios/día elegibles, estimación de 223 MXN/día y proporciones por carga) a partir de registros con filtros, denominadores y comprobación independiente; son antecedentes, no parámetros certificados. Los cálculos descriptivos pueden realizarse en Python o MOS; el balance dinámico y predicciones deben ejecutarse en OpenModelica.

Propuesta de aceptación inicial, fijada antes de ejecutar nuevas calibraciones: en el periodo operativo de contraste, error absoluto de la media diaria de pan vendido ≤ 2 piezas/día y, si la recepción es una predicción del modelo y no una entrada impuesta, igual tolerancia para pan recibido; si se suministra como dato, comprobar su reconciliación contable sin considerarla prueba predictiva; error absoluto de la proporción de días sin sobrante ≤ 10 puntos porcentuales cuando sea observable; error absoluto de la proporción global de grupos sin pago observado ≤ 5 puntos porcentuales y ≤ 10 puntos porcentuales en el tramo de 16+ personas/30 min, con denominadores y cobertura reportados. Estas tolerancias son criterios de ingeniería provisionales, no intervalos estadísticos ni umbrales empíricos demostrados; verificar que sean medibles y materialmente adecuados antes de calibrar, documentar cualquier ajuste previo a la corrida. Reportar además residuos diarios, error por franja, tamaño de muestra e incertidumbre; no usar el cumplimiento de medias como prueba de dinámica correcta. Si el canal o denominador no existe, el criterio queda no evaluable y limita la conclusión.

Preferir ajustar con datos previos al intervalo de validación y usar una ventana de enero de 2025 para contraste bajo la política efectiva. Si muestras de enero ya fueron usadas para elegir estructura/parámetros (como ocurrió en análisis anteriores), etiquetar el resultado como contraste retrospectivo, no validación independiente; reservar datos no utilizados si existen. Si no hay evidencia independiente bajo la política vigente, declarar el límite.

Si falla una prueba física o una métrica material, no presentar las proyecciones respectivas como validadas. Una revisión focalizada de la discrepancia es admisible; si no se resuelve con datos existentes, cerrar esa parte con su límite en lugar de calibrar hasta forzar ajuste.

### Exploración y descubrimiento de escenarios (EMA / Dynamic Scenario Discovery)

1. Definir dimensiones: estructura/mecanismo, parámetros, perfiles externos y acción; las acciones no son incertidumbres. Establecer rangos documentados, relaciones admisibles y combinaciones incompatibles. Si no hay respaldo comercial, etiquetar el rango como exploratorio y no como respuesta estimada.
2. Empezar con malla pequeña reproducible: respuesta nula y niveles exploratorios de captación, composición de compra y ajustes de pan_factor. Calcular umbrales de afluencia incremental por condición, contrastar contra la referencia lineal y expandir únicamente ante dinámicas materiales. No asignar distribuciones a partir de mínimos/máximos; un diseño uniforme para explorar no equivale a prior uniforme. Incluir casos de respuesta nula, fuerte sustitución y límites de capacidad plausibles. Evitar multiplicar ejecuciones sin beneficio informativo. Guardar estado, versión y configuración por realización.
3. Ejecutar A0/A1/A1+pan emparejados por cada realización y conservar series temporales. Representar tanto trayectorias de flujo/nivel como resultados de interés (Δentradas, contribución, disponibilidad, grupos sin pago observado, espera). Identificar familias de comportamiento usando comparación directa en una grilla pequeña o clustering temporal si es necesario. Fijar criterios de similitud, escala y horizonte; verificar sensibilidad a sampling y métricas. No agrupar solo por valor final cuando las trayectorias difieran materialmente.
4. Aplicar Scenario Discovery para explicar las condiciones de cada familia (reglas transparentes o PRIM/CART si el tamaño y las preguntas lo justifican). Evaluar cobertura, densidad y simplicidad cuando se use clasificación de regiones; revisar casos frontera y estabilidad con realizaciones adicionales acotadas. Las proporciones del ensemble son descriptivas del diseño, no probabilidades del negocio. No forzar tres clases ni excluir resultados inconvenientes; si no hay familias separables, presentar el espacio de resultados y sus límites.
5. Narrar los escenarios después de la exploración: condiciones, dinámica, consecuencias bajo las tres acciones, rangos, señales y límites. Mantener trazabilidad de familia → realizaciones → mecanismos, parámetros y evidencia. No exigir implementar una librería general, ni técnicas complejas cuando la interpretación directa sea suficiente. La pregunta original y las diferencias encontradas gobiernan el alcance.

## 3. Interfaz entre OpenModelica y el contrato

El mínimo acordable para P0 es escenarios.csv, trayectorias.csv y economia.json. Los demás artefactos pueden anexarse o referenciarse si la continuidad y/o P1 los necesita. Nombres y esquema propuestos, no interfaces implementadas. No crear un orquestador.

| Artefacto | Contenido mínimo |
|---|---|
| escenarios.csv (manifest.json opcional) | realization_id, action_id (A0/A1/A1+pan), model_id/version, state0_id, external_profile_id, horizonte y calendario, parámetros/estructura y su procedencia, flag de admisibilidad, diseño de muestreo; scenario_id opcional, asignado después del descubrimiento. Una clave única (realization_id, action_id) por ejecución; no contar dos veces parametrizaciones idénticas. |
| estado_inicial.json / estado_final.json | tiempo y estado completo necesario para continuidad (stocks, atributos de edad/lotes, pedidos en tránsito y otras memorias/eventos), unidades y referencia al modelo |
| trayectorias.csv | realization_id, action_id, t (unidad y zona horaria), franja y duración intervalo, variable_id, value, unit, tipo de dato (stock, flujo/tasa, cantidad integrada, evento), disponibilidad y restricciones. Cubrir entradas, grupos sin pago observado, espera, ventas por SKU/paquete, compras/uso/merma y stocks útiles de pan/café/leche, y saturación; marcar una variable como no disponible en vez de inventarla. Clave (realization_id, action_id, t, variable_id) o agregar identificador de evento cuando corresponda. |
| observaciones.csv / observacion.json | fuente, periodo y agregación idénticos a predicción, medición, calidad, error caracterizado, dependencia y transformación, canales disponibles y costo |
| economia.json | moneda MXN, convención fiscal/ingreso, precios cobrados por producto/paquete y base de descuento, costo unitario por insumo y unidad, regla de valoración útil de inventario, costos variables no incluidos en compras, B por acción, implementación/reversión según convención v1.2, objetivo, L_max, epsilon, fuente de cada dato y estatus faltante/hipotético/observado. No usar costo_turno ni omitir costos críticos mediante valores cero implícitos. |
| resultado_escenarios.md | resultados por acción y escenario, diferencias frente a A0, incertidumbre, señales, condiciones de viabilidad y evidencia pendiente |

Para inferencia y VOI se requieren predicciones condicionales o muestras emparejadas de resultados y observaciones (mismo mundo/realización, no una lista de mínimos y máximos independientes). Identificar la diferencia entre escenarios estructurales y parametrizaciones de una estructura. Usar números aleatorios comunes (CRN) cuando el diseño y el simulador los admitan, sin exponer semillas privadas de SDSC. Si falta información, conservar el resultado como análisis determinista por rangos.

## 4. Contrato v1.2: estado auditado de partida

Fuente primaria: [POC Transferencia Contrato Abasto](https://github.com/yudocyudoc/buffalo-lab/blob/poc/transferencia-contrato-abasto/docs/POC_TRANSFERENCIA_CONTRATO_ABASTO.md), rama poc/transferencia-contrato-abasto. El informe documenta reutilización directa de ocho primitivas, 101 pruebas previas preservadas y 14 pruebas de transferencia tras auditoría. Se consultó el informe en GitHub, no se reprodujeron las corridas en este borrador.

| Función | Uso en campaña | Estado |
|---|---|---|
| evalua_terminal, delta, _delta_batch | Consecuencias económicas y riesgo D; restricción permitidas; comparación con acción actual | Reutilización matemática demostrada en PoC; requiere matriz de utilidad y pesos válidos |
| log_verosimilitud_t, _log_t_batch | Compatibilidad de predicción y observación | Reutilizable formalmente; modelo de ruido y dependencia pendientes |
| _normaliza_batch | Actualizar pesos sobre estados con evidencia | Reutilización demostrada; pesos condicionados al conjunto y los supuestos |
| _sortea_estados_crn | Muestreo estratificado y evaluación de VOI | Reutilizable; falta conjunto acoplado de escenarios de campaña |
| umbral_sin_modelo | Señal de posible incompatibilidad del conjunto de modelos | Fórmula reutilizada; umbral no calibrado para este dominio |

Neon confirma en su revisión de decidir.py que las siete funciones de evaluación, verosimilitud, normalización y CRN listadas arriba pueden importarse sin cambios. La octava (umbral_sin_modelo) existe pero debe quedar deshabilitada para la campaña hasta disponer de residuos caracterizados y un criterio de validación específico. La reutilización matemática no significa que ya exista el adaptador de campaña ni que el modelo estadístico heredado sea válido. No se reprodujeron pruebas ni se auditó el código de nuevo en esta revisión.

El informe identifica acoplamiento a contratación en limite_perdida, epsilon_cierre, deshacer, evaluar_canal, vale, valor_de_investigar y su orquestador. No son un núcleo general listo para la campaña. El cálculo epistémico EIG se ensayó aparte con primitivas de verosimilitud, muestreo, normalización y entropía; no está integrado a v1.2 como función operativa demostrada. El ejercicio retrospectivo de Neon usó demanda de enero de 2025 en predicciones de contraste y escalas de ruido supuestas; no fue una prueba prospectiva ciega. La auditoría de canales mostró que la redundancia inflaba posteriors, y que la preferencia por un punto exacto de pedido era sensible a priors y escalas.

## 5. Funciones matemáticas necesarias en este ejercicio

### 5.1 Consecuencias y restricciones

**Identidad contable que debe satisfacer P0.** OpenModelica integra los flujos monetarios cuando haya datos económicos suficientes (ingresos y compras/costos acumulados en MXN y ajuste de inventario útil); el adaptador Python verifica independientemente J a partir de exportaciones. No aplicar un margen porcentual fijo al ingreso descontado ni ocultar costos faltantes con ceros. Para realización s y acción a, en MXN y con igual horizonte:

```text
J(s,a) = Σ_i p_i,a · q_i(s,a)
         − Σ_k c_k · C_k(s,a)
         + V_rem(I_T(s,a)) − V_rem(I_0(s,a))
         − B_a − C_impl(a) − C_var_otros(s,a)
ΔJ(s,a) = J(s,a) − J(s,A0)
```

p_i,a es precio realmente cobrado, incluyendo descuento cuando corresponde; q_i es volumen vendido de SKU normal o paquete (el paquete se cuenta una sola vez como ingreso); C_k son compras físicas recibidas en la convención de devengo elegida, a costos c_k o costos por lote si varían; V_rem valora solo inventario útil, con regla coherente al inicio y fin; B_a es pauta; C_impl y C_var_otros son costos incrementales de ejecución y otros variables que no estén ya en compras. Si los pedidos en tránsito generan un compromiso económico, acordar su devengo/valoración sin duplicarlo. Usar cantidades agregadas o integrar tasas en sus unidades correctas. Bajo precios/costos homogéneos y balance físico, compras menos incremento del stock útil representa consumo y merma; no restar merma nuevamente. Costos de reversión se tratan una vez según la convención de v1.2, no a la vez en J y en la función terminal. Si falta dato económico indispensable, bloquear J definitivo y permitir únicamente fórmulas, sensibilidad hipotética explícita y resultados operativos.

Ejemplo verificable a mano (hipotético, no costo real): precio normal 80, costo físico 32, descuento 30 % → precio 56, contribución 24 en vez de 48; multiplicar 56 por margen histórico de 60 % da 33.6 y es erróneo aquí. Una compra habitual desplazada al paquete pierde 24 de contribución si mantiene el mismo costo. Si quien ya compraba americano a 50 pasa al paquete a 56, el ingreso incremental es 6 MXN y la contribución incremental es 6 menos el costo marginal del pan y cualquier otro costo incremental, considerando inventario/merma y costo de oportunidad si el pan desplaza otra venta. No asumir que todos los paquetes son ventas nuevas. Cada venta incremental puede tener otra composición, costo y restricciones. Contrastar frontera de equilibrio dinámica con la fórmula lineal previa de CAMPANA.md; puede haber ninguna, varias o una frontera condicionada a parámetros (no asumir monotonía).

**Modo inicial sin W defendible:** tabla por realización/escenario con diferencias de A1 y A1+pan frente a A0 y entre sí, rangos, dominancia, umbrales y condiciones de viabilidad. No convertir frecuencias del diseño en probabilidades ni construir mapas de pesos en P0. Si emerge una pregunta material que requiere una evaluación ponderada y existe W defendible o un interés explícito en sensibilidad a creencias, considerar el uso de evalua_terminal/delta y el simplex como extensión, conservando exactamente las definiciones de D, L_max, epsilon y permitidas de v1.2. No asignar priors arbitrarios. El decisor humano conserva la decisión.

### 5.2 Evidencia, señal y revisión de hipótesis (capacidad disponible; EIG diferido)

Dada una observación y, mecanismo M, diseño d y parámetros θ, contrastar con predicciones p(y|M,θ,d) si hay modelo de observación defendible. Analizar previamente solapamiento de envolventes; las observaciones con igual huella predictiva no distinguen rivales por más precisión que se reclame. Los canales correlacionados deben modelarse conjuntamente o seleccionarse de forma prudente, sin sumar evidencia redundante.

La ganancia esperada de información sobre mecanismos puede calcularse mediante diseño óptimo bayesiano de experimentos:

EIG(d) = H(M) - E_y[H(M|y,d)].

Para cada cálculo, declarar una partición discreta explícita sobre configuraciones rivales de interés (o proposición binaria) y el universo de modelos considerado, sin afirmar que sea exhaustivo de la realidad. No usar los escenarios narrativos solapados como categorías mutuamente excluyentes. Comprobar envolventes antes de calcular (referencia SPEC-006-discriminabilidad del repo Buffalo-Lab), y evaluar variables/canales individualmente antes de combinar observaciones dependientes. Si la política y el estado hacen que predicciones de eventos coincidan, observar eventos tampoco permitirá separarlas. EIG requiere pesos/distribuciones de parámetros, ruido y predictivas justificadas; la sensibilidad a priors no crea evidencia. Sin esos insumos, utilizar separabilidad y análisis condicional, no fabricar bits. La estimación es aplicable a diseños prospectivos solo si las predicciones y escalas se fijaron sin información futura.

Ejemplos de señales a evaluar, no señales ya validadas:

- Entradas por franja + peatones: diferencia captación de cambios de tránsito, con límites de atribución causal.
- Entradas + composición de folios: discrimina captación frente a migración de compradores al paquete si existe comparador.
- Disponibilidad de ambos productos + pedido + desenlace del grupo: distingue falta de demanda de venta frustrada; requiere datos relacionales.
- Espera/grupos sin pago + entradas: distingue incremento comercial de saturación operativa, sin confundir correlación con mecanismo.

Clasificar resultados como compatibles, contradictorios en las condiciones evaluadas, no discriminantes o no evaluables. No usar un posterior alto para afirmar causalidad ni descartar conjuntos enteros por umbral heredado.

### 5.3 Valor económico de información y continuidad (VOI diferido)

VOI económico mide cuánto mejora una elección esperada tras observar respecto a decidir con la información actual, teniendo en cuenta costo de adquirirla y restricciones consistentes; EIG mide reducción de incertidumbre sobre hipótesis y no es equivalente. Una observación puede distinguir dos estructuras y no cambiar la decisión. Si hay funciones de utilidad, pesos y predictivas conjuntas válidas, costos de adquirir información y acción/observación ejecutable, reutilizar primitivas de decisión/CRN para evaluar VOI antes de gastar. Si SDSC bloquea la campaña o no existe observación que pueda modificar una elección ejecutable en este experimento, mantener VOI económico real inactivo; únicamente análisis condicional debidamente etiquetado. Si faltan, declarar qué conclusiones son sensibles y qué medición podría cambiar materialmente el dossier, sin inventar VOI.

Regla funcional de cierre: no seguir investigando si los escenarios respaldan conclusiones suficientemente útiles para la pregunta, si la incertidumbre restante no cambia consecuencias relevantes o si la siguiente observación está fuera de presupuesto/no discrimina. El EIG no tiene que ser cero. Si hay riesgo material no evaluable, presentar escenarios condicionales y abstención de recomendación. No imponer una parada estadística universal.

## 6. Adaptador específico de campaña: alcance y comprobaciones

P0 = indispensable para correr la fase simulada (puede reportar bloqueo económico). P1 = fuera de la implementación inicial; reconsiderar únicamente ante una pregunta material de contraste/medición evaluable con autorización. P2 = fuera del piloto. Partir de imports directos de decidir.py; no extraer un nuevo núcleo, modificar contratación ni introducir v1.3. El adaptador no sustituye pruebas físicas de OpenModelica; las valida contra los datos exportados y rechaza incompatibilidades.

| Prioridad | Componente | Implementación mínima | Criterio de aceptación |
|---|---|---|---|
| P0 | Lector/validador | Cargar escenarios.csv, trayectorias.csv, economia.json; validar esquemas, unidades, claves y tripletas, estado/exógenas/horizonte idénticos, series completas y campaña nula y pan_factor base = referencia (desactivar tanto pauta como descuento y cualquier efecto comercial residual, y revertir el ajuste de pan, bajo el mismo estado). Contrastar balance y no negatividad de stocks dentro de tolerancias del integrador | Rechaza alternativa faltante, unidades incompatibles, stock negativo significativo, balance imposible y no identidad del caso nulo; no oculta faltantes |
| P0 | J de campaña en flujos físicos | Verificar independientemente en Python la identidad de §5.1 y los acumulados de OpenModelica, regla de valoración y costos específicos; adaptar bloqueo económico del PoC de abasto sin usar costo_turno; respetar admisibilidad y convención de reversión | Casos a mano: 80→56 con costo 32; paquete contado una vez, desplazamiento de venta, compra/merma/stock, pauta, costos faltantes. No reportar beneficio definitivo si faltan datos |
| P0 | Evaluador de incertidumbre profunda y salida de escenarios | Tabla ΔJ/Δentradas/faltantes/grupos sin pago/saturación; fronteras de equilibrio comparadas con la referencia lineal, dominancia; escenarios narrados a partir de familias | Umbrales verificables, regiones sin alternativa admisible, comparación entre tres alternativas; ninguna frecuencia de simulaciones se convierte en probabilidad; los rangos y dependencias son explícitos |
| P0 | Interfaz de experimentación exploratoria | Exportación emparejada OpenModelica, resumen EMA y familias; usar scripts existentes, no crear una plataforma de Scenario Discovery | Nulo recupera referencia; familias rastreables, cobertura de diseño explícita, caso frontera visible; comparación con análisis sencillo |
| P1 | Envolventes y EIG por canal | Aplicar discriminación de modelos con primitivas _sortea_estados_crn, _log_t_batch, _normaliza_batch; entropía y agregación definidas explícitamente. Neon estima unas 40 líneas para el cálculo básico, no para calibrar ruido o validar la aplicación | Señal idéntica → EIG ≈ 0, separable bajo ruido defendible → EIG positivo; partición explícita, sensibilidad y ausencia de doble conteo. No usar observaciones futuras para elegir diseño |
| P1 | VOI económico real | Solo bajo costos, predictivas conjuntas, W defendible y acción/observación factible. Reutilizar CRN/decisión, no el orquestador de contratación | Información no discriminante o que no altera decisión tiene valor bruto nulo dentro de error de estimación; costos y riesgo explícitos; bloqueo si falta capacidad real |
| P1 (condicional, no activar ahora) | Dependencia y ruido temporal; sin_modelo | Mapear canales, caracterizar residuos empíricos en dominio relevante, calibrar si realmente se requiere el umbral, no heredar arbitrariamente el de contratación | Duplicar un indicador no aporta información; falsos rechazos evaluados en pruebas controladas. Mantener sin_modelo deshabilitado mientras no se justifique |
| P2 | Generalizar decisor, integrar servicios, orquestar, optimización multiobjetivo, DAPP | No implementar en esta prueba | Solo reconsiderar con evidencia de necesidad en ejercicios posteriores |

**Secuencia de implementación y entrega:** ChatGPT define el formato mínimo de exportación y dirige el modelado y la implementación P0 aislada; entrega tripletas A0/A1/A1+pan y casos nulos/controles con capacidad e insumos relevantes y prueba casos sintéticos calculables a mano antes de evaluar resultados exportados. Claudio revisa independientemente el modelo SD; Neon revisa el contrato y adaptador. Mantener regresiones previas sin cambios. Registrar diferencias de versión y pruebas nuevas; no ejecutar campañas en SDSC sin verificación y autorización. La prueba básica puede cerrarse aunque P1 resulte bloqueado. La estimación del tamaño del adaptador es de Neon y no es un compromiso de líneas ni una prueba de que las dependencias estén resueltas.

No tocar el contrato v1.2 para acomodar esta campaña. La barrera principal no es inventar matemática nueva, sino disponer de trayectorias acopladas y datos económicos, evidencia comercial limitada y verificar si la fachada permite campaña/comparador. Si una restricción operativa no se puede modelar con evidencia, declarar el límite (no certificar saturación mediante un ajuste arbitrario).

## 7. Criterios técnicos de cierre

Entregar archivos del modelo y comandos reproducibles, reporte de calibración/contraste histórico operativo, conjunto EMA y familias con trazabilidad, adaptador P0 y sus pruebas, brechas verificadas y no verificadas, dossier de consecuencias y observables con condiciones. Si SDSC no admite campaña/comparador, cerrar la fase simulada y documentar que el efecto comercial no se validó prospectivamente. No implementar P1 para cerrar esta fase. Registrar si una señal material justifica reconsiderarlo. Al finalizar, identificar errores, predicciones fallidas y resultados no identificables; no ocultarlos mediante ajustes retrospectivos.

Comparar utilidad del enfoque con una referencia sencilla (cálculo de punto de equilibrio/sensibilidad a visitas adicionales sin dinámica). Si la simulación y el contrato no aportan una distinción o consecuencia material adicional, informarlo; no agregar complejidad para justificar su uso.

### Referencias de trabajo

- [Cafeteria/package.mo y scripts](https://github.com/yudocyudoc/buffalo-modelico/tree/custodio-01-sin-leche/casos/custodio-01/Cafeteria)
- [CAMPANA.md](https://github.com/yudocyudoc/buffalo-modelico/blob/custodio-01-sin-leche/casos/custodio-01/Cafeteria/CAMPANA.md)
- [POC transferencia contrato abasto](https://github.com/yudocyudoc/buffalo-lab/blob/poc/transferencia-contrato-abasto/docs/POC_TRANSFERENCIA_CONTRATO_ABASTO.md)
- [decidir.py, v1.2 en rama de transferencia](https://github.com/yudocyudoc/buffalo-lab/blob/poc/transferencia-contrato-abasto/prototipos/contratacion/decidir.py)
- Informes de Neon sobre auditoría de dependencia/sensibilidad y diseño experimental epistémico compartidos en la conversación; antecedentes a verificar en cualquier implementación.

- [Investigación: Dinámica de sistemas como núcleo científico y Scenario Planning como capa de salida para Buffalo](deep-research-report_sd_shell.md), fuente de la integración EMA/SD/Scenario Discovery. Su aplicación al ejercicio no está implementada.
- Revisión de Neon de v0.1 y especificación posterior del adaptador delgado (conversación, 2 de enero de 2027).

**Estado:** especificación revisada v0.3. Las interfaces son propuestas; no hay modificación del contrato, simulación nueva ni ejecución SDSC autorizada por este documento.
