# Buffalo · Experimento de campaña comercial en una cafetería
**Documento 1 de 3 — Planteamiento experimental**  
**Versión 0.3 · 2 de enero de 2027 · Borrador para discusión**

## 1. Propósito

Investigar las consecuencias de una intervención comercial concreta en una cafetería, utilizando evidencia de negocios reales, registros de una cafetería sintética, dinámica de sistemas y el contrato matemático de Buffalo.

El experimento no busca completar el diagnóstico del negocio ni demostrar que Buffalo puede predecir el futuro. Busca determinar si puede construir escenarios plausibles, explicar las condiciones que producen resultados diferentes, cuantificar consecuencias relevantes y entregar evidencia útil para una decisión humana. La investigación está subordinada a esta pregunta, no a la búsqueda indefinida de explicaciones.

## 2. Pregunta y delimitación

**Pregunta del dueño:** «Quiero atraer más gente durante un mes mediante publicidad digital local y un paquete de café con pan con 30 % de descuento sobre su precio combinado habitual. ¿Qué podría ocurrir, bajo qué condiciones y qué tendría que observar durante la campaña?».

| Elemento | Definición propuesta |
|---|---|
| Unidad de estudio | Cafetería Custodio 01, salvo incompatibilidad verificada de SDSC con la intervención |
| Acción A0 | Continuar la operación vigente, sin campaña |
| Acción A1 | Publicidad digital local + paquete café con pan a 70 % del precio habitual combinado |
| Acción A1+pan | Misma campaña que A1, con aumento explícito de pan_factor como segunda palanca; sin otros cambios |
| Duración | 28 días consecutivos; mes experimental, cuatro semanas completas |
| Presupuesto | B en MXN, por acordar con el dueño; explorar niveles de B sin atribuirles respuesta no demostrada |
| Producto | Tipo de café y pan, precio, disponibilidad, horario y elegibilidad por definir con menú y encargado |
| Corte y estado inicial | t = 0 al cierre del 30 de enero de 2025; primer día de campaña 31 de enero, último 27 de febrero de 2025 (28 días), salvo que el custodio documente otro estado efectivo antes de ejecutar |
| Política operativa | A0 y A1 conservan punto y tope de abasto al 30 % (estado documentado); sin cambios adicionales de personal ni abasto, incluido el pedido habitual de pan dulce y su pan_factor. Verificar estado efectivo con custodio; 2024 se usa como evidencia y sensibilidad, no como A0 de esta campaña |
| Seguimiento posterior | Opcional, únicamente si la pregunta incluye retención y existe presupuesto de observación; no forma parte del criterio primario de 28 días |

No se presume que el dueño desea maximizar ventas brutas, resolver la caída histórica de visitantes o alcanzar un porcentaje de aumento previamente inventado. El usuario representa al dueño y declara su objetivo de afluencia, presupuesto, pérdida tolerable, restricciones de servicio y relevancia de la repetición de visitas. El custodio proporciona los costos disponibles; si no existen, se podrán documentar referencias externas y sensibilidad condicional, nunca convertirlas en costos observados. Si estos aún no existen, se presentan umbrales condicionales.

### Política de pan dulce: control experimental

A0 y A1 mantienen la misma regla de pedido y el mismo pan_factor vigentes al corte. No se aumenta el pedido para acompañar la promoción en A1. La revisión reporta un pedido habitual histórico de aproximadamente 15.5 piezas/día, 11.2 ventas/día y un sobrante medio de 3.7 piezas/día en 2024. Son cifras de referencia pendientes de verificar con los registros y la política efectiva de enero; no se impone artificialmente un suministro constante igual al promedio histórico. La disponibilidad útil limita los paquetes realizables a cada momento, compartiendo stock con las ventas habituales: el sobrante medio no equivale a capacidad incremental garantizada.

A1+pan es la tercera alternativa principal: comparar con A0 y con A1 manteniendo los restantes controles y contabilizando compras y merma adicionales. Explorar una malla pequeña de ajustes de pan_factor, con límites justificados por la capacidad, caducidad y política observada. No fijar un valor operativo antes de verificar estos datos. Cualquier cambio real requiere autorización y compatibilidad de API.

