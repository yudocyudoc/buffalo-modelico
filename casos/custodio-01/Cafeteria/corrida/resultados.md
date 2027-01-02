# Lo que mide OpenModelica en los registros

Café pedido más lo que había al cerrar: 25.806 a 26.263 kg. Más lo que había al abrir: 26.411 a 29.687 kg.
Punto de la leche según enero: de 48.3333 a 55 L. Punto de la avena: de 8.33333 a 10 L.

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
| pide según lo que hay al cerrar | 0 | 9 | 12 | 2 | 11.4227 | 6245.11 |
| pide según lo que hay al cerrar | 10 | 6 | 13 | 2 | 12.4837 | 6283.28 |
| pide según lo que hay al cerrar | 20 | 6 | 13 | 2 | 13.4002 | 6638.39 |
| pide según lo que hay al cerrar | 30 | 6 | 13 | 2 | 13.4002 | 6638.39 |
| pide según lo que hay al cerrar | 40 | 3 | 12 | 5 | 14.2158 | 6735.12 |
| pide según lo que hay al cerrar | 48.4333 | 1 | 13 | 4 | 15.6515 | 7197.81 |
| pide según lo que hay al cerrar | 51.6667 | 1 | 13 | 4 | 15.6515 | 7197.81 |
| pide según lo que hay al cerrar | 54.9 | 0 | 12 | 4 | 15.8206 | 7352.25 |
| pide según lo que hay al cerrar | 65 | 0 | 12 | 4 | 15.8224 | 7352.25 |
| pide según lo que había al abrir | 48.4333 | 8 | 16 | 5 | 11.4231 | 5517.56 |
| pide según lo que había al abrir | 54.9 | 6 | 16 | 8 | 11.2852 | 5673.99 |
| pide según lo que había al abrir | 65 | 5 | 15 | 7 | 11.919 | 5756.45 |
| pide cada 3 días | 50 | 9 | 14 | 1 | 11.4231 | 6493.42 |

# Reglas de pedido con la gente de 2024

| Regla | Venta, MXN por día | Leche comprada, L por día | Leche perdida, L por día | Sin leche, % del tiempo | Sin avena | Sin café |
| --- | --- | --- | --- | --- | --- | --- |
| la original | 6513.77 | 36.6667 | 27.585 | 33.3333 | 49.7268 | 0 |
| todo al 30 % | 7429.83 | 15.4112 | 3.07004 | 1.83597 | 31.1264 | 7.82699 |
| todo al 40 % | 7831.86 | 18.5819 | 5.52853 | 4.09836 | 27.2498 | 1.77023 |
| todo al 50 % | 7884.92 | 21.762 | 8.84339 | 7.37705 | 24.0758 | 0.123994 |
| solo leche y avena al 30 % | 8069.42 | 16.0869 | 2.32091 | 1.01249 | 30.9214 | 0 |
| cada noche, sin contar lo que caduca: 28 L de leche y 8 de avena | 8400.3 | 15.3673 | 1.45914 | 0.285501 | 1.14963 | 0 |
