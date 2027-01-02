# Hito 2 · Resultados de OpenModelica

[Corrida verificada 53286362517](https://github.com/yudocyudoc/buffalo-modelico/actions/runs/53286362517), commit `254d811349ca047a359649a7a74bc5fd97c5632d`. 2 contrastes y 15 sensibilidades terminadas, 3 pruebas de preparación, horizonte completo y stocks no negativos y balance físico comprobado en cada fila. Se conserva la [primera corrida fallida](https://github.com/yudocyudoc/buffalo-modelico/actions/runs/53286115300); se corrigió la actualización en Modelica mediante función explícita de transición desde el estado anterior y el argumento de la verificación, sin modificar datos, tasas, escenarios ni umbrales. No se usó SDSC. El artefacto CI tiene trayectorias, datos y resultado completo; [operativa_resumen.json](operativa_resumen.json) reproduce el resumen del log.

## Contraste retrospectivo (15–28 enero, ajuste 5–14 enero)

| Indicador | Observado | Modelo | Error | Puerta |
|---|---:|---:|---:|---|
| Pan vendido, piezas/día | 11.14 | 10.62 | 0.52 | Pasa (≤2) |
| Grupos sin pago (736 grupos) | 9.24 % | 6.96 % | 2.28 pp | Pasa (≤5 pp) |
| Grupos sin pago, carga 16+ (62 grupos) | 22.58 % | 23.08 % | 0.50 pp | Pasa (≤10 pp) |
| Días sin sobrante real | Sin conteos | — | — | No evaluable |
| Compra de pan | Impuesta como entrada | — | — | No validada |

MAE diario de pan: 1.97 piezas; bebidas 107.21 observadas frente a 101.78 predichas por día. Los dos mecanismos de vida de pan producen las mismas ventas medias en este contraste: no es evidencia para elegir uno. La muestra alta de entrenamiento contiene solo 13 grupos; el tramo 0–6 subestima la proporción (1.79% frente a 7.64%). Los agregados no certifican el comportamiento franja a franja; para la carga punta se trata de correlación descriptiva, no abandono causal. Comparación retrospectiva, no ciega, con recepciones y entradas reales suministradas. No hay validación independiente de pedido/endogeneidad de stock físico. No se modifica el modelo para forzar ajuste.

## Sensibilidad a escenarios (28 días)

Incrementos de entradas y migración al paquete simultáneamente supuestos y no identificados; no son mediciones ni probabilidades. Mismo perfil externo y estado inicial dentro de cada condición. Las diferencias son ingresos brutos frente a A0, sin pauta ni costos; no beneficio.

| Condición | Entradas adicionales | Modelo lineal sin restricciones, ΔR | A1, ΔR | A1+pan, ΔR | Pan solicitado no servido A1 / A1+pan |
|---|---:|---:|---:|---:|---:|
| Nula + cambios de compra | 0 | -783 | -746 | -711 | 1.6 / 0 |
| +10% | 344 | 21,364 | 10,341 | 11,590 | 99 / 28 |
| +25% | 860 | 52,501 | 20,291 | 21,434 | 364 / 287 |
| +10%, pan dura dos días | 344 | 21,364 | 10,997 | 12,061 | 61 / 1.2 |
| +10%, respuesta adicional a carga | 344 | 21,364 | 9,588 | 10,826 | 98 / 27 |

Cantidades fraccionarias son aproximación por intervalos; unidades MXN nominales y piezas. La referencia lineal tiene idénticas composiciones e incremento, pero omite stocks y carga. Para +10% y +25% caso diario de pan, el aumento bruto dinámico A1 equivale a 48.4% y 38.6% de la referencia sin restricciones. El modelo no permite atribuir toda la diferencia al pan: las bebidas también están sujetas a existencias. La diferencia entre A1 y A1+pan a igual afluencia aísla la palanca de compra de pan dentro de esta estructura. En ambos niveles, 25% más pedido no garantiza disponibilidad total. Bajo vida de dos días hay menor falta de pan, sin identificación de qué vida prevalece. No calibrar vida con una diferencia de ventas inexistente en prueba.

## Identidad económica condicional (no decisión)

Sea c_p costo MXN/pieza, c_c costo MXN/kg de café, c_l y c_a MXN/L de leche y avena, B pauta y O los demás costos variables e implementación incrementales (no incluidos en compras modeladas). Con stock inicial común y valoración del stock final útil al costo de adquisición, la identidad es ΔJ = ΔR − ∑c(Δcompras − Δstock) − B − O. No restar de nuevo merma ni usar margen histórico sobre precios descontados. No dar por cero O. En el caso medio A1:

    ΔJ = 10,341.40 – 2.45031 c_c – 9.43018 c_l – 0.82539 c_a – B – O

Aquí el pan adicional vendido sale del stock que en A0 se desecha; no aumenta la compra ni varía el stock final útil bajo la vida de un día. En ese mismo escenario, comparar A1+pan con A1 da +1,248.34 MXN de ingreso y +104.17 piezas recibidas; stock final y compras de bebidas iguales. El punto de equilibrio parcial de la palanca de pan es 11.98 MXN por pieza adicional si los otros costos incrementales y diferencias de pauta son cero. No es un costo real ni recomendación: es una frontera condicional. En el caso bajo (sin más visitas) es 0.33 MXN/pieza, mostrando por qué no basta con haber generado más ventas del paquete.

No existe todavía evaluación de utilidad neta, ni pesos defendibles, ni P0 terminado. Las cifras sirven como insumos de su adaptador y no como salida de `decidir.py`. La acción publicitaria no se ha realizado y el aumento de afluencia no se ha estimado. Para cerrar de forma útil: obtener costos/presupuesto del dueño, verificar ejecución de campaña/comparador con custodio, revisar mecanismos por Claudio, y calcular fronteras con Neon sin modificar el núcleo. Si no hay acceso o costos, preservar estas conclusiones condicionales. No abrir una investigación sobre la causa de caída de visitantes.

**Nota de revisión:** los resultados anteriores corresponden a la corrida original. Una descomposición porcentual del diferencial lineal-dinámico basada en extrapolar el ingreso marginal del pan no demuestra una atribución causal (incluido el 84 % aproximado discutido en revisión). La extensión de Operativa incorpora contadores directos y sensibilidad de rechazo del paquete; estos son indicadores físicos, no una atribución exacta del diferencial monetario.
