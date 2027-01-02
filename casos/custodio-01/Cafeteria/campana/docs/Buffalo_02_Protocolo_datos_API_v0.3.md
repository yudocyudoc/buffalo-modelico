# Buffalo · Protocolo operativo, datos y API
**Documento 2 de 3 · Versión 0.3 · 2 de enero de 2027 · Borrador**

## 1. Separación de responsabilidades

- Investigador principal (ChatGPT): formular y revisar hipótesis; consultar evidencia permitida; modelar y contrastar operación en OpenModelica, ejecutar exploración EMA y exportar tripletas A0/A1/A1+pan con incertidumbres explícitas.
- Revisor independiente de SD (Claudio): revisar ecuaciones, unidades, balances, estructura, evidencia e interpretación de las simulaciones. Señalar errores y contraejemplos concretos; no dirigir la investigación ni abrir líneas ajenas a la pregunta.
- Revisor matemático (Neon): revisar el adaptador delgado y sus pruebas, los pares de simulación, consecuencias y sensibilidad, y las señales cuando proceda. ChatGPT dirige su implementación a partir del núcleo existente, sin modificar contratación. No elegir el mecanismo de SDSC leyendo su implementación.
- Custodio/operador: conserva el mundo y las configuraciones privadas, valida capacidades y presupuesto, registra solicitudes y ejecuta únicamente intervenciones autorizadas.
- Dueño/usuario: define objetivos y restricciones, autoriza acciones y gastos y decide cómo actuar. No se delega esta decisión a Buffalo.

La ejecución y el adaptador local residen en buffalo-modelico, rama nueva derivada de custodio-01-sin-leche; buffalo-lab proporciona la referencia reproducible del contrato v1.2, sin modificarlo. Mantener idéntica la política de pedido de pan dulce y pan_factor en A0/A1/A1+pan; verificar el estado efectivo, registrar compras, existencias y merma. A1+pan es la tercera alternativa principal y cambia solo el pedido de pan además de la campaña; comparar con ambas alternativas.

No hace falta construir software de orquestación nuevo para el piloto. Un registro de hipótesis, solicitudes, predicciones y resultados compartido es suficiente.

## 2. Reglas de evidencia

1. Utilizar el estado visible del caso y los registros entregados por API. No leer el generador, archivos de verdad, semillas, configuraciones privadas, sesión descomprimida ni parámetros ocultos. No cambiar de mundo porque no confirma una hipótesis.
2. Distinguir datos observados **del sistema sintético** y datos empíricos de cafeterías reales. Son fuentes diferentes. Un resultado de SDSC no representa evidencia de mercado.
3. Distinguir medición directa, registro administrativo, entrevista, cálculo derivado, estimación empírica externa y supuesto de escenario. Registrar procedencia, fecha, unidad, intervalo, cobertura y transformaciones. Ausencia de registro no equivale a cero.
4. No convertir una hipótesis en un hecho por el solo ajuste del modelo. Registrar resultados que contradicen el modelo y revisar hipótesis cuando corresponda.
5. Buscar antecedentes externos centrados en publicidad local, promociones de restauración, descuentos combinados, visitas incrementales, compra complementaria, canibalización, costos y persistencia. Preferir estudios de campo con comparador y resultados observados. Extraer muestra, diseño, intensidad y duración, producto, efecto absoluto/relativo, incertidumbre, condiciones y país. Separar impresiones, clics, intención, visitas, transacciones e ingresos. No extrapolar automáticamente elasticidades ni sumar efectos de descuento y pauta de investigaciones incompatibles.
6. Distinguir predicción del modelo y observación futura; no utilizar información posterior al corte para calibrar, elegir señales o definir el experimento. Guardar predicciones reproducibles antes de avanzar, sin burocracia de congelamientos intermedios.
7. No extender el diagnóstico a problemas ajenos. Abrir una investigación adicional solo si altera algún escenario o conclusión material del ejercicio.
8. Separar evidencia comercial externa y supuestos de captación/canibalización de evidencia operativa interna. La operación se contrasta con registros históricos; un desempeño fuera del dominio observado es una proyección condicional.
9. No convertir la frecuencia de simulaciones en probabilidad empírica. Los pesos de preferencia o creencias declarados por el dueño no equivalen a observaciones del mundo. Identificar explícitamente el diseño EMA y la procedencia de sus rangos.

