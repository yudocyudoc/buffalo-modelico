# Campaña 01 · Primer hito: evidencia y balance de pan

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
