# Lo que mide OpenModelica en los registros

Café pedido más lo que había al cerrar: 25.806 a 26.263 kg. Más lo que había al abrir: 26.411 a 29.687 kg.
Punto de la leche según enero: de 48.3333 a 55 L. Punto de la avena: de 8.33333 a 10 L.

# Julio a diciembre de 2024

| Mecanismo | Leche, noches que coinciden | Avena | Leche comprada, L por día | Leche perdida | Pedidos de café | Café, se aparta kg | Venta, MXN por día | Venta diaria, se aparta % |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Registros |  |  | 36.4674 | 28.0206 | 21 |  | 6113.85 | 29.7942 si gastaran siempre igual |
| pide según lo que hay al cerrar | 175 de 175 | 177 de 177 | 36.4674 | 28.7476 | 20 | 5.46078 | 5965.38 | 5.92968 |
| pide según lo que había al abrir | 175 de 175 | 177 de 177 | 36.4674 | 28.7476 | 20 | 5.41936 | 5965.38 | 5.92968 |
| pide cada 3 días | 175 de 175 | 177 de 177 | 36.4674 | 28.7476 | 20 | 5.46078 | 5965.38 | 5.92968 |
| la leche se pierde de a poco | 117 de 175 | 177 de 177 | 24.0504 | 11.5595 | 25 | 5.355 | 7323.43 | 25.7683 |

# 5 al 30 de enero de 2025, con punto y tope al 30 %

| Mecanismo | Punto de la leche, L | Noches sin leche | Noches sin avena | Noches sin café | Leche comprada, L por día | Venta, MXN por día |
| --- | --- | --- | --- | --- | --- | --- |
| Registros |  | 0 de 25 | 12 de 26 | 2 de 26 | 16.0288 | 7476.62 |
| pide según lo que hay al cerrar | 0 | 9 | 12 | 3 | 11.4227 | 6259.43 |
| pide según lo que hay al cerrar | 10 | 7 | 13 | 2 | 12.4789 | 6442.51 |
| pide según lo que hay al cerrar | 20 | 5 | 13 | 4 | 13.0885 | 6673.02 |
| pide según lo que hay al cerrar | 30 | 5 | 13 | 3 | 14.0967 | 6846.47 |
| pide según lo que hay al cerrar | 40 | 4 | 14 | 4 | 14.4774 | 7005.43 |
| pide según lo que hay al cerrar | 48.4333 | 1 | 12 | 6 | 15.7946 | 7234.21 |
| pide según lo que hay al cerrar | 51.6667 | 1 | 12 | 6 | 15.7946 | 7234.21 |
| pide según lo que hay al cerrar | 54.9 | 0 | 12 | 4 | 16.299 | 7477.13 |
| pide según lo que hay al cerrar | 65 | 1 | 12 | 4 | 15.8813 | 7435.37 |
| pide según lo que había al abrir | 48.4333 | 8 | 16 | 7 | 11.4231 | 5637.8 |
| pide según lo que había al abrir | 54.9 | 6 | 16 | 6 | 11.8179 | 5431.19 |
| pide según lo que había al abrir | 65 | 5 | 15 | 8 | 11.4969 | 5635.92 |
| pide cada 3 días | 50 | 9 | 14 | 1 | 11.4231 | 6489.16 |

# Reglas de pedido con la gente de 2024

| Regla | Venta, MXN por día | Leche comprada, L por día | Leche perdida, L por día | Sin leche, % del tiempo | Sin avena | Sin café |
| --- | --- | --- | --- | --- | --- | --- |
| la original | 6513.77 | 36.6667 | 27.585 | 33.3333 | 49.7268 | 0 |
| todo al 30 % | 7417.4 | 15.4371 | 3.11487 | 2.17906 | 30.3168 | 7.80297 |
| todo al 40 % | 7826.45 | 18.5209 | 5.52598 | 3.91538 | 25.6626 | 2.30638 |
| todo al 50 % | 7877.19 | 21.7733 | 8.87512 | 7.10383 | 23.4345 | 0.411138 |
| solo leche y avena al 30 % | 8069.42 | 16.0869 | 2.32091 | 1.01249 | 30.9214 | 0 |
| cada noche, sin contar lo que caduca: 28 L de leche y 8 de avena | 8400.3 | 15.3673 | 1.45914 | 0.285501 | 1.14963 | 0 |