## 3. Estado de la API conocido: verificación previa indispensable

Fuente: estado_final.json y README de Custodio 01, rama custodio-01-sin-leche. El corte documentado es **30 de enero de 2025**, saldo **972 puntos**, **9 avances**. Estos son valores históricos del archivo, no comprobación de una sesión en vivo. Se documenta GET /estado y POST /experimento para la acción abasto. La interfaz del custodio no es necesariamente la API genérica de SDSC (README de main: POST /experimentos).

**Línea base:** t = 0 al cierre del 30 de enero de 2025, con punto y tope al 30 %; ventana prevista del 31 de enero al 27 de febrero. Verificar el estado efectivo y la política al iniciar: si difieren, documentar el corte correcto y reconstruir ambos comparadores sobre ese mismo estado antes de simular o avanzar. No usar la operación de 2024 como comparador de enero.

En el snapshot de estado se enumeran acciones de personal (contratar, mover_turno, reasignar), surtido (ofrecer_alternativas), abasto (punto_factor, meta_factor, pan_factor). **No se acredita una acción de pauta ni de paquete de productos.** Tampoco está acreditada una bifurcación de la sesión del custodio. El README de Custodio 01 indica que la intervención previa se comparó con su propio pasado, sin gemelo.

Verificación documental 2 de enero de 2027: se consultaron estado_final.json, README y CAMPANA.md de la rama custodio-01-sin-leche. Confirman el listado anterior, la ausencia de pauta/paquete y la comparación previa sin gemelo; pan_factor está listado, pero no consta ejecución combinada ni estado actual en vivo. Pendiente respuesta directa del custodio. Cero avances consumidos.

No enviar una solicitud ficticia denominada campaña, no usar un incremento exógeno de afluencia como si fuese la campaña y no sustituir el paquete por un descuento general de precios. Antes de autorizar cualquier avance, el custodio debe verificar vía interfaz/documentación pública:

| Capacidad | Condición mínima |
|---|---|
| Estado y recursos | Fecha actual, identificador opaco de caso/sesión, saldo, cupo, duración admitida por avance |
| Lectura | Fuentes, filtros, paginación, límites, tarifas y restricciones temporales |
| Pauta | Ejecución con intensidad/presupuesto, canal, fechas y comportamiento del sistema |
| Paquete | Descuento de 30 % solo al conjunto elegible; precio base, condiciones y registro del paquete |
| Comparación | Posibilidad de continuar A0, A1 y A1+pan desde el mismo estado sin que el investigador acceda a la verdad; control de factores exógenos |
| Observaciones futuras | Campos, frecuencia, agenda, costo y cobertura de entradas, grupos, compras y disponibilidad |
| Integridad | Validaciones previas sin consumo, resultado de la acción, tratamiento de errores y de reintentos |

Si no existe la intervención conjunta o un comparador válido, la fase simulada sigue siendo ejecutable y puede cerrar con escenarios OpenModelica, contraste histórico operativo y bloqueo documentado. No se podrá reivindicar validación prospectiva de la respuesta comercial; P1 no es una condición de cierre. Una futura ampliación de SDSC será otro encargo, implementado por el custodio de manera independiente, con mecanismos y parámetros sustentados y ocultos al investigador. No adaptar el mundo para que confirme el modelo de Buffalo.

## 4. Contrato mínimo de datos

El estado documentado autoriza 16 tablas; no todas son necesarias. Priorizar consultas existentes antes de solicitar otras.

