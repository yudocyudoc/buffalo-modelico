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

## El café gasta aunque no se venda

El modelo anterior suponía que todo el café va en las bebidas. Alimentado solo con lo recibido y lo preparado según los registros (`CafeRegistrado`), **acumula 26 kg de error en un año**. No son saltos en las compras ni en los conteos: crece poco a poco.

![Referencia: todo el café va en las bebidas](corrida/cafe_referencia.png)

Con 18.1 g por bebida **y 377 g por día que no se venden**, medidos solo de enero a junio, termina el año a menos de 1 kg:

![Con 377 g por día que no se venden](corrida/cafe_gasto_fijo.png)

El café tiene entonces su propia salida, `sinVender`. Con `cafe.fijo.porDia=0` se recupera el modelo de referencia.

![Diagrama de InsumoCafe en OMEdit](corrida/diagrama_cafe.png)

| Explicación | Qué dicen los registros de 2024 | Veredicto |
| --- | --- | --- |
| Se gasta café cada día, se venda o no | 335 g por día (±95) | **Respaldada** |
| La dosis subió en julio | 0.3 g más por bebida (±0.8), ya con el gasto diario | No hace falta |
| Cada bebida lleva distinto | Hay indicio (F = 3.1), pero salen dosis increíbles: capuchino 9 g (±10), latte 34 (±8) | No se puede medir con conteos |
| Café de lote en las temporadas de café del día | 93 g más por día (±119) | Sin evidencia |
| Error al cobrar o al capturar | Comandas y ventas dan lo mismo: 377 y 378 g por día | Descartada |

**El «5 % más café por bebida» no era un cambio del negocio.** Una parte era error de medición: se habían dejado fuera los días de compra. El resto sale del gasto diario, que se reparte entre menos bebidas en los meses con menos gente.

| Modelo completo, julio a diciembre | Café al cerrar, se aparta | Pedidos (registros: 21) | En la misma noche |
| --- | --- | --- | --- |
| Referencia | 5.5 kg | 20 | 1 |
| Con gasto diario | 2.8 kg | 21 | 10 |

Las reglas de pedido casi no cambian: menos de 13 MXN por día en cualquiera. Detalle en [cafe_medidas.md](corrida/cafe_medidas.md), [cafe_balance.md](corrida/cafe_balance.md) y [cafe_modelo.md](corrida/cafe_modelo.md).

## ¿Por qué entra menos gente?

Ver [VISITAS.md](VISITAS.md): entra cerca de 15 % menos que hace un año, los registros no distinguen la causa, y ahí está qué haría falta observar.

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
| **Por lo que hay al cerrar**, punto de 48 a 55 L | 0 a 1 | 15.7 a 15.8 | 7,198 a 7,352 |
| Por lo que había al abrir | 5 a 8 | 11.3 a 11.9 | 5,518 a 5,756 |
| Cada 3 días | 9 | 11.4 | 6,493 |

Reglas de pedido, con la gente de 2024:

| Regla | Venta, MXN por día | Leche perdida, L por día | Sin leche | Sin avena | Sin café |
| --- | --- | --- | --- | --- | --- |
| La original | 6,514 | 27.6 | 33 % | 50 % | 0 % |
| Todo al 30 % | 7,430 | 3.1 | 2 % | 31 % | 8 % |
| Todo al 40 % | 7,832 | 5.5 | 4 % | 27 % | 2 % |
| Todo al 50 % | 7,885 | 8.8 | 7 % | 24 % | 0 % |
| Solo leche y avena al 30 % | 8,069 | 2.3 | 1 % | 31 % | 0 % |
| Cada noche, sin contar lo que caduca | 8,400 | 1.5 | 0 % | 1 % | 0 % |

## Límites

- **No se sabe qué es el gasto diario de café.** Calibrar el molino, café preparado que nadie pide o merma sin anotar dejan la misma huella. Habría que preguntarlo o verlo una mañana.
- **La mitad de los pedidos de café salen otra noche,** en diciembre, una o dos antes. Es probable que de ahí vengan los 2.8 kg que quedan.
- **2024 no deja ver el punto de la leche.** Se acotó con enero de 2025 (de 48 a 55 L). Con un punto de 0 a 40 L, el modelo habría anunciado de 9 a 3 noches sin leche.
- **El encargado decide una vez por noche.** Es un evento, como en la cafetería; los niveles y los flujos son continuos.
- **Fuera del modelo:** la comida no se acaba, quien no encuentra leche no pide otra cosa y nadie deja de venir por eso.

## Correrlo

En PowerShell, dentro de esta carpeta:

```powershell
$omc = "$env:OPENMODELICAHOME\bin\omc.exe"
& $omc instalar.mos    # una sola vez: bibliotecas
& $omc cafe.mos        # el café: explicaciones rivales y comparación con la referencia
& $omc balance.mos     # el café alimentado solo con registros
& $omc correr.mos      # mide, simula y escribe resultados.md; va al final porque de aquí salen las gráficas
& $omc visitas.mos     # por qué entra menos gente
& $omc campana.mos     # qué pasa si llega 10, 25 o 50 % más gente (CAMPANA.md)
& $omc graficas.mos    # abre las gráficas en OMPlot
```

O abrir `package.mo` en OMEdit y ver `Insumo` y `Negocio`. Ahí los parámetros valen −1 hasta que se corre `Medir`; por eso la prueba completa va por `correr.mos`.

`datos.txt`, `cafe.txt` y `visitas.txt` son las tablas que leen los modelos. `datos.sh`, `cafe.sh` y `visitas.sh` arman las tablas desde `../evidencia/` con `jq` y `awk`: juntan y suman por día, nada más.
