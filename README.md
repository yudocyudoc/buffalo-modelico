# Buffalo-Modelico

Laboratorio independiente de investigación con Modelica y OpenModelica. Exploramos primero en Google Colab; después trasladaremos las pruebas útiles a un entorno reproducible en GitHub.

No es una migración de Buffalo ni una nueva arquitectura. Buscamos reutilizar herramientas científicas existentes y comprobar sus posibilidades y límites con experimentos mínimos.

## Cuadernos

| Cuaderno | Ejecutar | Pregunta |
|---|---|---|
| 01 · Razonamiento cualitativo | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/01_razonamiento_cualitativo.ipynb) | ¿Qué estados se pueden descartar sin cuantificar parámetros? |
| 02 · Cafetería mínima: conceptualización | [Abrir en Colab](https://colab.research.google.com/github/yudocyudoc/buffalo-modelico/blob/main/notebooks/02_cafeteria_conceptualizacion.ipynb) | ¿Qué puede inferirse de la estructura causal antes de asignar parámetros? |

Usar runtime CPU y ejecutar las celdas en orden. La instalación de OpenModelica es opcional (activada por defecto) y puede tardar varios minutos. Las primeras celdas no requieren OpenModelica.

## Resultado inicial

En las ecuaciones 7–9 del artículo de Klenk et al. (2014), 243 combinaciones de signos se reducen a 87 mediante restricciones locales y a 59 al añadir una relación algebraicamente redundante. HiGHS confirma los mismos 59 patrones mediante factibilidad conjunta. Las aserciones algebraicas se verificaron localmente; la ejecución guardada en Colab confirmó también el aplanamiento y la factibilidad con OpenModelica 1.28.0.

No se reproduce el razonador completo del artículo, no se generan trayectorias y no se descubre estructura causal automáticamente.

En el cuaderno 02, los balances permiten 44 patrones base y 229 contrastes instantáneos factibles. Las pruebas de intervención y las cinco alternativas para un mayor crecimiento de pedidos pendientes pasaron localmente, así como la generación de diagramas y la equivalencia algebraica del código Modelica. La comprobación con el compilador queda pendiente en Colab.

## Siguientes experimentos (propuestos)

1. Estructuras alternativas y mecanismos reutilizables.
2. Mediciones que distinguen mecanismos.
3. Dinámica continua y eventos discretos.
4. Intervenciones, realimentación y seguimiento.

No se instala OpenModelica en GitHub ni se activa CI de momento.

## Referencias

- [Qualitative Reasoning with Modelica Models](https://doi.org/10.1609/AAAI.V28I1.8876), Klenk, de Kleer, Bobrow y Janssen (2014).
- [Making Modelica Applicable for Formal Methods](https://doi.org/10.3384/ecp14096205), Klenk et al. (2014).
- [Laboratorio matemático de Buffalo](https://github.com/yudocyudoc/mathematical-foundations/tree/experimentos/buffalo-math-colab/buffalo-colab).
