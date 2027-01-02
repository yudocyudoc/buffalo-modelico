# Cafeteria · El abasto en niveles y flujos, solo en OpenModelica

Medir, simular, comparar contra los registros y graficar: todo ocurre en OpenModelica. Reemplaza la versión en cuaderno de Python, que se retiró.

## Un insumo

![Diagrama de Insumo en OMEdit](corrida/diagrama_insumo.png)

Es la pantalla de OMEdit con `Cafeteria.Insumo` abierto. El nivel, las llaves y las nubes son componentes de la biblioteca SystemDynamics 2.1.2: el diagrama **es** el modelo.

| | Qué es | Unidad |
| --- | --- | --- |
| `existencia` | **El único nivel.** Lo que hay y todavía sirve | L, kg o piezas |
| `recepcion` | Entra lo que pidió el encargado, en la hora antes de abrir | unidad por día |
| `uso` | Sale con cada bebida vendida, mientras está abierto | unidad por día |
| `caducidad` | Sale lo que no llegó esta mañana, en la hora después de cerrar | unidad por día |
| `encargado` | Cuenta al cerrar. Si lo que hay más lo pedido que falta por llegar ≤ punto × factor, pide hasta tope × factor | |
| `vida` | La leche sirve el día que llega y el siguiente | |

![Nivel de leche](corrida/nivel_de_leche.png)

## El negocio

![Diagrama de Negocio en OMEdit](corrida/diagrama_negocio.png)

Cuatro insumos iguales, atados a la misma política y a la misma venta. Si no hay leche, no se venden bebidas con leche. Si se vende más, también baja el café.

## Resultados

Medido con enero a junio de 2024. Comparado con julio a diciembre, sin corregir nada en el camino. Números completos en [resultados.md](corrida/resultados.md).

| Mecanismo | Noches en que coincide si hay leche | Leche comprada, L por día | Venta diaria, se aparta |
| --- | --- | --- | --- |
| Registros | | 36.5 | 30 % si gastaran siempre igual |
| **Caduca a los dos días** | **175 de 175** | 36.5 | 6 % |
| Se pierde de a poco | 117 de 175 | 24.1 | 26 % |

![Leche al cerrar: modelo y registros](corrida/leche_al_cerrar.png)

Los 26 días con punto y tope al 30 %, cuyo resultado ya se conocía:

| Cómo decide el encargado | Noches sin leche | Leche comprada, L por día | Venta, MXN por día |
| --- | --- | --- | --- |
| Registros | 0 de 25 | 16.0 | 7,477 |
| **Por lo que hay al cerrar**, punto de 48 a 55 L | 0 a 1 | 15.8 a 16.3 | 7,234 a 7,477 |
| Por lo que había al abrir | 5 a 8 | 11.4 a 11.8 | 5,431 a 5,638 |
| Cada 3 días | 9 | 11.4 | 6,489 |

Reglas de pedido, con la gente de 2024:

| Regla | Venta, MXN por día | Leche perdida, L por día | Sin leche | Sin avena | Sin café |
| --- | --- | --- | --- | --- | --- |
| La original | 6,514 | 27.6 | 33 % | 50 % | 0 % |
| Todo al 30 % | 7,417 | 3.1 | 2 % | 30 % | 8 % |
| Todo al 40 % | 7,826 | 5.5 | 4 % | 26 % | 2 % |
| Todo al 50 % | 7,877 | 8.9 | 7 % | 23 % | 0 % |
| Solo leche y avena al 30 % | 8,069 | 2.3 | 1 % | 31 % | 0 % |
| Cada noche, sin contar lo que caduca | 8,400 | 1.5 | 0 % | 1 % | 0 % |

## Límites

- **El café se desfasa:** hace 20 pedidos contra 21, y al cerrar se aparta 5.5 kg por noche.
- **2024 no deja ver el punto de la leche.** Se acotó con enero de 2025 (de 48 a 55 L). Con un punto de 0 a 40 L, el modelo habría anunciado de 9 a 4 noches sin leche.
- **El encargado decide una vez por noche.** Es un evento, como en la cafetería; los niveles y los flujos son continuos.
- **Fuera del modelo:** la comida no se acaba, quien no encuentra leche no pide otra cosa y nadie deja de venir por eso.

## Correrlo

En PowerShell, dentro de esta carpeta:

```powershell
$omc = "$env:OPENMODELICAHOME\bin\omc.exe"
& $omc instalar.mos    # una sola vez: bibliotecas
& $omc correr.mos      # mide, simula y escribe resultados.md
& $omc graficas.mos    # abre las gráficas en OMPlot
```

O abrir `package.mo` en OMEdit y ver `Insumo` y `Negocio`. Ahí los parámetros valen −1 hasta que se corre `Medir`; por eso la prueba completa va por `correr.mos`.

`datos.txt` es la tabla que leen los modelos. `datos.sh` la arma desde `../evidencia/` con `jq` y `awk`: junta y suma por día, nada más.
