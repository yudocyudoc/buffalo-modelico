# Dinámica de sistemas como núcleo científico y *Scenario Planning* como capa de salida para Buffalo

> Versión portable del informe de investigación del 2 de enero de 2027. Se conserva el contenido original; las referencias internas se sustituyen por enlaces públicos recuperados de sus metadatos. No constituye una nueva verificación de fuentes.

## Conclusión central

La integración que mejor encaja con Buffalo **no consiste en modificar la dinámica de sistemas ni en convertirla en una variante del método Shell**. La literatura ofrece una arquitectura bastante más clara: mantener el modelo de dinámica de sistemas como representación causal y dinámica del problema; usar **Exploratory Modeling and Analysis (EMA)** para explorar sistemáticamente incertidumbre paramétrica, estructural y de condiciones externas; aplicar **Scenario Discovery**, y en particular su variante dinámica, para comprimir cientos o miles de simulaciones en unas pocas clases de futuros relevantes; y sólo después convertir esas clases cuantitativas en escenarios comprensibles mediante una capa narrativa del tipo usado en *scenario planning*.  ([1][fuente-1], [2][fuente-2], [3][fuente-3])

Esta conclusión es importante porque resuelve la tensión original entre “investigación científica” y “escenarios”. En RDM y en la literatura de decisión bajo incertidumbre profunda, el modelo no se utiliza primordialmente para producir una predicción puntual sino para someter hipótesis y decisiones a muchos futuros plausibles, buscando regularidades, vulnerabilidades y condiciones bajo las que cambian los resultados.  ([4][fuente-4], [5][fuente-5]) Shell, por su parte, aporta sobre todo una tradición útil para la **interpretación y comunicación** de futuros: sus escenarios no se presentan como pronósticos ni como probabilidades, sino como futuros posibles derivados de distintos conjuntos de supuestos; hoy Shell declara además que sus historias se contrastan y cuantifican mediante modelos energéticos.  ([6][fuente-6], [7][fuente-7], [8][fuente-8])

Para Buffalo, por tanto, la arquitectura recomendable es:

\[
\text{evidencia}
\rightarrow
\text{hipótesis y mecanismos rivales}
\rightarrow
\text{modelo(s) SD}
\rightarrow
\text{ensemble de simulaciones}
\rightarrow
\text{descubrimiento de dinámicas}
\rightarrow
\text{escenarios interpretables}
\rightarrow
\text{intervenciones y aprendizaje}
\]

El punto clave es que **los escenarios se descubren a partir del espacio de comportamiento del modelo**, en vez de inventarse primero y obligar luego al modelo a reproducirlos. Dynamic Scenario Discovery fue diseñado precisamente para identificar tipos de comportamiento temporal dentro de grandes conjuntos de simulaciones, y además ha sido demostrado con modelos de dinámica de sistemas estructuralmente distintos.  ([2][fuente-2])

La investigación tampoco encontró evidencia que justifique convertir la cuestión “¿Shell usó formalmente dinámica de sistemas?” en el eje de Buffalo. Las fuentes actuales de Shell describen el World Energy Model y el Global Supply Model como modelos cuantitativos usados para contrastar, cuantificar y mantener coherentes las historias de escenarios, pero no los presentan como modelos Forrester de stocks, flujos y bucles de retroalimentación.  ([8][fuente-8], [9][fuente-9], [10][fuente-10]) Esa conexión histórica puede ser interesante, pero metodológicamente es secundaria para el problema que Buffalo intenta resolver.

## Genealogía metodológica y función de cada tradición

La tradición de *scenario planning* y la tradición de modelización exploratoria llegaron al mismo problema desde direcciones distintas. La primera buscó evitar la falsa seguridad de una única previsión; la segunda buscó utilizar modelos computacionales aun cuando no existe una representación única y validable del sistema. Shell lleva construyendo escenarios desde comienzos de los años setenta y los define actualmente como exploraciones de cómo podría evolucionar el mundo bajo distintos supuestos, no como predicciones.  ([6][fuente-6], [7][fuente-7]) RDM formalizó posteriormente una idea compatible: en incertidumbre profunda, los modelos sirven mejor para explorar las consecuencias de muchos supuestos que para producir una única previsión y después optimizar contra ella.  ([5][fuente-5])

EMA aporta la pieza que Buffalo necesita entre SD y los escenarios. Kwakkel y Pruyt describen EMA como experimentación computacional sobre sistemas complejos e inciertos y muestran explícitamente una combinación EMA–System Dynamics para estudiar escasez de minerales y metales. Además, EMA no limita la incertidumbre a parámetros: puede explorar estructuras alternativas, formulaciones diferentes e incluso métodos distintos.  ([3][fuente-3]) La consecuencia es que Buffalo no tiene que “meter toda la incertidumbre dentro de parámetros”; puede conservar varios mecanismos causales rivales como modelos alternativos y explorarlos como parte del ensemble.

**Scenario Discovery** ocupa el siguiente nivel. Bryant y Lempert lo formularon como una técnica que parte de una base de resultados de simulación y busca combinaciones fáciles de interpretar de variables inciertas que distinguen futuros relevantes para una decisión.  ([1][fuente-1]) En su forma clásica, los escenarios son regiones del espacio de incertidumbre asociadas, por ejemplo, a fallos de una estrategia. En la extensión dinámica de Kwakkel, Auping y Pruyt, las series temporales se agrupan primero por sus patrones de comportamiento y después se buscan las condiciones que generan cada patrón; el caso publicado utiliza un ensemble de modelos SD sobre el mercado del cobre.  ([2][fuente-2]) Para Buffalo ésta es probablemente la pieza metodológica más directamente reutilizable.

RDM debe entenderse como un marco más amplio, no como el algoritmo que “genera los escenarios”. Su secuencia característica consiste en formular incertidumbres, decisiones, relaciones/modelos y métricas; generar muchos futuros mediante modelización exploratoria; descubrir vulnerabilidades; y comparar estrategias por robustez.  ([5][fuente-5], [11][fuente-11]) El esquema XLRM utilizado en aplicaciones de RAND distingue precisamente incertidumbres externas \(X\), palancas de decisión \(L\), relaciones/modelo \(R\) y métricas \(M\), una separación particularmente útil para que Buffalo no mezcle “qué podría pasar” con “qué decidimos hacer”.  ([11][fuente-11])

