"""Compara cada día y los dos cortes; evita aceptar un CSV con NaN o corrida incompleta."""
import csv, math
from pathlib import Path
import sys

def verificar(salida):
    with (salida/"pan_diario.csv").open() as f:
        dias=list(csv.DictReader(f))
    with (salida/"balance_pan_res.csv").open() as f:
        sim=list(csv.DictReader(f))
    tmax=max(float(x["time"]) for x in sim)
    if len(dias)!=396 or abs(tmax-396)>1e-8:
        raise ValueError(f"Horizonte incompleto: {len(dias)}, {tmax}")
    cols=["recibido","vendido","perdidoRegistrado","saldoNoExplicado","errorBalance"]
    puntos={}
    for row in sim:
        t=float(row["time"])
        if not math.isfinite(t) or not all(math.isfinite(float(row[q])) for q in cols):
            raise ValueError("Resultado no finito")
        if abs(float(row["errorBalance"]))>1e-5:
            raise ValueError("El balance integrado no cierra")
        if abs(t-round(t))<1e-8:
            puntos[int(round(t))]=row
    acumulados=[0.0]*4
    for j,d in enumerate(dias,1):
        for i,k in enumerate(("compra","venta","merma","residual")):
            acumulados[i]+=float(d[k])
        if j not in puntos:
            raise ValueError(f"Falta corte {j}")
        for col,v in zip(cols,acumulados):
            if not math.isclose(float(puntos[j][col]),v,rel_tol=0,abs_tol=1e-3):
                raise ValueError(f"Día {j} {col}: {puntos[j][col]} != {v}")
    print("Balance OpenModelica verificado contra 396 cierres diarios:", acumulados)

if __name__=="__main__":
    verificar(Path(sys.argv[1] if len(sys.argv)>1 else "salida"))
