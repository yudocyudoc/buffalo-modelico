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
| 09 · Interacción y dominancia de bucles | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/09_interaccion_dominancia_bucles.ipynb) | ¿Por qué aparece crecimiento en S y cómo cambia al ampliar una restricción? |
| 10 · Datos observados y predicción | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/10_datos_observados_prediccion.ipynb) | ¿Una memoria dinámica mejora el pronóstico de registros y qué no identifica? |
| 11 · Identificabilidad y calibración nativa | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/11_identificabilidad_calibracion.ipynb) | ¿Qué parámetro no se identifica con la operación habitual y qué prueba lo separa? |
| 12 · Incertidumbre predictiva | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/12_incertidumbre_predictiva.ipynb) | ¿Cuánto cubren y cuánto cuestan en amplitud las bandas empíricas de pronóstico? |
| 13 · Políticas dependientes del estado | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/13_politicas_dependientes_estado.ipynb) | ¿Cómo se comporta una intervención reactiva frente a un calendario fijo? |
| 14 · Seguimiento y revisión | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/14_seguimiento_revision.ipynb) | ¿Cuándo completar, extender o retirar una prueba al incorporar observaciones? |

| 15 · Interfaz del investigador | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/15_interfaz_investigador.ipynb) | ¿Cómo consultar un modelo compilado desde un investigador externo? |
| 16 · Generación de políticas | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/16_generacion_politicas.ipynb) | ¿Cómo generar políticas de retroalimentación y contrastarlas con otros patrones? |

| 17 · Biblioteca compartida | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/17_biblioteca_compartida.ipynb) | ¿Se pueden importar los modelos sin copiar sus ecuaciones? |
| 18 · Ciclo integrado | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/18_ciclo_integrado_investigacion.ipynb) | ¿Puede la evidencia dirigir la elección de observaciones y la revisión de una intervención? |

| 19 · Datos reales: reconstrucción | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/19_datos_reales_reconstruccion.ipynb) | ¿Qué stocks y flujos se reconstruyen a partir de registros reales de llamadas? |
| 20 · Datos reales: mecanismos de cola | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/20_mecanismos_cola_datos_reales.ipynb) | ¿Qué ley de salida predice mejor las colas fuera del mes de ajuste? |

| 21 · Transferencia temporal | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/21_transferencia_temporal_colas.ipynb) | ¿Se conserva la ventaja de la saturación en otros meses? |
| 22 · Cohortes de espera | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/22_cohortes_espera_abandono.ipynb) | ¿Las tasas de salida dependen de la edad de espera? |

| 23 · Diagnóstico de congestión | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/23_diagnostico_congestion.ipynb) | ¿Cambió el volumen, la fracción sin servicio o la composición de llamadas? |
| 24 · Cohortes por estado inicial | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/24_cohortes_estado_inicial.ipynb) | ¿Qué información disponible al ingresar mejora la predicción? |

| 25 · Cola por cohortes endógenas | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/25_cola_cohortes_endogena.ipynb) | ¿La cola calculada por el propio modelo aporta información útil? |
| 26 · Política de observación | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/26_politica_observacion.ipynb) | ¿Cuándo observar para detectar congestión con un presupuesto de lecturas? |

| 27 · Asimilación del estado observado | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/27_asimilacion_estado_observado.ipynb) | ¿Corregir el stock con una lectura mejora predicciones posteriores? |
| 28 · Política de investigación cerrada | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/28_politica_investigacion_cerrada.ipynb) | ¿Una política de lectura adaptativa mejora el pronóstico bajo presupuesto? |

| 29 · Diagnóstico de residuos de cohortes | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/29_diagnostico_residuos_cohortes.ipynb) | ¿Persiste el error cuando conocemos la cola inicial observada? |
| 30 · Recalibración vs. contexto | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/30_recalibracion_vs_contexto.ipynb) | ¿Revisar tasas o agregar contexto horario mejora fuera del mes de ajuste? |

| 31 · Recalibración de la cola completa | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/31_recalibracion_cola_completa.ipynb) | ¿Mejorar la predicción individual mejora el estimador de cola? |
| 32 · Revisión por evidencia | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/32_revision_parametros_por_evidencia.ipynb) | ¿Cuándo actualizar parámetros bajo la misma política de observación? |