DAPP pertenece a otra etapa del proceso. Está orientado a secuencias adaptativas de acciones: acciones iniciales, futuros puntos de decisión, señales que monitorizar y umbrales que disparan una modificación del plan.  ([12][fuente-12], [13][fuente-13]) Por tanto, DAPP no debería sustituir el generador de escenarios de Buffalo. Es apropiado **después** de que los escenarios y vulnerabilidades estén entendidos, cuando la pregunta sea cómo cambiar de intervención a medida que llega nueva información.

La comparación práctica puede resumirse así:

| Método | Función natural en Buffalo | Trabaja bien con SD | Necesita probabilidades | Producto principal | Madurez para Buffalo |
|---|---|---:|---:|---|---|
| System Dynamics | Explicar mecanismos, acumulaciones, feedback, retrasos y no linealidades | Núcleo | No | Trayectorias causales | **Directa / madura**  ([14][fuente-14], [15][fuente-15]) |
| EMA | Explorar muchas realizaciones de incertidumbre y estructuras rivales | Sí; existe evidencia explícita | No necesariamente | Ensemble de simulaciones | **Directa / madura**  ([3][fuente-3]) |
| Dynamic Scenario Discovery | Reducir el ensemble a tipos de dinámica y explicar sus condiciones | Sí; demostrado con SD | No | Escenarios dinámicos/model-based | **Directa / especialmente adecuada**  ([2][fuente-2]) |
| Scenario Discovery / PRIM | Encontrar regiones de incertidumbre asociadas a resultados relevantes | Sí | No | Reglas interpretables | **Directa / madura**  ([16][fuente-16], [1][fuente-1]) |
| RDM | Stress-test y comparar intervenciones por robustez | Sí | No necesariamente | Vulnerabilidades y estrategias robustas | **Directa, pero posterior a la generación**  ([5][fuente-5]) |
| DAPP | Diseñar secuencias adaptativas y triggers | Sí | No necesariamente | Pathways de decisión | **Adaptación posterior**  ([12][fuente-12], [13][fuente-13]) |
| Shell-style scenarios | Convertir resultados en historias comprensibles, contrastantes y memorables | Compatible | No | Narrativas de futuros posibles | **Capa de comunicación**  ([17][fuente-17], [7][fuente-7]) |
| OED / EIG | Elegir observaciones o experimentos que discriminen modelos/parámetros | Sí | Normalmente sí, si es bayesiano | Experimento informativo | **Útil condicionalmente**  ([18][fuente-18], [19][fuente-19], [20][fuente-20]) |
| VOI | Decidir si investigar más tiene valor económico | Sí | Habitualmente sí | Valor esperado de nueva evidencia | **Útil sólo con probabilidades/utilidades defendibles**  ([21][fuente-21]) |

## Del ensemble de OpenModelica a escenarios dinámicos trazables

La transformación crucial para Buffalo puede formalizarse. Cada ejecución \(i\) puede representarse como

\[
r_i =
\{m_i,\theta_i,x_i,u_i,y_i(t)\},
\]

donde \(m_i\) identifica la estructura o mecanismo causal asumido, \(\theta_i\) los parámetros inciertos, \(x_i\) las condiciones externas, \(u_i\) la intervención y \(y_i(t)\) las trayectorias generadas por el modelo. Esta representación permite mantener separadas incertidumbre estructural, paramétrica y exógena. EMA admite explícitamente los tres tipos, y Dynamic Scenario Discovery incluso ha utilizado modelos estructuralmente distintos en un mismo ejercicio.  ([2][fuente-2], [3][fuente-3])

OpenModelica ya ofrece la infraestructura básica para producir este ensemble. OMPython puede cargar, construir y simular modelos, cambiar parámetros e inputs y ejecutar diseños de experimentos; la documentación actual también distingue parámetros estructurales —que requieren recompilación— de parámetros no estructurales que pueden variar sobre un ejecutable ya compilado.  ([22][fuente-22], [23][fuente-23]) OpenModelica también soporta *parameter sweeps* desde su API de scripting.  ([24][fuente-24]) Por tanto, Buffalo no necesita reemplazar OpenModelica para realizar EMA; necesita una capa experimental alrededor de él.

La secuencia técnicamente más sólida sería generar primero un **ensemble suficientemente amplio**, no escenarios finales. Para parámetros continuos puede usarse un diseño de experimentos o muestreo estratificado; para incertidumbre estructural deben ejecutarse varios modelos o variantes de estructura; y para variables externas pueden incorporarse trayectorias o shocks definidos como rangos plausibles. Este enfoque es coherente con EMA, donde un modelo individual se interpreta como un experimento *what-if*, y el conocimiento emerge de regularidades observadas en el conjunto.  ([4][fuente-4])

El segundo paso es convertir cada serie temporal en una representación comparable. Dynamic Scenario Discovery utiliza *time-series clustering* para detectar tipos de comportamiento antes de explicar qué condiciones los originan.  ([2][fuente-2]) Buffalo puede conservar tanto la serie original como rasgos derivados: crecimiento acumulado, beneficio total, pico, tiempo hasta saturación, oscilación, overshoot, colapso, volatilidad, restricción de capacidad, pérdida máxima o cualquier resultado que se derive de la pregunta científica. La clasificación no debería depender únicamente del valor final, porque dos mecanismos que terminan en un mismo nivel pueden haber atravesado trayectorias de riesgo muy distintas; precisamente por eso la extensión “dynamic” de Scenario Discovery es superior al enfoque basado sólo en estados finales para muchos problemas SD.  ([2][fuente-2])

El tercer paso es explicar cada clase de comportamiento mediante las incertidumbres que la producen. PRIM y CART son algoritmos utilizados para ello. En Scenario Discovery se evalúa una región por tres propiedades: **coverage**, la proporción de casos relevantes capturados; **density**, la proporción de casos dentro de la región que realmente son relevantes; e **interpretability**, normalmente aproximada por el número de dimensiones necesarias para describirla.  ([16][fuente-16]) Esto da a Buffalo una defensa científica frente a la selección arbitraria de “tres historias bonitas”: puede documentar por qué un escenario representa una parte significativa del ensemble, qué condiciones lo hacen distintivo y cuánto ruido incluye.

Una posible definición matemática de escenario sería