| Fuente visible | Uso | Observaciones |
|---|---|---|
| entrevista (0 pts) | Intención del dueño, menú/recetas, costos, restricciones | Declaración; verificar si es posible; no inventar respuestas |
| pos (0) | Piezas, tickets distintos, importes y composición | Incluye app/remotos; separar cuando exista campo; no contar filas como personas |
| sensor (2) | Entradas por 5 min y fila en grupos | Estimaciones, excluye remoto; no identifica personas únicas |
| contexto (1) | Calendario, lluvia, temperatura | Ajuste de demanda y controles exógenos |
| inventario (1), pedidos_insumos (1) | Balance de insumos, disponibilidad, abasto | Conteo y pedido registrado no equivalen a stock físico ni recepción efectiva |
| comandas (2) | Bebidas preparadas y tiempos | Cierre puede faltar o retrasarse |
| salon (4) | Restricción de mesas/plazas | Reserva no es presencia física |
| cobros (1), cortes (1), banco (2), terminal (2) | Auditoría monetaria si cambia la conclusión | No duplicar importes; depósitos tienen fecha de abono |
| banqueta (2) | Peatones por 15 min y tasa agregada de captación | Incluye personas que entran; no son individuos únicos |
| muestra (3), observacion (3), muestra_surtido (3) | Grupos, espera, pérdidas de conversión, disponibilidad y sustitución | Prospectivas según agenda; muestra compradora no describe espera de todos |

Tarifas reportadas por snapshot, confirmar vigencia y unidad de cobro. No confundir puntos de consulta con avances o MXN. Fuentes prospectivas requieren validar agenda antes del avance; no se presume que se puedan recuperar retrospectivamente.

### Datos económicos y comerciales por obtener

Precio normal de cada SKU elegible y del paquete, impuestos/convención de ingreso, ingredientes y costo variable por unidad, costo incremental de preparación/embalaje/pago, compra y merma, valoración de remanente, presupuesto de pauta, condiciones comerciales y disponibilidad. El usuario actúa como dueño; el custodio informa los datos del negocio y su procedencia. Solicitar al dueño costos de personal adicional solo si se prevé que cambien; no cargar todo el salario base como incremento. Definir límite de pérdida y materialidad en MXN, por decisión del dueño.

Datos comerciales nuevos si existen: alcance, frecuencia, gasto de pauta, ventana de exposición, redención, atribución, piezas y paquete; condición de cliente nuevo/recurrente solo cuando observada válidamente. No exigir identificadores personales: pueden usarse cohortes sintéticas o conteos agregados si es suficiente. Una redención no prueba que la visita fue causada por la promoción.

### Precisión en los observables operativos

CAMPANA.md describe 151 de 366 días sin sobrante de pan dulce (no necesariamente agotamiento dentro de la jornada). En la muestra de enero, el tramo de carga de 16 o más corresponde a **personas que entran por media hora**; el porcentaje sin pago observado se calcula sobre grupos, no de personas. El 24 % ± 9 reportado corresponde a 96 grupos en el tramo de 16+ personas/30 min (1,461 grupos en la muestra completa). Se trata de grupos sin pago observado, no de abandono por espera identificado; la espera hasta entrega se mide solo entre quienes compraron. No extrapolar causalmente. La tabla observacion sí declara conteos imperfectos de salidas sin formarse o por abandono; tratarlos como canal distinto y verificar cobertura. Las proporciones de tiempo sin café al variar entradas surgen de la simulación anterior, no de nuevas mediciones. Conservar denominadores, relación entre eventos y cobertura; si se desconoce la hora del agotamiento, no inventarla.

### Forma de entrega y control

Para cada fuente: tabla y versión, periodo, unidad, zona horaria del caso, filtros, total y páginas recuperadas, campos requeridos, ausentes/duplicados y relación con observables del modelo. Si una unión por folio, grupo o evento no es posible, no inventarla. Conservar datos originales y derivados por separado; no incluir semillas ni verdad.

Exportar como CSV/JSON legible por OpenModelica o el evaluador, usando unidades y periodos explícitos. Acordar primero escenarios.csv, trayectorias.csv y economia.json conforme al documento 3; cada realización tiene identificador común en A0, A1 y A1+pan, con estado inicial, perfiles externos y unidad temporal compatibles. No construir servicios ni orquestadores para este intercambio. No convertir promedios mínimo/máximo en distribuciones sin respaldo. Datos faltantes críticos bloquean solo la conclusión afectada, no todo el ejercicio.

## 5. Secuencia experimental y registro de uso

