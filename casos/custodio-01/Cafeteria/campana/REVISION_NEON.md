# Revisión del modelo operativo — corrida verificada

[CI 53289103243](https://github.com/yudocyudoc/buffalo-modelico/actions/runs/53289103243), commit `a722e8315461d80634752ae6d96cdeb5026f27c2`. 23 corridas, 3 pruebas de preparación, balance físico y no negatividad en todos los pasos, igualdad de 49 estados para la tripleta nula, exportación terminada. Sin avances SDSC.

## Respuesta a +10 % de entradas (344 personas adicionales en 28 días)

| Política | Respaldo de visitante nuevo | Δ ingreso MXN | Δ bebidas no atendidas | Δ por falta de café | Paquetes rechazados por pan |
|---|---|---:|---:|---:|---:|
| A1 | Sí | 10,341.40 | 152.54 | 142.49 | 0 |
| A1+pan | Sí | 11,589.74 | 152.54 | 142.49 | 0 |
| A1 | No | 10,087.15 | 158.34 | 138.23 | 9.57 |
| A1+pan | No | 11,526.56 | 154.06 | 140.96 | 2.74 |

Diferencias frente a su A0 emparejado. Las cantidades fraccionarias son esperanzas de flujo del modelo, no personas observadas. Se obtiene una señal física clara: la falta de café explica 142.49 de los 152.54 faltantes incrementales de bebida en MedioA1 bajo el orden de asignación especificado. No implica que explique el 93.4 % del diferencial de ingresos. El cálculo de contribución y las fronteras económicas definitivas corresponden al contrato de Neon. La variante sin respaldo reduce el ingreso de A1 en 254.24 MXN; el ingreso adicional de A1+pan frente a A1 pasa de 1,248.34 a 1,439.41 MXN. No equivale a utilidad. Se mantienen los umbrales y resultados de validación histórica; la disponibilidad física de pan sigue no evaluable, la sensibilidad de carga no es una dinámica de colas.

## Entrega
[Artefacto campana-contrato](https://github.com/yudocyudoc/buffalo-modelico/actions/runs/53289103243/artifacts/18461763148): escenarios.csv, trayectorias.csv, economia.json. [Artefacto completo](https://github.com/yudocyudoc/buffalo-modelico/actions/runs/53289103243/artifacts/18462890271). Son reproducibles con el workflow; artefactos temporales de CI. [Resumen de resultados](revision_neon_resumen.json) extraído del log. El adaptador no se ha implementado aquí. Neon debe evaluar P0 y el bloqueo económico sin inventar costos o pesos.
