# Campaña 01 · Expediente completo para revisión independiente

**Estado: primer ejercicio reproducible, revisado independientemente; no concluyente para decidir.** Véase [revisión de Claudio y respuesta](RESPUESTA_REVISION_CLAUDIO.md). La clasificación original no es robusta a las nuevas sensibilidades de inventario inicial; no usar como recomendación. Cafetería sintética, 28 días, promoción de americano y pan al 30 % de descuento. No se ejecutó una campaña en SDSC ni se gastaron avances.

## Ruta de revisión (Claudio)

| Etapa | Documentación y artefactos |
|---|---|
| 1. Planteamiento y reglas | [Planteamiento experimental v0.3](docs/Buffalo_01_Planteamiento_experimental_v0.3.md) · [Protocolo datos/API v0.3](docs/Buffalo_02_Protocolo_datos_API_v0.3.md) · [OpenModelica y contrato v0.3](docs/Buffalo_03_OpenModelica_contrato_matematico_v0.3.md) |
| 2. Investigación y evidencia | [Evidencia comercial](docs/EVIDENCIA_COMERCIAL.md) · [Investigación SD y Shell](docs/deep-research-report_sd_shell.md) · [registros autorizados](../../evidencia/) · [resumen de evidencia](evidencia_resumen.json) |
| 3. Modelo y contraste | [modelo operativo](modelos/Operativa.mo) · [especificación](OPERATIVA.md) · [resultados originales](RESULTADOS_OPERATIVA.md) · [pruebas](pruebas/) |
| 4. Revisión y entrega física | [Revisión de Neon y correcciones](REVISION_NEON.md) · [resultados verificados](revision_neon_resumen.json) · [exportación](exportar_operativa.py) · [CI 53289103243](https://github.com/yudocyudoc/buffalo-modelico/actions/runs/53289103243) |
| 5. Contrato matemático | [Adaptador P0 e informe](https://github.com/yudocyudoc/buffalo-lab/blob/f8afcb6f2ded9db407c9affb1c975b0a688971e3/docs/ADAPTADOR_P0_CAMPANA.md) · [código del adaptador](https://github.com/yudocyudoc/buffalo-lab/tree/f8afcb6f2ded9db407c9affb1c975b0a688971e3/prototipos/transferencia_campana) · [núcleo v1.2 intacto](https://github.com/yudocyudoc/buffalo-lab/blob/f8afcb6f2ded9db407c9affb1c975b0a688971e3/prototipos/contratacion/decidir.py) |
| 6. Ejecución final y comparación | [Experimento del dueño sintético: J, G, D, delta y argmax J](https://github.com/yudocyudoc/buffalo-lab/blob/f8afcb6f2ded9db407c9affb1c975b0a688971e3/docs/EXPERIMENTO_DUENO_SINTETICO_CAMPANA.md) · [prueba reproducible](https://github.com/yudocyudoc/buffalo-lab/blob/f8afcb6f2ded9db407c9affb1c975b0a688971e3/tests/test_transferencia_campana.py) |
| 7. Descubrimiento y reducción | [Método y resultados: 6 → 3 patrones → 4 clases](DESCUBRIMIENTO_ESCENARIOS.md) · [script](descubrir_escenarios.py) · [resultado completo](resultado_descubrimiento.json) |
| 8. Producto final | [Informe de escenarios para el dueño, edición 2](INFORME_ESCENARIOS_DUENO.md) |

### Reproducción y archivos originales

- Modelo y workflow congelados en [a722e831](https://github.com/yudocyudoc/buffalo-modelico/tree/a722e8315461d80634752ae6d96cdeb5026f27c2/casos/custodio-01/Cafeteria/campana), [workflow de GitHub Actions](https://github.com/yudocyudoc/buffalo-modelico/blob/a722e8315461d80634752ae6d96cdeb5026f27c2/.github/workflows/campana.yml). Se preserva el modelo de referencia previo.
- [Artefacto físico completo](https://github.com/yudocyudoc/buffalo-modelico/actions/runs/53289103243/artifacts/18462890271) y [artefacto de intercambio P0: escenarios.csv, trayectorias.csv, economia.json](https://github.com/yudocyudoc/buffalo-modelico/actions/runs/53289103243/artifacts/18461763148). 1,412,250 filas de trayectoria. **Los artefactos de Actions expiran el 2 de abril de 2027**; no son archivos permanentes del árbol Git. La corrida se puede repetir desde el commit y workflow fijados; la versión completa original está identificada por SHA-256.
- [Snapshot permanente del contrato y procedencia](https://github.com/yudocyudoc/buffalo-lab/tree/f8afcb6f2ded9db407c9affb1c975b0a688971e3/prototipos/transferencia_campana/datos_hito2) incluye CSV de escenarios, economía, bordes exactos de las trayectorias t=0 y t=28, resúmenes y [huellas SHA-256](https://github.com/yudocyudoc/buffalo-lab/blob/f8afcb6f2ded9db407c9affb1c975b0a688971e3/prototipos/transferencia_campana/datos_hito2/origen.json).
- En `buffalo-lab`, commit `f8afcb6f2ded9db407c9affb1c975b0a688971e3`, ejecutar `python -m unittest -v tests.test_transferencia_campana`. La prueba del dueño sintético verifica la tabla final sin necesitar la trayectoria completa. Para repetir la validación de la serie completa, descargar el artefacto indicado y ejecutar `python -m prototipos.transferencia_campana.evaluar_p0 --trayectorias /ruta/trayectorias.csv --serie-completa`.

### Resultado que debe revisarse

Separar la corrección física y contable de la identificación causal de la respuesta comercial. El contrato v1.2 se ejecutó con costos hipotéticos y W=[1] en cada realización: el riesgo no agregó discriminación frente a argmax J con materialidad y admisibilidad. No inventar probabilidades para obtener un resultado favorable. El descubrimiento finito conserva seis miembros en cuatro clases bajo los criterios de A1 y economía de ambas políticas; si se exige la secuencia exacta de ambas campañas, cinco. El informe para el dueño presenta escenarios condicionales y no afirma rentabilidad real. No hay ampliación propuesta de la investigación previa a la revisión.

---

## Archivo del primer hito: evidencia y balance de pan

Pregunta: ¿qué consecuencias tendría una campaña de 28 días con café y pan al 30 % de descuento? Alternativas A0, A1, A1+pan. Especificaciones v0.3 en [docs/](docs/). Rama de partida `custodio-01-sin-leche`, commit `30f1bb600a75a938b712beaa156a894ae8181fe4`. No se cambia el modelo anterior ni se usa la API; únicamente registros autorizados ya publicados.

## Hallazgos reproducidos desde los registros

| Periodo | Días | Compras | Venta registrada | Merma registrada | Diferencia |
|---|---:|---:|---:|---:|---:|
| 2024 | 366 | 5655 | 4083 | 1348 | 224 |
| 5–30 enero 2025 | 26 | 385 | 277 | 70 | 38 |

En 2024 hubo 151 días sin merma registrada, pero solo 110 con compras iguales a ventas (sin merma ese día). Hay 44 días con diferencia positiva, ningún conteo de stock de pan y ninguna diferencia negativa diaria. En enero bajo la nueva política, 12 días sin merma registrada, 6 con compras iguales a ventas y 6 con diferencia positiva. Los 3.7 panes/día históricos son merma registrada, no un stock remanente disponible. El balance no permite identificar si la diferencia es venta no registrada, merma no registrada, consumo distinto o existencias que pasan al día siguiente. No ajustar una merma ficticia para cerrar el balance.

`muestra_surtido`: 10 de 1304 grupos muestreados tuvieron pan señalado como agotado, en 2 días; 8 de 1073 desde el 5 de enero, en un día. Todos los grupos con pan agotado tuvieron algún pago observado; no sabemos qué hubieran comprado con pan disponible. Esto sí acredita eventos de disponibilidad restringida en la muestra, pero no su duración ni frecuencia poblacional. El denominador incluye grupos que no solicitaron pan.

### Promoción y composición

Se reproducen 3197 folios con bebida y pan en 2024 (8.735/día), pero el importe medio del folio completo es 128.64 MXN y de sus líneas bebida+pan 119.68 MXN. No se pudo reproducir el supuesto 85 MXN/folio ni, por tanto, el descuento diario de 223 MXN sin especificar el algoritmo de empaquetado. No se trasladan mecánicamente a la campaña. Para la oferta provisional **un americano + un pan dulce** se verifican los precios 50 y 30 (paquete 56); en enero 5–30 hay 82 pares elegibles preexistentes (3.15/día) y 233 folios que contienen únicamente americano (8.96/día). Si los 82 pares se desplazaran al paquete, con igual costo físico, perderían 24 MXN cada uno, unos 75.7 MXN/día. No toda compra de paquete es una visita nueva. El POS no distingue canal presencial; estos conteos no son entradas.

### Grupos sin pago observado

| Personas entrando por media hora | Grupos muestreados | Sin pago | Proporción |
|---|---:|---:|---:|
| 0–6 | 619 | 51 | 8.2 % |
| 7–10 | 433 | 36 | 8.3 % |
| 11–15 | 313 | 41 | 13.1 % |
| 16+ | 96 | 23 | 24.0 % |

Emparejamiento por fecha y media hora del reloj, no por individuo. El encargado dice que nunca contó el abandono. El canal `muestra` no identifica causa ni espera de quienes no compran. No cargar esta tabla como relación causal de abandono.

## Primer modelo

`modelos/BalancePan.mo`: integra tres tasas registradas y el saldo contable no explicado, desde el primer día conocido. El tiempo de simulación se expresa numéricamente en días; las cantidades son piezas. No es aún un modelo predictivo de existencias, ni un stock físico identificado. Se usa una tasa constante por día únicamente para reconstruir el balance en los cierres; no para inferir horas de recepción y agotamiento. Por separado se conserva el modelo de café, leche y avena anterior. La comprobación de OpenModelica compara 396 cortes contra los acumulados calculados de los registros sin confundir reconciliación con validación de un mecanismo.

## Reproducción

Desde esta carpeta:

```sh
python -m unittest discover -s pruebas -v
python preparar.py
omc balance.mos
mv balance_pan_res.csv salida/
python verificar_balance.py salida
```

Las primeras dos tareas usan Python para preparación y controles de evidencia, no para simular la campaña. GitHub Actions ejecuta OpenModelica en un runner independiente. Los costos, presupuesto y pérdida tolerable aún no están disponibles (la entrevista no los proporciona); falta verificar la capacidad de campaña y comparador con el custodio. No se ejecutaron avances ni se tocó el contrato v1.2. Siguiente hito: analizar temporalidad de ventas y faltantes observados y construir un stock físico mínimo con hipótesis de recepción, vida y salidas no registradas explícitas; no exigir identificación del mecanismo si las observaciones no la permiten.

## Resultado de la primera ejecución

[GitHub Actions 53283709315](https://github.com/yudocyudoc/buffalo-modelico/actions/runs/53283709315), commit `d2d0a933166dfa928185df4bbf8b3f6c807cd943`: 2 pruebas de preparación superadas; OpenModelica compiló y simuló BalancePan; los 396 cierres se reconciliaron con tolerancia 0.001 piezas. Total hasta 30 enero: 6096 recibidas, 4405 vendidas, 1427 de merma registrada, 264 de saldo no identificado. Es una comprobación contable; no prueba que 264 piezas estén físicamente almacenadas. El flujo de trabajo conserva el CSV de simulación como artefacto.

Primera búsqueda de campo comercial: [evidencia comercial preliminar](docs/EVIDENCIA_COMERCIAL.md). No se impone una elasticidad de afluencia.

## Segundo hito

[Modelo operativo y resultados](RESULTADOS_OPERATIVA.md): contraste temporal, 15 escenarios condicionales y diferencia contra la referencia lineal.
