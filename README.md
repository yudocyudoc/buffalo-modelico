# Buffalo-Modelico

Laboratorio independiente de investigación con Modelica y OpenModelica. Exploramos primero en Google Colab; después trasladaremos las pruebas útiles a un entorno reproducible en GitHub.

No es una migración de Buffalo ni una nueva arquitectura. Buscamos reutilizar herramientas científicas existentes y comprobar sus posibilidades y límites con experimentos mínimos.

## Cuadernos

| Cuaderno | Ejecutar | Pregunta |
|---|---|---|
| 01 · Razonamiento cualitativo | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/01_razonamiento_cualitativo.ipynb) | ¿Qué estados se pueden descartar sin cuantificar parámetros? |
| 02 · Cafetería mínima: conceptualización | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/02_cafeteria_conceptualizacion.ipynb) | ¿Qué puede inferirse de la estructura causal antes de asignar parámetros? |
| 03 · Mecanismos rivales | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/03_mecanismos_rivales.ipynb) | ¿Qué intervenciones separan hipótesis con la misma historia inicial? |
| 04 · Selección de pruebas | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/04_seleccion_pruebas.ipynb) | ¿Qué pruebas distinguen rivales con el menor costo garantizado? |
| 05 · Dinámica continua y eventos discretos | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/05_dinamica_continua_eventos.ipynb) | ¿Cuándo importa la granularidad de los pedidos y las llegadas? |
| 06 · Retroalimentación y seguimiento | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/06_retroalimentacion_seguimiento.ipynb) | ¿Cómo separar mejora operativa, respuesta lenta, arrastre y decisión de sostener? |

| 07 · Bibliotecas nativas y bucles | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/07_bibliotecas_nativas_bucles.ipynb) | ¿Cómo componer niveles, tasas y retroalimentaciones sin reescribir el integrador? |
| 08 · Reutilización de moléculas y datos | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/08_reuso_moleculas_datos.ipynb) | ¿Qué recuperamos de IGC y cómo se inyecta una observación externa? |

Usar runtime CPU y ejecutar las celdas en orden. La instalación de OpenModelica es opcional (activada por defecto) y puede tardar varios minutos. Las primeras celdas no requieren OpenModelica.

## Resultado inicial

En las ecuaciones 7–9 del artículo de Klenk et al. (2014), 243 combinaciones de signos se reducen a 87 mediante restricciones locales y a 59 al añadir una relación algebraicamente redundante. HiGHS confirma los mismos 59 patrones mediante factibilidad conjunta. Las aserciones algebraicas se verificaron localmente; la ejecución guardada en Colab confirmó también el aplanamiento y la factibilidad con OpenModelica 1.28.0.

No se reproduce el razonador completo del artículo, no se generan trayectorias y no se descubre estructura causal automáticamente.

En el cuaderno 02, los balances permiten 44 patrones base y 229 contrastes instantáneos factibles. Las pruebas de intervención y las cinco alternativas para un mayor crecimiento de pedidos pendientes pasaron localmente, así como la generación de diagramas y la equivalencia algebraica del código Modelica. La ejecución guardada en Colab verificó la equivalencia del modelo aplanado en OpenModelica 1.28.0.

En el cuaderno 03, cinco hipótesis (tres formas funcionales) comparten una capacidad inicial de 0.75 pedidos/min. La respuesta a tres refuerzos separa los cinco candidatos en condiciones ideales. Los controles algebraicos y las predicciones analíticas pasaron localmente; las 20 trayectorias se ejecutaron en Colab con OpenModelica 1.28.0 y coincidieron con la referencia analítica, conservando pedidos.

En el cuaderno 04, con error acotado ±0.10, la selección adaptativa explica por 4–8 puntos de investigación, frente a 8 en las tres pruebas básicas fijas; encontrar un refuerzo operativo común cuesta 4. Con ±0.20, no se garantiza explicación única; el instrumento fino permite actuar por 5 puntos, pero no garantiza identificar el refuerzo mínimo. Costos y límites de error didácticos. Las pruebas del planificador pasaron localmente y la ejecución guardada en Colab reprodujo las veinte configuraciones, extrajo las predicciones de OpenModelica y confirmó todos los resultados.