Usar runtime CPU y ejecutar las celdas en orden. La instalación de OpenModelica es opcional (activada por defecto) y puede tardar varios minutos. Las primeras celdas no requieren OpenModelica.

## Casos y diagnósticos

| Trabajo | Qué contiene |
|---|---|
| [Custodio 01 · Un día de cada tres, sin leche](casos/custodio-01/README.md) | Un año de una cafetería sintética consultada solo por la API: evidencia, predicciones, cambio aplicado y resultado |
| [C-02 · La leche, la avena y el café como existencias](casos/custodio-01/c_02_abasto.ipynb) | El abasto de ese negocio en OpenModelica: historia, mecanismos rivales, contraste con el cambio, reglas de pedido y una predicción sin ejecutar |
| [Por qué fallaron M-03 y M-04](docs/diagnosticos_m03_m04/README.md) | Lo que se averiguó después de ejecutar [M-03](m_03_caja_corresponde.ipynb) y [M-04](m_04_por_que_regresa.ipynb) |

## Resultado inicial

En las ecuaciones 7–9 del artículo de Klenk et al. (2014), 243 combinaciones de signos se reducen a 87 mediante restricciones locales y a 59 al añadir una relación algebraicamente redundante. HiGHS confirma los mismos 59 patrones mediante factibilidad conjunta. Las aserciones algebraicas se verificaron localmente; la ejecución guardada en Colab confirmó también el aplanamiento y la factibilidad con OpenModelica 1.28.0.

No se reproduce el razonador completo del artículo, no se generan trayectorias y no se descubre estructura causal automáticamente.

En el cuaderno 02, los balances permiten 44 patrones base y 229 contrastes instantáneos factibles. Las pruebas de intervención y las cinco alternativas para un mayor crecimiento de pedidos pendientes pasaron localmente, así como la generación de diagramas y la equivalencia algebraica del código Modelica. La ejecución guardada en Colab verificó la equivalencia del modelo aplanado en OpenModelica 1.28.0.

En el cuaderno 03, cinco hipótesis (tres formas funcionales) comparten una capacidad inicial de 0.75 pedidos/min. La respuesta a tres refuerzos separa los cinco candidatos en condiciones ideales. Los controles algebraicos y las predicciones analíticas pasaron localmente; las 20 trayectorias se ejecutaron en Colab con OpenModelica 1.28.0 y coincidieron con la referencia analítica, conservando pedidos.

En el cuaderno 04, con error acotado ±0.10, la selección adaptativa explica por 4–8 puntos de investigación, frente a 8 en las tres pruebas básicas fijas; encontrar un refuerzo operativo común cuesta 4. Con ±0.20, no se garantiza explicación única; el instrumento fino permite actuar por 5 puntos, pero no garantiza identificar el refuerzo mínimo. Costos y límites de error didácticos. Las pruebas del planificador pasaron localmente y la ejecución guardada en Colab reprodujo las veinte configuraciones, extrajo las predicciones de OpenModelica y confirmó todos los resultados.

En el cuaderno 05, las referencias independientes entregan 12 pedidos en los cuatro escenarios. Con llegadas regulares, la espera FIFO es cero con uno o dos baristas; con ráfagas, pasa de 72 a 24 s al reforzar. El fluido divisible predice una mejora equivalente incluso cuando la espera FIFO es cero. El caso conserva el volumen y depende de su distribución temporal y granularidad. Se verificaron las referencias analíticas y de calendario localmente; la corrida guardada en Colab confirmó las 10 instancias nativas, con 12 comparaciones y las comprobaciones de FIFO, conservación y áreas.

En el cuaderno 06, una prueba de 14 días en el mundo de respuesta lenta pierde $1,304.60 durante el refuerzo, recupera $4,310.51 después de retirarlo y termina con $3,005.91 incrementales a 91 días. En el mundo nulo, el neto es −$2,240. Las cifras son construidas para ilustrar demoras y no se validan en negocios reales. Las 12 referencias SciPy pasaron localmente; la ejecución guardada confirmó 12/12 trayectorias nativas y el balance contable en OpenModelica 1.28.0.

En el cuaderno 07 se compone un stock con tasas de la biblioteca SystemDynamics 2.1.2 y bloques de MSL 4.0.0. Cuatro parametrizaciones ilustran R1 reforzador, B1 compensador y ambos bucles. Las referencias analíticas y sus aserciones pasaron localmente; la ejecución guardada confirmó 4/4 trayectorias nativas, altas, bajas y no negatividad.

