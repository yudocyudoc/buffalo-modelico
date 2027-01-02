# Lo que mide OpenModelica en los registros

Café pedido más lo que había al cerrar: nan a nan kg. Más lo que había al abrir: nan a nan kg.
Punto de la leche según enero: de nan a nan L. Punto de la avena: de nan a nan L.

# Julio a diciembre de 2024

| Mecanismo | Leche, noches que coinciden | Avena | Leche comprada, L por día | Leche perdida | Pedidos de café | Café, se aparta kg | Venta, MXN por día | Venta diaria, se aparta % |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Registros |  |  | 36.4674 | 28.0206 | 21 |  | 6113.85 | 29.7942 si gastaran siempre igual |
| pide según lo que hay al cerrar | 175 de 175 | 177 de 177 | 36.4674 | 28.7476 | 21 | 2.83573 | 5965.38 | 5.92968 |
| pide según lo que había al abrir | 175 de 175 | 177 de 177 | 36.4674 | 28.7476 | 21 | 3.82798 | 5965.38 | 5.92968 |
| pide cada 3 días | 175 de 175 | 177 de 177 | 36.4674 | 28.7476 | 21 | 2.83573 | 5965.38 | 5.92968 |
| la leche se pierde de a poco | 117 de 175 | 177 de 177 | 24.0504 | 11.5595 | 25 | 5.10991 | 7323.43 | 25.7683 |

# 5 al 30 de enero de 2025, con punto y tope al 30 %

| Mecanismo | Punto de la leche, L | Noches sin leche | Noches sin avena | Noches sin café | Leche comprada, L por día | Venta, MXN por día |
| --- | --- | --- | --- | --- | --- | --- |
| Registros |  | 0 de 25 | 12 de 26 | 2 de 26 | 16.0288 | 7476.62 |
| pide según lo que hay al cerrar | 0 | 8 | 26 | 4 | 11.4231 | 5749.49 |
| pide según lo que hay al cerrar | 10 | 7 | 26 | 2 | 12.4789 | 5928.53 |
| pide según lo que hay al cerrar | 20 | 6 | 26 | 2 | 13.379 | 6346.04 |
| pide según lo que hay al cerrar | 30 | 6 | 26 | 2 | 13.379 | 6346.04 |
| pide según lo que hay al cerrar | 40 | 2 | 26 | 4 | 14.7684 | 6657.38 |
| pide según lo que hay al cerrar | nan | 25 | 26 | 0 | 0 | 3106.12 |
| pide según lo que hay al cerrar | nan | 25 | 26 | 0 | 0 | 3106.12 |
| pide según lo que hay al cerrar | nan | 25 | 26 | 0 | 0 | 3106.12 |
| pide según lo que hay al cerrar | 65 | 2 | 26 | 2 | 15.3693 | 6650.66 |
| pide según lo que había al abrir | nan | 25 | 26 | 0 | 0 | 3106.12 |
| pide según lo que había al abrir | nan | 25 | 26 | 0 | 0 | 3106.12 |
| pide según lo que había al abrir | 65 | 3 | 26 | 10 | 11.7993 | 5903.65 |
| pide cada 3 días | 50 | 8 | 26 | 4 | 11.4231 | 5749.49 |

# Reglas de pedido con la gente de 2024

| Regla | Venta, MXN por día | Leche comprada, L por día | Leche perdida, L por día | Sin leche, % del tiempo | Sin avena | Sin café |
| --- | --- | --- | --- | --- | --- | --- |
| la original | 3295.38 | 0 | 0 | 100 | 99.4536 | 0 |
| todo al 30 % | 3295.38 | 0 | 0 | 100 | 99.4536 | 0 |
| todo al 40 % | 3295.38 | 0 | 0 | 100 | 99.4536 | 0 |
| todo al 50 % | 3295.38 | 0 | 0 | 100 | 99.4536 | 0 |
| solo leche y avena al 30 % | 3295.38 | 0 | 0 | 100 | 99.4536 | 0 |
| cada noche, sin contar lo que caduca: 28 L de leche y 8 de avena | 8400.3 | 15.3673 | 1.45914 | 0.285501 | 1.14963 | 0 |