\[
S_k =
\left\{
r_i:
m_i\in M_k,\;
\theta_i\in\Theta_k,\;
x_i\in X_k,\;
y_i(t)\in C_k
\right\},
\]

donde \(C_k\) es un patrón dinámico identificado empíricamente. El escenario deja así de ser una trayectoria individual y pasa a ser **una familia de futuros con una lógica causal y dinámica común**. Eso concuerda mejor con Scenario Discovery, que define escenarios como conjuntos o regiones de estados futuros, que con la práctica de presentar una sola ejecución como si representara “el escenario”.  ([16][fuente-16], [1][fuente-1])

El cuarto paso es convertir \(S_k\) en una historia interpretativa. Aquí sí resulta útil la tradición Shell. Shell declara que sus modelos se usan para cuantificar, contrastar y mantener consistentes las narrativas; su World Energy Model combina factores como población, crecimiento, tecnología, recursos, presión ambiental y elecciones del consumidor y se utiliza para explorar futuros plausibles, mientras las historias comunican cómo podrían desarrollarse.  ([17][fuente-17], [10][fuente-10]) Buffalo puede invertir ligeramente esa dirección: **primero descubrir las familias de comportamiento desde las simulaciones y luego construir la narrativa alrededor de ellas**. Esta inversión conserva el valor comunicativo de Shell sin permitir que la narración determine los resultados.

Un escenario Buffalo debería, por tanto, conservar una cadena de trazabilidad como:

\[
\text{escenario}
\rightarrow
\text{cluster dinámico}
\rightarrow
\text{región PRIM/CART}
\rightarrow
\text{runs}
\rightarrow
(m,\theta,x,u)
\rightarrow
\text{evidencia e hipótesis}
\]

Si el usuario pregunta “¿por qué existe este escenario?”, Buffalo podría remontar hasta las ecuaciones, hipótesis y fuentes que producen el patrón.

## Incertidumbre, mecanismos rivales, intervención, EIG y VOI

La principal precaución metodológica es no tratar todos los tipos de incertidumbre del mismo modo. DMDU define la incertidumbre profunda como una situación en la que los participantes no conocen o no acuerdan el modelo apropiado, las distribuciones de probabilidad de los parámetros relevantes o incluso cómo valorar los resultados.  ([25][fuente-25], [4][fuente-4]) Si Buffalo asigna probabilidades numéricas a esos futuros sin una base empírica o epistemológica, reintroduce exactamente el supuesto que Scenario Discovery y RDM intentan evitar.

Por eso conviene diferenciar **plausibilidad** de **probabilidad**. Shell enfatiza que sus escenarios no son previsiones de resultados probables; RDM y DMDU permiten analizar futuros plausibles sin ordenarlos probabilísticamente.  ([5][fuente-5], [6][fuente-6]) En Buffalo, un escenario podría estar bien sustentado aunque no tenga un “30% de probabilidad”. Sus propiedades defendibles serían más bien: evidencia que soporta sus mecanismos, compatibilidad con observaciones, cobertura del ensemble, coherencia causal, robustez frente a cambios razonables y consecuencias distinguibles.

Esto es especialmente importante para mecanismos rivales. EMA permite explorar estructuras de modelo alternativas, y el estudio del cobre mostró que Dynamic Scenario Discovery puede trabajar con dos modelos estructuralmente distintos y buscar dinámicas comunes o divergentes.  ([2][fuente-2], [3][fuente-3]) Para Buffalo, no hay necesidad de resolver prematuramente, por ejemplo, si una bajada de precio dispara demanda por elasticidad, erosiona margen sin aumentar suficiente volumen, activa una guerra competitiva o genera saturación de capacidad. Cada mecanismo puede mantenerse como una hipótesis estructural rival y exponerse a evidencia y experimentos.

Aquí encaja **Optimal Experimental Design for Model Discrimination**. La literatura de OED/MD formula explícitamente el problema de escoger condiciones experimentales que hagan que modelos rivales produzcan predicciones tan diferentes como sea posible en relación con el ruido y la incertidumbre de las mediciones.  ([20][fuente-20]) En enfoques bayesianos, Expected Information Gain puede seleccionar el experimento que más reduce, en expectativa, la incertidumbre sobre parámetros o sobre la identidad del modelo.  ([18][fuente-18], [19][fuente-19])

Pero hay una limitación decisiva: el EIG bayesiano presupone distribuciones probabilísticas sobre parámetros, observaciones y, en discriminación de modelos, normalmente sobre la identidad de los modelos.  ([18][fuente-18]) Por tanto, Buffalo **no debería usar EIG como artificio para crear probabilidades donde no existen**. Es apropiado cuando una parte de la incertidumbre sí es estadísticamente identificable y existen priors defendibles; cuando el desacuerdo es verdaderamente profundo, Buffalo puede mostrar el experimento que maximiza divergencia entre mecanismos sin convertir esa divergencia en una probabilidad de que cada mecanismo sea verdadero. Esta última recomendación es una adaptación metodológica, no una propiedad estándar de EIG.

Value of Information tiene una restricción similar. En decisión bayesiana, VOI separa dos cuestiones: cuál alternativa tiene mayor utilidad esperada y cuánto valdría adquirir información adicional antes de decidir; el valor esperado de información perfecta proporciona además un límite superior al valor de seguir investigando.  ([21][fuente-21]) Esto ofrece a Buffalo un criterio elegante de parada **cuando existen utilidades económicas y probabilidades defendibles**. Si no existen, la versión más prudente es tratar VOI como análisis condicional: “bajo estas creencias probabilísticas, esta investigación valdría hasta X”, en lugar de afirmar que X es un valor objetivo.

De ello surge una distinción fundamental:

\[
\text{generación de escenarios}
\neq
\text{selección de escenarios}
\neq
\text{optimización de intervenciones}.
\]

La **generación** produce el ensemble mediante SD+EMA. La **selección/resumen** usa clustering y Scenario Discovery para obtener un conjunto manejable y representativo. La **evaluación de intervenciones** pregunta cómo se comporta cada acción a lo largo de esos futuros. Y sólo si el problema realmente lo exige aparece una cuarta tarea: **optimización**, que busca la mejor intervención según una función objetivo. RDM enfatiza robustez más que optimalidad bajo un único futuro, mientras MORDM añade explícitamente una fase de optimización multiobjetivo antes del stress-testing y el descubrimiento de escenarios.  ([26][fuente-26], [27][fuente-27]) Buffalo no debería introducir esa cuarta fase por defecto.