En el 08 se verificaron por Git blob SHA los dos paquetes originales de IGC/Short E1 (cuatro moléculas ya en Modelica). Las tres referencias numéricas comprueban conservación e independencia de un filtro informacional. Se incorpora un extracto de diez compras del 1 de marzo de 2024 de la serie publicada CoffeeSales (máquina expendedora, procedencia declarada por el autor). La ejecución guardada confirmó tres composiciones nativas y el operador de registros en los 25 bordes horarios, incluidas las 10 compras del extracto. No hay identificación de colas ni calibración a datos reales.

En el 09 se construye crecimiento logístico con SystemDynamics y MSL, sin derivadas escritas en el modelo de dominio. R1 y la suma de rutas B1+B2 cambian su contribución marginal dominante en N=K/2 mientras K permanece fija. Una ampliación exógena de K permite observar una segunda transición. Referencias analíticas comprobadas localmente; la ejecución Colab confirmó las tres instancias nativas, estados y contribuciones marginales. No es inferencia de dominancia general ni un modelo calibrado de cafetería.

En el 10 se recupera una copia distinta y más extensa de CoffeeSales: 3,636 filas, 388 días calendario (7 sin filas). Para 116 días de examen posterior, MAE de la media por día de semana = 4.573, repetición semanal = 4.052, memoria FirstOrder = 3.934 registros/día (alpha=0.15, elegido solo en ajuste). La ejecución Colab comprobó el blob original, los 388 conteos, 389 estados nativos en bordes diarios y la equivalencia de los operadores observacionales; MAE nativo 3.934143. Una pequeña ventaja predictiva no identifica demanda, abandono ni causalidad. El primer día tiene 11 registros en esta copia, frente a 10 del extracto 08; no se fusionan fuentes.

En el 11 se reutiliza BoundedQueue de IGC byte a byte. En un laboratorio sintético, cinco capacidades son compatibles con carga baja y solo una con ambas cargas (rejilla de 25 combinaciones, error acotado). Las referencias analíticas y perfiles se comprobaron localmente. La ejecución guardada confirmó una compilación (6.24 s) y 50 ejecuciones mediante buildModel y -override (2.78 s), error máximo 2.48e-8 y misma compatibilidad. Tiempos de esa sesión, no garantía de rendimiento.

En el 12 se usa retrospectivamente el agregado real del 10 con partición 210 días de ajuste, 61 de calibración y 116 de examen (último día excluido). FirstOrder logra MAE 3.957 frente a 4.052 de repetir la semana anterior. Para intervalo nominal 90%, FirstOrder cubre 79.3% (ancho medio 13.92) y la regla semanal 95.7% (ancho 19.09); esta serie no constituye validación ciega independiente ni garantía de cobertura futura. Recurrencia y diagnóstico comprobados localmente; la ejecución guardada confirmó los 389 bordes y las dos bandas nativas.

En el 13 se utilizan componentes nativos de histéresis y calendario para contrastar tres políticas ante dos patrones exógenos de carga, preservando 52.8 unidades aceptadas. En la referencia sintética, calendario nominal/desplazado produce área de pendientes 27.06/60.06 con 12 s de refuerzo; la política reactiva 35.46/35.46 con 9.33/9.33 s. No es una política óptima ni un modelo de contratación. La ejecución guardada confirmó las seis políticas y patrones nativos, integrales y conservación.

En el 14 se compone la estructura del 06 mediante Level, Rate_1, FirstOrder e Integrator. Un planificador externo revisa candidatos después de observaciones sintéticas, con retiro preautorizado y extensión sujeta a valor incremental robusto dentro de la biblioteca. Las referencias reproducen retiro día 21 en Nulo, 35 en Rapido y Lento, 14 en Fuera (mecanismo exógeno ausente). Los netos incrementales a 91 días son −2240, +7627.18, +6845.39 y +1265.19 respectivamente; costos didácticos, medición sin costo por diseño. No es un examen ciego ni valida utilidad en negocios. La ejecución guardada confirmó las 16 trayectorias nativas y las mismas decisiones de revisión en los cuatro mundos.

En el 15 se expone un contrato JSON local de consulta y predicción sobre el modelo del 13. La ejecución guardada en Colab (OMC 1.28.0) confirmó las ocho consultas nativas, tres rechazos, exportación de variables y dos compilaciones (8.10 y 5.67 s en esa sesión).