### Situación de partida conocida

El repositorio buffalo-modelico, rama custodio-01-sin-leche, documenta una reducción de entradas cercana a 15 % interanual y una mejora en disponibilidad de leche tras modificar la política de abasto. La causa de la pérdida de visitantes no está identificada y no es necesario resolverla para evaluar la campaña, aunque posibles cambios de demanda externa deben permanecer en los escenarios.

El análisis preliminar CAMPANA.md usa multiplicadores de afluencia de +10, +25 y +50 %: estos **son supuestos de sensibilidad**, no efectos estimados de publicidad. El informe cuenta 8.7 folios diarios con bebida y pan dulce (precio medio 85 MXN), y estima 223 MXN/día de descuento si todos fueran elegibles y mantuvieran la compra; la elegibilidad efectiva deberá verificarse. Un americano con pan cuesta 80 MXN normalmente y 56 MXN con la promoción. El informe señala falta de pan en la representación, ausencia de caja, barra y mesas, y costos/margen desconocidos. Los 10,000 MXN de pauta y margen de 60 % allí ilustrados no son datos del negocio. No trasladar el resultado preliminar como predicción del experimento.

### Dos componentes de conocimiento

- **Comercial, parcialmente exógeno al modelo operativo:** respuesta a pauta, captación incremental, canibalización y composición del paquete. No identificadas hoy en el caso; buscar evidencia externa transferible y explorar rangos condicionales. No atribuir a un aumento impuesto de entradas la eficacia de la publicidad.
- **Operativo, contrastable con registros disponibles:** inventarios de pan, café y leche, compras, caducidad, carga de atención, espera y grupos sin pago observado. Contrastar en el dominio histórico observado; las consecuencias bajo cargas nuevas son proyecciones, no observaciones. Examinar si restricciones físicas generan puntos de equilibrio no lineales o si la referencia sencilla basta; no presuponer concavidad ni rentabilidad negativa.

## 3. Resultados que interesa conocer

1. **Afluencia incremental:** diferencia de entradas presenciales acumuladas (personas) entre A1 y A0; porcentaje respecto a A0 si el denominador es positivo. Mostrar trayectoria diaria y por franjas cuando sea posible.
2. **Resultado económico:** contribución incremental de la campaña en MXN, descontando costos variables, publicidad y cambios de inventario según convención contable explícita. No equiparar facturación con beneficio.
3. **Conversión y composición:** tickets presenciales, paquetes, compras adicionales, compras habituales desplazadas al paquete (café + pan, café solo y otras composiciones), compras adicionales, otros productos y grupos sin pago observado. Distinguir entre personas, grupos, folios y piezas.
4. **Capacidad y calidad:** duración/reparto de espera, saturación, grupos sin pago observado y, cuando haya observación directa separada, salidas por abandono, disponibilidad de pan, café, leche y otros insumos relevantes, merma y pérdida de venta por faltantes.
5. **Repetición:** si existe observación autorizada que relacione visitas de una misma entidad de forma válida. Sin ella, no presentar una recuperación de clientela identificada ni proyectar valor de vida del cliente como hecho.

## 4. Hipótesis y escenarios: dos objetos distintos

Las hipótesis son proposiciones sobre mecanismos o relaciones del sistema, sujetas a modificación con evidencia. Un escenario es una familia interpretable de comportamientos simulados, asociada a mecanismos, condiciones externas y parámetros compatibles con el conocimiento disponible, bajo acciones explícitas. No confundir escenario con hipótesis, acción o una sola trayectoria. La incertidumbre se explora primero; las familias se identifican después.

Hipótesis iniciales, abiertas y no exhaustivas:

- H1: la pauta aumenta el conocimiento de la oferta y genera visitas incrementales.
- H2: el descuento modifica principalmente la elección de producto de personas que ya habrían visitado la cafetería (canibalización).
- H3: la promoción induce compras complementarias o acerca a clientes que de otro modo no entrarían.
- H4: restricciones de pan, bebidas o capacidad de atención limitan el beneficio de la demanda adicional y pueden aumentar los grupos sin pago; el abandono por espera es un mecanismo rival que requiere evidencia específica.
- H5: el efecto persiste en parte tras terminar la campaña; rival H5b: se extingue con ella.
- H6: demanda externa, clima y calendario explican parte de las variaciones observadas sin que la campaña sea la causa.