La idea de suficiencia de evidencia puede combinar model testing, estabilidad de escenarios y valor de nueva información. En SD, la credibilidad del modelo se construye mediante pruebas estructurales, consistencia dimensional, condiciones extremas, comportamiento y otros tests; no existe una validación absoluta que convierta el modelo en una copia de la realidad.  ([15][fuente-15], [28][fuente-28]) A partir de esa literatura y de VOI, una regla operacional razonable para Buffalo es detener la expansión del modelo cuando añadir datos, parámetros o mecanismos ya no cambia materialmente: la clasificación de escenarios; las vulnerabilidades de las intervenciones; las conclusiones robustas; o la decisión sobre qué evidencia adicional sería más informativa. Esta regla es una síntesis propuesta para Buffalo, no un criterio universal publicado como tal.

## Evidencia empírica y qué tan madura es la integración

La integración SD–scenario planning no es sólo conceptual. El caso más cercano al objetivo de Buffalo es el trabajo de Kwakkel, Auping y Pruyt sobre el cobre: se construyó un ensemble de modelos de dinámica de sistemas, se agruparon las series temporales para encontrar diferentes dinámicas y después se identificaron las condiciones que hacían emerger las dinámicas de interés.  ([2][fuente-2]) Es una demostración directa de la secuencia “SD → muchas simulaciones → pocos escenarios dinámicos interpretables” que Buffalo busca.

El trabajo EMA–SD de Kwakkel y Pruyt sobre escasez de minerales es igualmente directo: la finalidad de combinar ambos era descubrir qué dinámicas sorprendentes podían aparecer bajo incertidumbres amplias y una comprensión incompleta del sistema, no producir una única proyección.  ([3][fuente-3]) Esta es evidencia fuerte para clasificar EMA como **metodología madura y directamente transferible**.

Existe además un estudio explícitamente titulado *Using System Dynamics to Inform Scenario Planning*, aplicado a una organización sin fines de lucro. Los autores plantean SD como mecanismo para aportar rigor al proceso de escenarios al hacer explícitos y comprobables los modelos mentales y las hipótesis dinámicas.  ([29][fuente-29]) Su valor para Buffalo es conceptual y aplicado, aunque su grado de automatización y escala computacional es inferior al de EMA/Scenario Discovery.

En estrategia empresarial, Torres, Kunc y O'Brien evaluaron un protocolo basado en SD con cinco CEOs de organizaciones pequeñas y realizaron seguimiento un año después. El estudio encontró que el valor no provenía únicamente de ejecutar escenarios: los directivos que podían generar opciones estratégicas a partir de las simulaciones estaban mejor preparados cuando condiciones similares aparecieron posteriormente.  ([30][fuente-30], [31][fuente-31]) Esto apoya una decisión de diseño importante para Buffalo: la salida no debe decir “haz X”; debe ayudar al humano a comprender qué opciones tienen sentido bajo qué dinámicas.

En movilidad, Geum, Lee y Park combinaron escenarios, *technology roadmapping* y simulación SD para evaluar tres futuros de un negocio de *car sharing*.  ([32][fuente-32], [33][fuente-33]) Es un caso empírico de integración cualitativa-cuantitativa, aunque allí los escenarios son definidos antes de la simulación; por eso es menos cercano al flujo Buffalo que Dynamic Scenario Discovery.

En cadenas de suministro existe evidencia adicional de que SD puede evaluar disrupciones y políticas bajo escenarios. El caso de una SME de moda rápida en Indonesia modeló la cadena mediante SD y utilizó escenarios simulados para estudiar estrategias operativas.  ([34][fuente-34]) Un estudio de cadena agroalimentaria utilizó un modelo SD validado mediante reproducción de comportamiento y condiciones extremas para medir robustez frente a disrupciones de demanda, oferta, transporte y operabilidad y luego volver a ejecutar el modelo con acciones protectoras.  ([35][fuente-35]) En gestión post-sísmica, otro modelo SD combinó incertidumbre de carreteras e información retardada con distintas políticas de inventario y logística.  ([36][fuente-36])

En mercados/industria de consumo, un estudio de fabricación de televisores en Egipto desarrolló un modelo SD validado con un caso real y utilizó variables de mercado, diseño, suministro y manufactura para apoyar planificación estratégica bajo cambio tecnológico e incertidumbre.  ([37][fuente-37]) Son aplicaciones útiles, pero muchas de estas investigaciones utilizan “escenario” en el sentido tradicional de unas pocas combinaciones diseñadas por el analista, no en el sentido de escenarios descubiertos estadísticamente a partir de un ensemble.

La evidencia empírica de RDM y DAPP es más desarrollada en agua, infraestructura, energía y política pública. En la cuenca del Colorado, RAND aplicó RDM para identificar condiciones de vulnerabilidad, construir carteras de acciones, probarlas contra una gran variedad de futuros simulados y estudiar trade-offs.  ([11][fuente-11]) En el Delta del Rin, DAPP ha sido usado para mostrar secuencias alternativas de medidas, *lock-ins*, dependencia de trayectoria y triggers de adaptación.  ([13][fuente-13]) En el Thames Estuary 2100 se combinaron modelos numéricos, juicio experto, escenarios narrativos, vías de adaptación y un sistema de monitorización que activa nuevos puntos de decisión.  ([38][fuente-38])

El balance de evidencia queda así:

| Aplicación | Método | Empírico | Genera escenarios desde simulaciones | Evalúa intervenciones | Relevancia Buffalo |
|---|---|---:|---:|---:|---|
| Cobre | SD + Dynamic Scenario Discovery | Sí | **Sí** | Parcial | **Muy alta**  ([2][fuente-2]) |
| Minerales/metales | SD + EMA | Sí | Ensemble, no sólo narrativas | Exploratoria | **Muy alta**  ([3][fuente-3]) |
| Organización sin fines de lucro | SD + Scenario Planning | Sí | Parcial | Sí | Alta  ([29][fuente-29]) |
| CEOs pequeñas organizaciones | SD + escenarios de simulación | Sí, seguimiento anual | No automatizado | Sí | Alta  ([31][fuente-31]) |
| Car sharing | SD + roadmapping + escenarios | Caso aplicado | No; escenarios ex ante | Sí | Media-alta  ([33][fuente-33]) |
| SME fast fashion | SD + escenarios | Sí | No | Sí | Media  ([34][fuente-34]) |
| Cuenca del Colorado | RDM | Sí, institucional | Sí, ensemble | **Sí, robustez** | Muy alta para fase de decisión  ([11][fuente-11]) |
| Delta del Rin | DAPP | Caso aplicado/ilustrativo | No es el objetivo | **Sí, adaptación** | Alta, fase posterior  ([13][fuente-13]) |
| Thames Estuary 2100 | Modelos + escenarios + pathways | Sí, proyecto real | Híbrido | Sí | Muy alta como referencia de gobernanza  ([38][fuente-38]) |

La literatura sobre evaluación de Scenario Discovery añade una señal favorable, pero no concluyente. Experimentos conductuales y entrevistas con expertos encontraron que los escenarios cuantitativos derivados de simulación tendían a aportar más información para comprender trade-offs y elegir entre alternativas, mientras que los escenarios cualitativos eran más fáciles de comprender y útiles para delimitar el problema.  ([39][fuente-39], [40][fuente-40]) Esa complementariedad es exactamente la justificación para colocar una narrativa tipo Shell **después** del análisis computacional, no en lugar de él.

## Arquitectura propuesta para Buffalo

El flujo original de Buffalo puede conservarse casi íntegramente. La principal incorporación consiste en añadir una etapa explícita de **exploración y compresión de futuros** entre la simulación SD y la presentación de resultados.

| Etapa Buffalo | Operación científica recomendada | Artefacto |
|---|---|---|
| Pregunta empresarial | Separar fenómeno, decisión y horizonte | Pregunta formal |
| Evidencia | Registrar fuentes, calidad, alcance y contradicciones | Evidence graph |
| Hipótesis | Formular mecanismos causales rivales | \(H_1,\ldots,H_n\) |
| Modelo mínimo | Stocks, flows, feedbacks, delays y ecuaciones sólo donde sean necesarios | Modelo SD |
| Contraste | Tests estructurales, dimensionales, extremos y de comportamiento | Model test report  ([15][fuente-15], [28][fuente-28]) |
| Incertidumbre | Etiquetar parámetro, estructura, observación y entorno | Uncertainty register  ([3][fuente-3]) |
| Ensemble | Ejecutar DoE en OpenModelica/OMPython sobre parámetros y variantes estructurales | Run database  ([22][fuente-22], [23][fuente-23]) |
| Dinámicas | Extraer rasgos y/o clusterizar series temporales | Dynamic classes  ([2][fuente-2]) |
| Scenario Discovery | Explicar cada clase mediante incertidumbres/mecanismos con coverage–density–interpretability | Scenario regions  ([16][fuente-16]) |
| Narrativa | Traducir cada región a una historia coherente y trazable | 3–5 escenarios |
| Intervenciones | Reejecutar cada acción sobre el ensemble o sobre regiones representativas | Robustness map  ([5][fuente-5]) |
| Aprendizaje | Buscar observaciones/experimentos que discriminen mecanismos | Research agenda  ([18][fuente-18], [20][fuente-20]) |
| Adaptación | Si es necesario, definir señales, triggers y secuencias de acciones | DAPP/pathways  ([12][fuente-12]) |

La etapa más delicada es la reducción a “3–5 escenarios”. La literatura de escenarios suele recomendar un conjunto pequeño y manejable, pero no existe un número matemáticamente universal; una revisión amplia señala que diferentes autores suelen trabajar con aproximadamente tres a seis, precisamente por el compromiso entre cobertura del espacio y comprensibilidad.  ([41][fuente-41]) Buffalo debería, por tanto, **no fijar siempre tres escenarios**. El número debería emerger de la cantidad mínima de regiones dinámicamente distintas necesarias para capturar los resultados relevantes sin destruir interpretabilidad.

Cada escenario final debería contener al menos seis componentes: una etiqueta descriptiva; el patrón dinámico dominante; los mecanismos/feedbacks responsables; las condiciones que lo hacen aparecer; las métricas económicas o de negocio resultantes; y las intervenciones cuyo desempeño cambia materialmente en ese escenario. La narrativa puede añadir actores, secuencia causal y señales observables, pero no debería introducir hechos que no estén soportados por el ensemble o por evidencia externa. Este criterio es una recomendación de diseño derivada de la combinación de Dynamic Scenario Discovery, Scenario Discovery y la práctica de cuantificación de Shell.  ([17][fuente-17], [1][fuente-1], [2][fuente-2])

Para evitar probabilidades arbitrarias, Buffalo puede presentar algo como: “Este escenario representa una región del espacio de incertidumbre caracterizada por alta elasticidad, capacidad restringida y rápida respuesta competitiva; contiene el 41% de los runs clasificados como deterioro de margen y tiene una densidad del 82%”. Esas cifras describen **el diseño experimental**, no una probabilidad real de que el futuro ocurra. Scenario Discovery usa precisamente cobertura y densidad como propiedades del conjunto de simulaciones, no como probabilidades de futuro.  ([16][fuente-16])

Tampoco conviene escoger un “escenario base” y tratar los demás como desviaciones salvo que la evidencia lo justifique. En incertidumbre profunda, DMDU aconseja explorar la multiplicidad de representaciones y futuros sin imponer de antemano una distribución única sobre ellos.  ([4][fuente-4]) Buffalo puede señalar cuáles escenarios son más compatibles con la evidencia existente, pero debería separar esa afirmación de cualquier afirmación probabilística.

En software, la integración más natural es OpenModelica + OMPython para la generación de experimentos y una capa Python para almacenamiento y análisis. OMPython ya soporta modificación de parámetros, simulación y diseños de experimentos.  ([22][fuente-22], [23][fuente-23]) EMA Workbench es una referencia útil para diseño de experimentos y Scenario Discovery, pero su documentación pública actual enumera conectores para Vensim, NetLogo, Simio, Vadere y Excel, no OpenModelica; por tanto, para Buffalo sería necesario un adaptador o usar el análisis EMA de forma desacoplada de la ejecución OpenModelica.  ([42][fuente-42], [43][fuente-43])