En el 16 se generan nueve parametrizaciones de histéresis y se selecciona por peor área de pendientes bajo un presupuesto físico de doce segundos de refuerzo. La referencia local selecciona umbrales 1 y 2 (área peor 27.133 en diseño) y utiliza 10.503 y 11.209 segundos en dos patrones de examen separados del diseño. La ejecución guardada confirmó las 32 consultas nativas, la misma política y el mismo cumplimiento en los dos patrones de examen. No es optimización económica ni una prueba ciega independiente.

En el 17 se extraen las estructuras de 15 y 14 al archivo común [`modelica/Buffalo.mo`](modelica/Buffalo.mo), sin cambiar ecuaciones. La ejecución guardada confirmó los dos bancos y ocho trayectorias nativas, con balances de 260 y 152 ecuaciones. Las escalas de cola y clientes permanecen separadas hasta tener evidencia para conectarlas.

En el 18 se usa el mismo paquete para elegir una fuente de observación por pares separables por peso de medición y revisar una duración autorizada. Se probaron localmente 28 trayectorias y cuatro ciclos sintéticos. Retiro días 21, 35, 35 y 14; el mundo intermedio y el choque terminan sin candidato compatible. La ejecución guardada confirmó los bancos de 456 y 608 ecuaciones; 28 trayectorias y cuatro ciclos nativos, con los mismos retiros y saldos. Los costos, instrumentos y reglas son didácticos y no demuestran ventaja económica frente a una regla sencilla.

En 19 y 20 se transfiere la investigación al centro de llamadas Anonymous Bank (Technion, registros reales de 1999). Enero para ajuste, febrero para examen. Se añade [`python/anonymous_bank.py`](python/anonymous_bank.py) para reconstruir colas y ocupación sin conservar identificadores, y [`modelica/ColasObservadas.mo`](modelica/ColasObservadas.mo) para contrastar dos leyes de salida. La copia de Berna contiene un índice de fila no incluido en el encabezado; se corrigió el lector por nombres de columna y se verificaron localmente los ZIP reales: enero 31,599 registros, febrero 33,344, cero filas rechazadas por formato; 912 y 960 intervalos de cinco minutos con balance. En el examen condicional de febrero (SciPy), MAE de cola: saturado 1.059, lineal 1.108, persistencia inicial 1.440 y perfil de enero 1.466. Colab confirmó las 40 trayectorias nativas (dos bancos de 900 ecuaciones) y las mismas métricas. Los autores solicitan reconocimiento y notificación del uso. No inferir disponibilidad de agentes ni rentabilidad de contratar a partir de estos registros.

En 21 se congelan parámetros de enero y se examinan marzo, junio, septiembre y diciembre: 89 días y 178 trayectorias de referencia. MAE lineal 1.351, saturado 1.397, perfil enero 2.039, persistencia 2.258. Saturado gana 43 días, lineal 44, dos empates; diferencia media lineal−saturado −0.047 (intervalo descriptivo de remuestreo −0.136 a +0.043). No hay ventaja general demostrada de saturación. Los modelos reciben entradas contemporáneas observadas.

En 22 se añade [`modelica/CohortesEspera.mo`](modelica/CohortesEspera.mo), con dos flujos competitivos. Enero estima tasas constantes o por edad; cuatro meses posteriores contrastan incidencias a 15–300 s en llamadas con espera positiva. Brier medio multiclase constante 0.517280 vs por edad 0.514496. La pequeña ventaja no resuelve el sesgo temporal: en marzo, a 120 s, la fracción servida observada es 0.364 vs 0.685 estimada por edad. Colab confirmó las 178 trayectorias del 21 y las dos cohortes del 22; resultados equivalentes a las referencias. No se infiere causalidad ni disponibilidad de personal.

En 23 se recupera la entrada a VRU y se descompone el cambio de llamadas colgadas por mañana. Marzo vs enero: +98.366 llamadas/día sin servicio = +16.826 por volumen +81.540 por fracción. El cambio de esa fracción (+17.643 puntos porcentuales) se descompone en +0.368 por mezcla de dos grupos de tipo y +17.274 dentro de grupos. Identidades descriptivas, no efectos causales; septiembre excluye un día sin registros matutinos. La ejecución guardada en Colab confirmó la reconstrucción y descomposiciones; no requiere OMC.