No se requiere que estas hipótesis sean mutuamente excluyentes. Revisarlas tras adquirir evidencia externa, modelar, calibrar, simular, contrastar con el contrato y observar SDSC. El registro mínimo es hipótesis, evidencia a favor/en contra, rival, estado y consecuencia para la pregunta. No hay obligación de formular una nueva hipótesis por cada residuo del modelo.

Patrones ilustrativos que motivan la exploración, **no clases finales predeterminadas**:

| Escenario | Mecanismos dominantes | Consecuencia que lo distingue |
|---|---|---|
| Captación incremental | H1/H3, capacidad suficiente, baja sustitución | Aumentan entradas y contribución; vigilar costo por adquisición incremental |
| Sustitución de compra | H2, escaso crecimiento de entradas | Aumentan paquetes, pero cae contribución por visitante |
| Saturación operativa | H1/H3 con H4 | Hay demanda adicional pero faltantes o grupos sin pago limitan ventas |
| Efecto transitorio | H1 con H5b | Aumento durante campaña; no se atribuye retención posterior |
| Entorno desfavorable | H6 junto a cualquier respuesta a promoción | Resultado neto modesto pese a posible efecto incremental |

Comenzar con una malla pequeña de sensibilidad (EMA, Exploratory Modeling and Analysis). Calcular primero las entradas adicionales necesarias para alcanzar el equilibrio en cada condición; comparar con el cálculo lineal. Ampliar solo ante una diferencia material o dinámica no representada por la referencia. Construir realizaciones, variando estructuras, parámetros y condiciones externas respaldados o explícitamente hipotéticos, incluyendo respuesta nula o negativa si es compatible. Después identificar familias dinámicas relevantes mediante Dynamic Scenario Discovery (o análisis directo si el conjunto es pequeño y transparente). Las clases pueden combinar patrones, no están obligadas a coincidir con la tabla anterior. Documentar qué condiciones generan cada patrón, qué trayectorias lo sustentan y dónde hay solapamiento o excepciones. La cobertura del conjunto simulado depende del diseño experimental: no equivale a probabilidad de ocurrencia. Scenario Planning se utiliza al final para interpretar y comunicar los futuros descubiertos, no para imponer narrativas al modelo.

## 5. Arquitectura de la investigación