La recomendación final por grado de madurez es nítida. **SD + EMA + Dynamic Scenario Discovery** puede adoptarse directamente; **RDM** es adecuado para stress-testing y robustez una vez existen acciones candidatas; **DAPP** debe aparecer sólo cuando el problema incluya adaptación temporal; **OED/model discrimination** sirve para decidir qué experimento o dato distinguiría mejor mecanismos rivales; **EIG/VOI** sólo deberían activarse cuando existan priors y utilidades defendibles; y **Shell-style scenario planning** debería utilizarse como interfaz interpretativa y deliberativa de los resultados, no como generador científico primario.  ([18][fuente-18], [5][fuente-5], [12][fuente-12], [21][fuente-21], [2][fuente-2], [7][fuente-7])

## Bibliografía anotada, límites y respuesta a la cuestión Shell

| Fuente | Aporte a Buffalo |
|---|---|
| Kwakkel, J.H. & Pruyt, E. (2013), “Exploratory Modeling and Analysis, an approach for model-based foresight under deep uncertainty”, *Technological Forecasting & Social Change*, DOI 10.1016/j.techfore.2012.10.005.  ([3][fuente-3]) | Fuente fundamental para combinar EMA con SD y tratar incertidumbre paramétrica, estructural y metodológica. |
| Kwakkel, J.H., Auping, W.L. & Pruyt, E. (2013), “Dynamic scenario discovery under deep uncertainty: The future of copper”, *Technological Forecasting & Social Change*, DOI 10.1016/j.techfore.2012.09.012.  ([2][fuente-2]) | La referencia más directamente aplicable: ensemble SD → clustering temporal → escenarios dinámicos → condiciones causales. |
| Bryant, B.P. & Lempert, R.J. (2010), “Thinking inside the box: A participatory, computer-assisted approach to scenario discovery”, *Technological Forecasting & Social Change*, DOI 10.1016/j.techfore.2009.08.002.  ([1][fuente-1]) | Fundamento de Scenario Discovery y de la reducción de grandes bases de simulaciones a escenarios interpretables. |
| Kwakkel, J.H. (2019), “A generalized many-objective optimization approach for scenario discovery”, *Futures & Foresight Science*, DOI 10.1002/ffo2.8.  ([16][fuente-16]) | Formaliza coverage, density e interpretability y muestra que la selección de escenarios es un problema multiobjetivo. |
| Lempert, R.J., Popper, S.W. & Bankes, S.C. (2003), *Shaping the Next One Hundred Years*, RAND, DOI 10.7249/MR1626.  ([44][fuente-44]) | Base histórica de RDM: usar muchos futuros para descubrir estrategias robustas en vez de optimizar contra una predicción. |
| Lempert, R.J. (2019), “Robust Decision Making”, en *Decision Making under Deep Uncertainty*.  ([5][fuente-5]) | Síntesis moderna del papel de RDM, escenarios y modelización exploratoria. |
| Haasnoot, M. et al. (2013), “Dynamic adaptive policy pathways”, *Global Environmental Change*, DOI 10.1016/j.gloenvcha.2012.12.006.  ([13][fuente-13]) | Referencia para decisiones secuenciales, signposts y triggers después de que las vulnerabilidades ya han sido identificadas. |
| Kwakkel, J.H., Haasnoot, M. & Walker, W.E. (2016), comparación RDM–DAPP, *Environmental Modelling & Software*, DOI 10.1016/j.envsoft.2016.09.017.  ([45][fuente-45]) | Evidencia de complementariedad: RDM revela vulnerabilidades; DAPP organiza adaptación a través del tiempo. |
| Huan, X. & Marzouk, Y.M. (2013), “Simulation-based optimal Bayesian experimental design for nonlinear systems”, *Journal of Computational Physics*, DOI 10.1016/j.jcp.2012.08.013.  ([19][fuente-19]) | Base matemática para seleccionar experimentos informativos en simuladores no lineales. |
| Drovandi et al./Overstall et al., literatura de OED para discriminación de modelos.  ([18][fuente-18], [20][fuente-20]) | Permite pasar de “tenemos mecanismos rivales” a “esta observación/intervención los separaría mejor”. |
| Claxton et al. (2001), Bayesian Value-of-Information Analysis.  ([21][fuente-21]) | Separa decisión actual y valor de investigar más; útil como criterio de suficiencia cuando hay probabilidades/utilidades justificables. |
| Featherston & Doolan (2013), “Using System Dynamics to Inform Scenario Planning”.  ([29][fuente-29]) | Evidencia explícita de que SD puede aportar rigor a la construcción de escenarios. |
| Torres, Kunc & O'Brien (2017), “Supporting strategy using system dynamics”, *European Journal of Operational Research*, DOI 10.1016/j.ejor.2017.01.018.  ([31][fuente-31]) | Aplicación con CEOs y seguimiento posterior; refuerza el papel de los escenarios como apoyo al razonamiento, no como prescripción automática. |
| Geum, Lee & Park (2014), “Combining technology roadmap and system dynamics simulation to support scenario-planning”, DOI 10.1016/j.cie.2014.02.007.  ([33][fuente-33]) | Caso empresarial concreto de integración de SD con planificación por escenarios. |
| Shell, “What are Shell Scenarios?” y páginas del World Energy Model/Global Supply Model.  ([7][fuente-7], [9][fuente-9], [10][fuente-10]) | Fuentes primarias para el papel contemporáneo de modelos cuantitativos como comprobadores y cuantificadores de narrativas, no como pronósticos probabilísticos. |
| OpenModelica/OMPython User Guide.  ([46][fuente-46], [22][fuente-22]) | Base práctica para automatizar ensembles y diseños experimentales sin abandonar OpenModelica. |

La investigación deja también varios límites claros. Primero, la evidencia más fuerte de integración “SD → ensemble → Scenario Discovery” procede de energía, recursos naturales, infraestructura y política pública, mientras que en negocio, consumo y supply chain es más frecuente encontrar SD con un conjunto pequeño de escenarios definidos por los investigadores.  ([34][fuente-34], [37][fuente-37], [2][fuente-2]) Buffalo estaría trasladando una metodología madura de DMDU a un dominio empresarial donde la combinación exacta es menos común, aunque sus componentes individuales sí tienen precedentes empíricos.

