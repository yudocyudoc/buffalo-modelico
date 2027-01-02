# Lo que mide OpenModelica en los registros

Café pedido más lo que había al cerrar: 25.806 a 26.263 kg. Más lo que había al abrir: 26.411 a 29.687 kg.
Punto de la leche según enero: de 50.5 a 55 L. Punto de la avena: de 12.6667 a 10 L.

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
| pide según lo que hay al cerrar | 0 | 9 | 11 | 3 | 11.4227 | 6246.82 |
| pide según lo que hay al cerrar | 10 | 7 | 12 | 2 | 12.4789 | 6456.85 |
| pide según lo que hay al cerrar | 20 | 6 | 12 | 2 | 13.393 | 6771.53 |
| pide según lo que hay al cerrar | 30 | 5 | 11 | 3 | 14.0308 | 6825.24 |
| pide según lo que hay al cerrar | 40 | 3 | 12 | 4 | 14.9069 | 7020.51 |
| pide según lo que hay al cerrar | 50.6 | 1 | 13 | 4 | 15.3293 | 7312.69 |
| pide según lo que hay al cerrar | 52.75 | 1 | 13 | 4 | 15.5879 | 7312.69 |
| pide según lo que hay al cerrar | 54.9 | 0 | 12 | 5 | 15.8066 | 7348.52 |
| pide según lo que hay al cerrar | 65 | 0 | 12 | 5 | 15.7999 | 7348.52 |
| pide según lo que había al abrir | 50.6 | 8 | 17 | 7 | 11.4231 | 5721.94 |
| pide según lo que había al abrir | 54.9 | 6 | 15 | 6 | 11.7784 | 5506.99 |
| pide según lo que había al abrir | 65 | 5 | 13 | 8 | 11.4969 | 5737.59 |
| pide cada 3 días | 50 | 9 | 12 | 1 | 11.4231 | 6484.74 |

# Reglas de pedido con la gente de 2024

| Regla | Venta, MXN por día | Leche comprada, L por día | Leche perdida, L por día | Sin leche, % del tiempo | Sin avena | Sin café |
| --- | --- | --- | --- | --- | --- | --- |
| la original | 6711.58 | 36.6667 | 27.585 | 33.3333 | 26.5027 | 0 |
| todo al 30 % | 7423.29 | 15.4546 | 3.19139 | 2.04079 | 26.427 | 8.60745 |
| todo al 40 % | 7877.81 | 18.5838 | 5.54362 | 3.64197 | 20.243 | 2.30253 |
| todo al 50 % | 7972.28 | 21.7615 | 8.89091 | 7.37705 | 11.7023 | 0.254521 |
| solo leche y avena al 30 % | 8105.16 | 16.1004 | 2.31078 | 1.01118 | 27.0706 | 0 |
| cada noche, sin contar lo que caduca: 28 L de leche y 8 de avena | 8400.3 | 15.3673 | 1.45914 | 0.285501 | 1.14963 | 0 |