En 24 se reutiliza CohortesEspera sin ecuaciones nuevas; enero estima seis cohortes por edad, cola inicial o tipo. Abril y octubre son meses no usados previamente. Referencia local: Brier abril 0.55309 (edad), 0.45411 (edad+cola), 0.54975 (edad+tipo); octubre 0.43418, 0.40728 y 0.42501. La cola previa mejora en ambos meses; no demuestra causalidad. Colab confirmó las seis cohortes nativas y los mismos resultados.

En 25 se reutilizan cuatro cohortes de Modelica y se añade [un agregador cronológico compartido](python/replay_cohortes.py), sin inyectar la cola observada a las 08:00. El MAE de cola baja de 1.294 a 1.143 en abril y de 0.508 a 0.503 en octubre al pasar de edad sola a contexto reconstruido; el MAE diario de abandonos baja de 35.50 a 22.99 y de 8.72 a 7.37. El contexto observado antes de entrar sigue siendo mejor. Colab confirmó cuatro cohortes nativas (164 ecuaciones) y las mismas métricas. Condicionado a entradas contemporáneas retrospectivamente válidas.

En 26 se selecciona una política de observación (máximo 12 lecturas/día) entre 16 calendarios y umbrales; diseño abril/octubre; examen retrospectivo reservado mayo/noviembre. La política selecciona lectura desde 3 pendientes estimados, pausa mínima 5 minutos. Frente a calendario fijo de 20 minutos, detecta 270/490 puntos congestionados (55.1%) frente a 111/490 (22.7%), con 435 frente a 528 lecturas. Colab confirmó la ejecución nativa, la selección y los mismos resultados. No cambia la operación, no identifica efectos causales, no demuestra ahorro monetario. No es validación prospectiva cronológica.

En 27 se añade [asimilar_cohortes.py](python/asimilar_cohortes.py): corrección informacional del stock esperado, separada de los flujos físicos, con masa futura reescalada y supuesto residual explícito si no hay masa previa. En puntos por minuto, antes de leer, el MAE en abril baja 1.1253 a 1.0809 y en octubre 0.4872 a 0.4764 con ganancia 1 y lectura fija. Control de no anticipación, equivalencia sin lectura, presupuesto y balance del ajuste verificados localmente. Colab confirmó las cuatro cohortes nativas, los controles y resultados.

En 28 se contrastan 17 opciones incluyendo no observar, calendario fijo y 15 políticas reactivas con límite de 12 lecturas/día. Diseño abril/octubre elige de nuevo Q3, pausa 5 minutos, ahora por MAE antes de observar. En mayo/noviembre el MAE es 0.996/1.334, frente a 1.027/1.389 (fija) y 1.055/1.449 (sin lecturas); 439 lecturas frente a 528 de fija. Contra no leer, reduce el error en 40 de 44 días, 2 empates y 2 deterioros. Colab confirmó las cuatro cohortes nativas, controles, política seleccionada y las mismas métricas. Meses conocidos del 26 y reservados para esta selección, no prueba ciega ni cronológica. La ganancia 1 supone observación exacta, no prueba un efecto sobre operación.

En 29 se añade [revisar_cohortes.py](python/revisar_cohortes.py) y se conserva la tabla de enero con cola previa observada. En abril, servicio a 120 s: 42.51% observado frente a 54.59% predicho, con residuo negativo en todos los días con episodios elegibles (17). Octubre: 69.97% vs 68.67%, pero residuos por combinación de hora y cola de −9.5 a +14.2 pp. Observaciones condicionadas a espera positiva; el compensador exposición observada × tasa es diagnóstico, no predicción independiente. No se concluye causalidad. Colab confirmó tres cohortes nativas (123 ecuaciones) y resultados.

En 30 se comparan cuatro alternativas (enero, escala global de dos tasas, recalibración por cola y edad, contexto de hora), con exposición previa equivalente de 3000 segundos-llamada fijada sin ajuste al examen. Brier mayo 0.43304/0.42958/0.42840/0.42852; noviembre 0.43784/0.43672/0.44272/0.44393. Escala mejora 27 de 44 días frente a enero; recalibrado 17 y contexto 18. El contexto horario no mejora frente al recalibrado en ninguno de los meses; la escala es la única alternativa que mejora en ambos agregados. Colab confirmó las 30 cohortes nativas (dos bancos de 615 ecuaciones) y resultados. El examen de incidencias recibe cola observada y no identifica efectos de intervención.