Segundo, no existe un algoritmo universal que garantice “los escenarios correctos”. Incluso RDM es un proceso iterativo y parcialmente abierto en el que los analistas toman decisiones sobre formulación, muestreo, medidas de robustez y criterios de interés.  ([45][fuente-45]) Scenario Discovery mejora la trazabilidad de esas decisiones mediante métricas como coverage, density e interpretability, pero no elimina el juicio científico.  ([16][fuente-16])

Tercero, Shell aporta una tradición útil de *re-perception*, narrativas contrastantes y coherencia entre historias y modelos, pero las fuentes primarias revisadas no sostienen que la metodología Shell histórica o contemporánea deba tomarse como una extensión formal de System Dynamics. Shell afirma actualmente que utiliza dos grandes modelos energéticos y una base de recursos para probar y refinar sus escenarios; el World Energy Model sirve para mantener consistencia de las historias bajo múltiples supuestos.  ([17][fuente-17], [8][fuente-8]) **La conexión defendible para Buffalo es metodológica, no genealógica:** SD genera y explica comportamiento; EMA explora incertidumbre; Dynamic Scenario Discovery comprime las simulaciones; Scenario Planning convierte esas regiones en futuros inteligibles; RDM compara intervenciones; DAPP organiza adaptación; OED/EIG decide qué aprender después cuando la incertidumbre pueda formalizarse.  ([18][fuente-18], [5][fuente-5], [12][fuente-12], [2][fuente-2], [3][fuente-3])

El resultado es coherente con la intención científica de Buffalo: **no predecir un único futuro, no asignar probabilidades ficticias, no elegir automáticamente una intervención y no reemplazar al decisor humano**. Su salida puede ser, en cambio, un conjunto pequeño de escenarios dinámicos plausibles, cada uno trazable hasta mecanismos, datos y simulaciones concretas, acompañado de qué intervenciones funcionan, fallan o requieren adaptación bajo cada familia de futuros. Esta arquitectura está sustancialmente respaldada por la literatura de EMA, Scenario Discovery, RDM y DAPP; lo que requiere innovación propia en Buffalo no es una nueva teoría de escenarios, sino la ingeniería que conecte esas metodologías con el pipeline científico y con OpenModelica.  ([4][fuente-4], [23][fuente-23], [2][fuente-2])

## Enlaces de las fuentes

- [1][fuente-1] — https://www.sciencedirect.com/science/article/pii/S004016250900105X
- [2][fuente-2] — https://www.sciencedirect.com/science/article/pii/S0040162512002387
- [3][fuente-3] — https://www.sciencedirect.com/science/article/pii/S0040162512002491
- [4][fuente-4] — https://link.springer.com/chapter/10.1007/978-3-030-05252-2_15
- [5][fuente-5] — https://link.springer.com/chapter/10.1007/978-3-030-05252-2_2
- [6][fuente-6] — https://www.shell.com/news-and-insights/scenarios.html
- [7][fuente-7] — https://www.shell.com/news-and-insights/scenarios/what-are-shell-scenarios.html
- [8][fuente-8] — https://www.shell.com/news-and-insights/scenarios/what-scenario-planning-models-does-shell-use.html
- [9][fuente-9] — https://www.shell.com/news-and-insights/scenarios/what-scenario-planning-models-does-shell-use/global-supply-model.html
- [10][fuente-10] — https://www.shell.com/news-and-insights/scenarios/what-scenario-planning-models-does-shell-use/world-energy-model.html
- [11][fuente-11] — https://www.rand.org/content/dam/rand/pubs/research_reports/RR200/RR242/RAND_RR242.sum.pdf#page=6
- [12][fuente-12] — https://link.springer.com/chapter/10.1007/978-3-030-05252-2_4
- [13][fuente-13] — https://www.sciencedirect.com/science/article/pii/S095937801200146X
- [14][fuente-14] — https://onlinelibrary.wiley.com/doi/10.1002/sdr.1641
- [15][fuente-15] — https://onlinelibrary.wiley.com/doi/full/10.1002/sdr.70011
- [16][fuente-16] — https://onlinelibrary.wiley.com/doi/full/10.1002/ffo2.8
- [17][fuente-17] — https://blogs.shell.com/2017/09/11/behind-the-scenes-of-the-shell-scenarios/
- [18][fuente-18] — https://link.springer.com/article/10.1007/s11222-022-10078-2
- [19][fuente-19] — https://www.sciencedirect.com/science/article/pii/S0021999112004597
- [20][fuente-20] — https://www.sciencedirect.com/science/article/pii/S016974390800155X
- [21][fuente-21] — https://www.cambridge.org/core/journals/international-journal-of-technology-assessment-in-health-care/article/abs/bayesian-valueofinformation-analysis/DB4C860801FB04619DAC21B2F65B1B06
- [22][fuente-22] — https://openmodelica.org/doc/OpenModelicaUsersGuide/latest/ompython.html
- [23][fuente-23] — https://openmodelica.org/free-and-open-source-software/ompython/
- [24][fuente-24] — https://openmodelica.org/doc/OpenModelicaUsersGuide/v1.28.0/scripting_api.html
- [25][fuente-25] — https://link.springer.com/chapter/10.1007/978-3-030-05252-2_1
- [26][fuente-26] — https://www.sciencedirect.com/science/article/abs/pii/S1364815217309507
- [27][fuente-27] — https://www.sciencedirect.com/science/article/pii/S1364815212003131
- [28][fuente-28] — https://proceedings.systemdynamics.org/1994/proceed/papers_vol_1/barla002.pdf#page=2
- [29][fuente-29] — https://proceedings.systemdynamics.org/2013/proceed/papers/P1193.pdf#page=1
- [30][fuente-30] — https://www.sciencedirect.com/science/article/abs/pii/S037722171730053X
- [31][fuente-31] — https://www.sciencedirect.com/science/article/pii/S037722171730053X
- [32][fuente-32] — https://www.sciencedirect.com/science/article/abs/pii/S0360835214000503
- [33][fuente-33] — https://www.sciencedirect.com/science/article/pii/S0360835214000503
- [34][fuente-34] — https://journal.sbm.itb.ac.id/index.php/ajtm/article/view/334
- [35][fuente-35] — https://ideas.repec.org/a/spr/operea/v23y2023i2d10.1007_s12351-023-00769-7.html
- [36][fuente-36] — https://www.sciencedirect.com/science/article/pii/S0305054813000798
- [37][fuente-37] — https://sajie.journals.ac.za/pub/article/view/2468
- [38][fuente-38] — https://www.sciencedirect.com/science/article/pii/S2193943821000200
- [39][fuente-39] — https://www.sciencedirect.com/science/article/abs/pii/S0040162514000419
- [40][fuente-40] — https://www.sciencedirect.com/science/article/pii/S0040162514000419
- [41][fuente-41] — https://www.sciencedirect.com/science/article/pii/S0016328712001978
- [42][fuente-42] — https://github.com/quaquel/EMAworkbench
- [43][fuente-43] — https://github.com/quaquel/EMAworkbench/blob/master/README.md?plain=1
- [44][fuente-44] — https://www.researchgate.net/publication/266099200_Shaping_the_Next_One_Hundred_Years_New_Methods_for_Quantitative_Long-Term_Policy_Analysis
- [45][fuente-45] — https://research-portal.uu.nl/en/publications/comparing-robust-decision-making-and-dynamic-adaptive-policy-path/
- [46][fuente-46] — https://openmodelica.org/doc/OpenModelicaUsersGuide/1.28/ompython.html

