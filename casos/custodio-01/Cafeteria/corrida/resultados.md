# Lo que mide OpenModelica en los registros

Café pedido más lo que había al cerrar: 25.806 a 26.263 kg. Más lo que había al abrir: 26.411 a 29.687 kg.
Punto de la leche según enero: de -3.33333 a 3.33333e+09 L. Punto de la avena: de -3.33333 a 3.33333e+09 L.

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
| pide según lo que hay al cerrar | 0 | 9 | 8 | 2 | 11.4227 | 6417.83 |
| pide según lo que hay al cerrar | 10 | 6 | 7 | 3 | 12.4837 | 6513.75 |
| pide según lo que hay al cerrar | 20 | 6 | 10 | 2 | 13.4094 | 6918.28 |
| pide según lo que hay al cerrar | 30 | 5 | 10 | 3 | 14.0466 | 7090.28 |
| pide según lo que hay al cerrar | 40 | 3 | 8 | 4 | 15.0061 | 7200.69 |
| pide según lo que hay al cerrar | -3.23333 | 25 | 11 | 0 | 0 | 3891.81 |
| pide según lo que hay al cerrar | 1.66667e+09 | 0 | 7 | 2 | 15.9214 | 7634.98 |
| pide según lo que hay al cerrar | 3.33333e+09 | 0 | 7 | 2 | 15.9214 | 7634.98 |
| pide según lo que hay al cerrar | 65 | 2 | 6 | 6 | 15.8062 | 7398.74 |
| pide según lo que había al abrir | -3.23333 | 25 | 19 | 0 | 0 | 3689.85 |
| pide según lo que había al abrir | 3.33333e+09 | 1 | 10 | 10 | 11.7643 | 5844.12 |
| pide según lo que había al abrir | 65 | 4 | 13 | 7 | 11.8841 | 5951.69 |
| pide cada 3 días | 50 | 9 | 10 | 1 | 11.4231 | 6679.93 |

# Reglas de pedido con la gente de 2024

| Regla | Venta, MXN por día | Leche comprada, L por día | Leche perdida, L por día | Sin leche, % del tiempo | Sin avena | Sin café |
| --- | --- | --- | --- | --- | --- | --- |
| la original | 8416.37 | 41.5219 | 27.585 | 0.273224 | 0.119641 | 0 |
| todo al 30 % | 7612.13 | 15.9489 | 3.54185 | 0.284377 | 6.2074 | 9.54637 |
| todo al 40 % | 8158.53 | 19.4672 | 6.02242 | 0.273224 | 1.41288 | 2.77043 |
| todo al 50 % | 8365.73 | 23.1788 | 9.33036 | 0.273224 | 0.682289 | 0.425504 |
| solo leche y avena al 30 % | 8315.24 | 16.417 | 2.49216 | 0.273224 | 8.41368 | 0 |
| cada noche, sin contar lo que caduca: 28 L de leche y 8 de avena | 8400.3 | 15.3673 | 1.45914 | 0.285501 | 1.14963 | 0 |