Repositorio de ejecución: [buffalo-modelico](https://github.com/yudocyudoc/buffalo-modelico), partiendo de custodio-01-sin-leche en una nueva rama de campaña (nombre propuesto: custodio-01-campana). Conservar resultados previos. El contrato v1.2 proviene de buffalo-lab y se reutiliza sin modificaciones. ChatGPT dirige la investigación y el modelado; Claudio realiza revisión independiente de SD y Neon revisión matemática y técnica del adaptador. El propietario decide y el custodio controla el mundo.


```text
Pregunta y límites
  └─ Evidencia interna + externa
         ↕
     Hipótesis (registro vivo)
         ↕
     Modelo mínimo SD ↔ contraste/calibración/validación
         ↕
     OpenModelica + EMA → conjunto de trayectorias A0/A1/A1+pan
         ↕
     Dynamic Scenario Discovery → familias y condiciones
         ↕
     Contrato matemático: consecuencias, robustez, riesgo,
     señales y VOI cuando son evaluables
         ├─ información decisiva faltante → investigación focalizada
         └─ comprensión suficiente → Scenario Planning (dossier)
                      ↓
           decisión humana / experimento autorizado, si viable
                      ↓
           observación SDSC y contraste prospectivo, si viable
                      ↓
           actualizar hipótesis y escenarios; cierre
```

La iteración es transversal: el contrato participa también en el contraste de hipótesis y selección de señales, cuando una pregunta y evidencia permitan evaluarlas, no solo al final. Solo se vuelve a investigar si el hallazgo puede modificar una conclusión material. Si la API no admite A1 o un comparador, se puede cerrar con contrastación histórica operativa y escenarios simulados condicionales, dejando no evaluado el efecto comercial real. No se exige la construcción de un orquestador, la generalización del contrato ni la implementación de métodos de optimización adaptativa para este piloto.

EMA y Scenario Discovery se usarán con el diseño mínimo que permita una exploración útil y explicable. Scenario Planning es la capa de salida para el dueño. No es necesario modificar la metodología de dinámica de sistemas.

## 6. Diseño comparativo

En OpenModelica, comparar A0, A1 y A1+pan para el mismo estado inicial, calendario, trayectoria exógena y realización de incertidumbre cuando proceda. No se incluyen pauta sola ni descuento solo en la primera fase; solo reconsiderarlos si hay evidencia y necesidad material de separar efectos.

En SDSC, el diseño preferido es tres continuaciones de un mismo estado inicial y horizonte: A0, A1 y A1+pan, con condiciones exógenas comparables y, si la fachada lo permite, diseño pareado. Ver documento 2: no está acreditado que la sesión de Custodio 01 permita la acción o bifurcación. Si no existe comparación válida, declarar explícitamente un contraste antes/después o una evaluación exclusivamente simulada; nunca presentar el primero como causalidad demostrada.

Para evaluar el proceso Buffalo, registrar anticipadamente las trayectorias, las familias descubiertas, sus condiciones y predicciones antes de revelar resultados futuros del mundo sintético, si hay ejecución autorizada. No ajustar la predicción retrospectivamente: una revisión posterior es un nuevo resultado. Un caso no permite establecer eficacia general del método ni estimar respuesta promedio de cafeterías reales.

## 7. Cierre y entregable

**Criterio de fracaso técnico:** antes de simular cambios comerciales, fijar por escrito las métricas, tolerancias y partición temporal de contraste operacional del documento 3. Si el modelo no supera los criterios de pan y grupos sin pago observado, no presentar proyecciones de congestión/abasto como validadas. Un resultado sin ventaja frente al cálculo sencillo es un resultado válido, no motivo para añadir complejidad.


El producto final es un dossier breve de escenarios descubiertos, trazables a realizaciones y evidencia: antecedentes empíricos y transferibilidad, alternativas admisibles, trayectorias y rangos de afluencia/contribución, condiciones de saturación y pérdida, puntos de equilibrio, señales discriminantes, incertidumbres decisivas y limitaciones. Debe permitir al dueño distinguir qué condiciones hacen atractiva, inviable o insuficientemente respaldada la intervención.

Se cierra al cumplir ese entregable, agotar el presupuesto autorizado, identificar un bloqueo material que no puede resolverse con fuentes disponibles, o dejar de obtener información relevante para la pregunta. Si no se puede estimar un aumento de afluencia defendible, se reportan escenarios de sensibilidad y qué observación permitiría avanzar; no se fabrica una cifra promedio.

## 8. Referencias de trabajo

- [CAMPANA.md](https://github.com/yudocyudoc/buffalo-modelico/blob/custodio-01-sin-leche/casos/custodio-01/Cafeteria/CAMPANA.md): análisis preliminar, no respuesta estimada de la campaña.
- [Cafeteria/README.md](https://github.com/yudocyudoc/buffalo-modelico/blob/custodio-01-sin-leche/casos/custodio-01/Cafeteria/README.md): modelo base y límites.
- [Custodio 01](https://github.com/yudocyudoc/buffalo-modelico/tree/custodio-01-sin-leche/casos/custodio-01): evidencia, intervenciones y estado.
- Documentos compañeros: Buffalo_02_Protocolo_datos_API_v0.3.md y Buffalo_03_OpenModelica_contrato_matematico_v0.3.md.

- [Investigación: Dinámica de sistemas como núcleo científico y Scenario Planning como capa de salida para Buffalo](deep-research-report_sd_shell.md), antecedentes sobre EMA, Dynamic Scenario Discovery y planificación por escenarios. Aplicación al caso aún por evaluar.
- Revisión de Neon de v0.1 y diagnóstico del adaptador de campaña (conversación, 2 de enero de 2027).

**Estado:** borrador; no autoriza consumo de recursos ni modifica SDSC o el contrato.