[fuente-1]: <https://www.sciencedirect.com/science/article/pii/S004016250900105X>
[fuente-2]: <https://www.sciencedirect.com/science/article/pii/S0040162512002387>
[fuente-3]: <https://www.sciencedirect.com/science/article/pii/S0040162512002491>
[fuente-4]: <https://link.springer.com/chapter/10.1007/978-3-030-05252-2_15>
[fuente-5]: <https://link.springer.com/chapter/10.1007/978-3-030-05252-2_2>
[fuente-6]: <https://www.shell.com/news-and-insights/scenarios.html>
[fuente-7]: <https://www.shell.com/news-and-insights/scenarios/what-are-shell-scenarios.html>
[fuente-8]: <https://www.shell.com/news-and-insights/scenarios/what-scenario-planning-models-does-shell-use.html>
[fuente-9]: <https://www.shell.com/news-and-insights/scenarios/what-scenario-planning-models-does-shell-use/global-supply-model.html>
[fuente-10]: <https://www.shell.com/news-and-insights/scenarios/what-scenario-planning-models-does-shell-use/world-energy-model.html>
[fuente-11]: <https://www.rand.org/content/dam/rand/pubs/research_reports/RR200/RR242/RAND_RR242.sum.pdf#page=6>
[fuente-12]: <https://link.springer.com/chapter/10.1007/978-3-030-05252-2_4>
[fuente-13]: <https://www.sciencedirect.com/science/article/pii/S095937801200146X>
[fuente-14]: <https://onlinelibrary.wiley.com/doi/10.1002/sdr.1641>
[fuente-15]: <https://onlinelibrary.wiley.com/doi/full/10.1002/sdr.70011>
[fuente-16]: <https://onlinelibrary.wiley.com/doi/full/10.1002/ffo2.8>
[fuente-17]: <https://blogs.shell.com/2017/09/11/behind-the-scenes-of-the-shell-scenarios/>
[fuente-18]: <https://link.springer.com/article/10.1007/s11222-022-10078-2>
[fuente-19]: <https://www.sciencedirect.com/science/article/pii/S0021999112004597>
[fuente-20]: <https://www.sciencedirect.com/science/article/pii/S016974390800155X>
[fuente-21]: <https://www.cambridge.org/core/journals/international-journal-of-technology-assessment-in-health-care/article/abs/bayesian-valueofinformation-analysis/DB4C860801FB04619DAC21B2F65B1B06>
[fuente-22]: <https://openmodelica.org/doc/OpenModelicaUsersGuide/latest/ompython.html>
[fuente-23]: <https://openmodelica.org/free-and-open-source-software/ompython/>
[fuente-24]: <https://openmodelica.org/doc/OpenModelicaUsersGuide/v1.28.0/scripting_api.html>
[fuente-25]: <https://link.springer.com/chapter/10.1007/978-3-030-05252-2_1>
[fuente-26]: <https://www.sciencedirect.com/science/article/abs/pii/S1364815217309507>
[fuente-27]: <https://www.sciencedirect.com/science/article/pii/S1364815212003131>
[fuente-28]: <https://proceedings.systemdynamics.org/1994/proceed/papers_vol_1/barla002.pdf#page=2>
[fuente-29]: <https://proceedings.systemdynamics.org/2013/proceed/papers/P1193.pdf#page=1>
[fuente-30]: <https://www.sciencedirect.com/science/article/abs/pii/S037722171730053X>
[fuente-31]: <https://www.sciencedirect.com/science/article/pii/S037722171730053X>
[fuente-32]: <https://www.sciencedirect.com/science/article/abs/pii/S0360835214000503>
[fuente-33]: <https://www.sciencedirect.com/science/article/pii/S0360835214000503>
[fuente-34]: <https://journal.sbm.itb.ac.id/index.php/ajtm/article/view/334>
[fuente-35]: <https://ideas.repec.org/a/spr/operea/v23y2023i2d10.1007_s12351-023-00769-7.html>
[fuente-36]: <https://www.sciencedirect.com/science/article/pii/S0305054813000798>
[fuente-37]: <https://sajie.journals.ac.za/pub/article/view/2468>
[fuente-38]: <https://www.sciencedirect.com/science/article/pii/S2193943821000200>
[fuente-39]: <https://www.sciencedirect.com/science/article/abs/pii/S0040162514000419>
[fuente-40]: <https://www.sciencedirect.com/science/article/pii/S0040162514000419>
[fuente-41]: <https://www.sciencedirect.com/science/article/pii/S0016328712001978>
[fuente-42]: <https://github.com/quaquel/EMAworkbench>
[fuente-43]: <https://github.com/quaquel/EMAworkbench/blob/master/README.md?plain=1>
[fuente-44]: <https://www.researchgate.net/publication/266099200_Shaping_the_Next_One_Hundred_Years_New_Methods_for_Quantitative_Long-Term_Policy_Analysis>
[fuente-45]: <https://research-portal.uu.nl/en/publications/comparing-robust-decision-making-and-dynamic-adaptive-policy-path/>
[fuente-46]: <https://openmodelica.org/doc/OpenModelicaUsersGuide/1.28/ompython.html>