En 31 se traslada la escala del 30 al estimador de cola con y sin lectura reactiva. En mayo el MAE con política pasa de 0.996 a 1.107; en noviembre de 1.334 a 1.321. Sin lecturas, 1.055 a 1.187 y 1.449 a 1.435 respectivamente. En el diagnóstico de mayo a 5 min el error diario de abandonos con clasificación endógena sube 15.00 a 25.32, pero con cola previa observada baja 11.99 a 11.03. No se justifica adoptar una mejora individual sin verificar el sistema completo. Referencias locales con ZIP reales, ejecución nativa pendiente.

En 32 se añade [revision_periodica.py](python/revision_periodica.py). Mismo estimador y política de lectura; comparación de enero fijo, mes anterior fijo, revisión cada cinco días registrados y revisión cuando razón de factores sale de [0.8,1.25] con al menos 30 eventos por tipo en bloque anterior. En mayo MAE 0.996/1.107/1.061/1.057; noviembre 1.334/1.321/1.251/1.246. Por evidencia hace 5 revisiones frente a 8 (sin contar ajuste inicial), mejora solo 18/44 días frente a enero, aunque baja ligeramente el MAE agregado. No demuestra una política de revisión universal. Archivo completo de eventos necesario y no costeado. Controles de no anticipación, cobertura, presupuesto y balances locales aprobados; ejecución nativa pendiente.

## Siguiente etapa

Tras confirmar 31 y 32, distinguir autorización de proponer una revisión de parámetros y autorización de adoptarla: comparar predicciones en sombra y revisar solo con evidencia suficiente para la variable objetivo. No prolongar ajustes al mismo banco sin contrastes que aporten información. Para evaluar políticas de personal necesitamos disponibilidad e intervenciones observadas. No prolongar el banco con variantes sin una pregunta de investigación. Aprovechar las bibliotecas existentes antes de implementar otras. Integrar datos observados con semántica explícita; desarrollar composición y calibración sobre casos controlados y contrastes adecuados. No confundir reproducción de registros con validación causal ni datos sintéticos con observaciones. Mantener OpenModelica y SystemDynamics como candidatos a infraestructura central, sin asumir que sustituyan a la investigación ni a la inferencia.

Por ahora no se activa CI; la instalación y la ejecución nativa siguen en Colab. Después de verificar los nuevos ejercicios convendrá extraer los paquetes y automatizar pruebas.

## Referencias

- Schaffernicht, M. (2009). [Indagación de situaciones dinámicas mediante la dinámica de sistemas. Tomo I: Fundamentos](https://drive.google.com/file/d/1hPBUHrgI5vc1JqYC446y9ZEZNDYq0v4t/view). Editorial Universidad de Talca.

- [Qualitative Reasoning with Modelica Models](https://doi.org/10.1609/AAAI.V28I1.8876), Klenk, de Kleer, Bobrow y Janssen (2014).
- [Making Modelica Applicable for Formal Methods](https://doi.org/10.3384/ecp14096205), Klenk et al. (2014).
- [Laboratorio matemático de Buffalo](https://github.com/yudocyudoc/mathematical-foundations/tree/experimentos/buffalo-math-colab/buffalo-colab).

- [Moléculas originales de IGC](https://github.com/yudocyudoc/IGC/tree/main/src/modelica) y [SystemDynamics 2.1.2](https://build.openmodelica.org/Documentation/SystemDynamics.html).
- Isaienkov, Y. [Coffee Sales](https://www.kaggle.com/datasets/ihelon/coffee-sales); [copia pública](https://huggingface.co/datasets/tablegpt/CoffeeSales).

- [Copia de CoffeeSales usada en 10](https://github.com/rwahito/Coffee-Shop-Sales-2024-2025/blob/main/Coffee%20Sales.csv), blob Git `5bd821d8605dce481bf54c5f5595225b5779b863` (agregado diario incluido en el cuaderno).
- Guedj, I. y Mandelbaum, A. (2000). [Anonymous Bank Call-Center Data: documentación](https://serveng.technion.ac.il/files/Homeworks/callcenterdata/documentation.pdf) y [descargas mensuales](https://serveng.technion.ac.il/homeworks/call-center-data/).