1. Inspeccionar el estado vía fachada y confirmar listado de acciones/observables y costos. Sin consumir avances por mera exploración de rutas.
2. Recuperar evidencia existente y entrevistar sobre objetivos/costos. Revisar CAMPANA.md y resultados anteriores; reproducir los conteos relevantes de forma trazable a partir de registros, comprobar denominadores y contrastarlos independientemente con resultados del modelo. La preparación de datos puede hacerse fuera de OpenModelica.
3. Investigar evidencia externa, construir hipótesis y modelos mínimos, contrastar operación histórica y explorar con EMA tripletas A0/A1/A1+pan en OpenModelica. Identificar familias de trayectorias y condiciones mediante Scenario Discovery; no imponer narrativas previas. Entregar CSV/JSON al adaptador P0.
4. Evaluar consecuencias y sensibilidad con el adaptador P0; no implementar P1 ni mapas de pesos en la fase inicial. Solo reconsiderarlos ante una pregunta material, insumos válidos y observación ejecutable. No pedir datos únicamente porque son accesibles.
5. Entregar plan breve al usuario: acción, fecha, duración, observables, comparador, predicciones por escenario, recursos, supuestos y resultados que dejarían el problema abierto.
6. Solo tras autorización, fijar corte y versión del modelo/predicciones y ejecutar el experimento comparativo según capacidades verificadas. Registrar cada solicitud con hora lógica, acción, parámetros, respuesta, consumo y estado devuelto. No repetir automáticamente una acción cuyo resultado es incierto.
7. Si se autoriza y ejecuta una campaña, recuperar observaciones autorizadas, comprobar integridad, contrastar predicciones sin modificarlas y evaluar resultados. Revisión posterior, si procede, en una versión separada.

Propuesta de presupuesto operativo: **cero avances hasta verificar que existe la campaña y el contraste**. El número de avances requerido depende de la fachada y de si permite comparación pareada. No reservar nueve, ni consumir dos por inercia; solicitar autorización por plan específico.

## 6. Criterios de validez y parada

- Antes de proyectar campaña, aplicar la puerta de validación operacional definida en el documento 3. Registrar datos usados previamente, tolerancias y errores; no presentar un ajuste histórico como validación ciega.
- Criterio primario: resultado incremental de entradas en 28 días frente al comparador válido.
- Criterio adicional: beneficio/contribución incremental y restricciones operativas. Si faltan costos, reportar fórmulas y punto de equilibrio condicional, no una recomendación.
- Contraste de antes/después sin control: resultado descriptivo; no identificar causalidad a partir de la diferencia.
- No continuar tras el horizonte por mera curiosidad. Una observación adicional requiere hipótesis, señal y consecuencia material explícitas; el usuario decide si su costo se justifica. Si no se puede ejecutar una intervención válida o medir el resultado, cerrar con el motivo.
- Proteger contra contaminación: el custodio revela sólo registros autorizados. No calibrar con las observaciones que van a constituir la evaluación prospectiva.

## 7. Fuentes consultadas

- [README de Custodio 01](https://github.com/yudocyudoc/buffalo-modelico/blob/custodio-01-sin-leche/casos/custodio-01/README.md)
- [estado_final.json](https://github.com/yudocyudoc/buffalo-modelico/blob/custodio-01-sin-leche/casos/custodio-01/estado_final.json)
- [README de SDSC main](https://github.com/yudocyudoc/SDSC/blob/main/README.md), interfaz genérica; no confundir con la sesión custodiada.
- [CAMPANA.md](https://github.com/yudocyudoc/buffalo-modelico/blob/custodio-01-sin-leche/casos/custodio-01/Cafeteria/CAMPANA.md)

**Cierre alternativo:** si SDSC no admite campaña/comparador, finalizar con el dossier simulado, la evaluación P0 y el contraste histórico de la parte operativa, sin exigir VOI real ni EIG prospectivo. Mantener visible la incertidumbre comercial.

**Pendientes de aprobación:** alcance exacto de la oferta y presupuesto, acción API, comparador, costos, observaciones y política de autorización de avances. No se ha ejecutado campaña.