En el cuaderno 05, las referencias independientes entregan 12 pedidos en los cuatro escenarios. Con llegadas regulares, la espera FIFO es cero con uno o dos baristas; con ráfagas, pasa de 72 a 24 s al reforzar. El fluido divisible predice una mejora equivalente incluso cuando la espera FIFO es cero. El caso conserva el volumen y depende de su distribución temporal y granularidad. Se verificaron las referencias analíticas y de calendario localmente; la corrida guardada en Colab confirmó las 10 instancias nativas, con 12 comparaciones y las comprobaciones de FIFO, conservación y áreas.

En el cuaderno 06, una prueba de 14 días en el mundo de respuesta lenta pierde $1,304.60 durante el refuerzo, recupera $4,310.51 después de retirarlo y termina con $3,005.91 incrementales a 91 días. En el mundo nulo, el neto es −$2,240. Las cifras son construidas para ilustrar demoras y no se validan en negocios reales. Las 12 referencias SciPy pasaron localmente; falta comprobar las simulaciones nativas en Colab.

En el cuaderno 07 se compone un stock con tasas de la biblioteca SystemDynamics 2.1.2 y bloques de MSL 4.0.0. Cuatro parametrizaciones ilustran R1 reforzador, B1 compensador y ambos bucles. Las referencias analíticas y sus aserciones pasaron localmente; verificación nativa pendiente.

En el 08 se verificaron por Git blob SHA los dos paquetes originales de IGC/Short E1 (cuatro moléculas ya en Modelica). Las tres referencias numéricas comprueban conservación e independencia de un filtro informacional. Se incorpora un extracto de diez compras del 1 de marzo de 2024 de la serie publicada CoffeeSales (máquina expendedora, procedencia declarada por el autor). La entrada horaria y el total del extracto están comprobados localmente; falta verificar las cuatro simulaciones nativas y los 25 bordes horarios. No hay identificación de colas ni calibración a datos reales.

## Siguiente etapa

Continuar en tandas de dos cuadernos y aprovechar las bibliotecas existentes antes de implementar otras. Integrar datos observados con semántica explícita; desarrollar composición y calibración sobre casos controlados y contrastes adecuados. No confundir reproducción de registros con validación causal ni datos sintéticos con observaciones. Mantener OpenModelica y SystemDynamics como candidatos a infraestructura central, sin asumir que sustituyan a la investigación ni a la inferencia.

Por ahora no se activa CI; la instalación y la ejecución nativa siguen en Colab. Después de verificar los nuevos ejercicios convendrá extraer los paquetes y automatizar pruebas.

## Referencias

- Schaffernicht, M. (2009). [Indagación de situaciones dinámicas mediante la dinámica de sistemas. Tomo I: Fundamentos](https://drive.google.com/file/d/1hPBUHrgI5vc1JqYC446y9ZEZNDYq0v4t/view). Editorial Universidad de Talca.

- [Qualitative Reasoning with Modelica Models](https://doi.org/10.1609/AAAI.V28I1.8876), Klenk, de Kleer, Bobrow y Janssen (2014).
- [Making Modelica Applicable for Formal Methods](https://doi.org/10.3384/ecp14096205), Klenk et al. (2014).
- [Laboratorio matemático de Buffalo](https://github.com/yudocyudoc/mathematical-foundations/tree/experimentos/buffalo-math-colab/buffalo-colab).

- [Moléculas originales de IGC](https://github.com/yudocyudoc/IGC/tree/main/src/modelica) y [SystemDynamics 2.1.2](https://build.openmodelica.org/Documentation/SystemDynamics.html).
- Isaienkov, Y. [Coffee Sales](https://www.kaggle.com/datasets/ihelon/coffee-sales); [copia pública](https://huggingface.co/datasets/tablegpt/CoffeeSales).
