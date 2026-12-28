"""Revisión entre bloques completos; los registros de un bloque no ajustan ese bloque."""
import numpy as np
import pandas as pd
from replay_cohortes import dias,GRUPOS
from revisar_cohortes import BANDAS,conteos
from asimilar_cohortes import reconstruir,resumen
MIN_EVENTOS=30
UMBRAL=1.25
BLOQUE=5
def estimar(base,g):
    n=np.zeros(2); e=np.zeros(2)
    for k in BANDAS:
        ex,obs=conteos(g[g.banda==k]);n+=obs.sum(0);e+=(ex*base[k]).sum(0)
    valido=bool((n>=MIN_EVENTOS).all() and (e>0).all())
    return (n/e if valido else None),n,e

def clave(f):
    return tuple(float(x) for x in f)

def escalar(tasas,f):
    f=np.asarray(f)
    assert f.shape==(2,) and np.isfinite(f).all() and (f>0).all()
    return {k:tasas[k]*f for k in GRUPOS}

def calendario(d):
    fechas=[f for f,_ in dias(d)]
    return [fechas[i:i+BLOQUE] for i in range(0,len(fechas),BLOQUE)]

def plan(base,previo,examen,d):
    inicial,n,e=estimar(base,previo)
    if inicial is None:inicial=np.ones(2)
    actual={"Enero":np.ones(2),"Mensual":inicial.copy(),"Semanal":inicial.copy(),"PorEvidencia":inicial.copy()}
    bloques=calendario(d);filas=[]
    for i,fechas in enumerate(bloques):
        candidato=None;n=np.zeros(2);e=np.zeros(2)
        if i:
            anterior=examen[examen.fecha.isin(bloques[i-1])]
            assert not len(anterior) or anterior.fecha.max()<min(fechas)
            candidato,n,e=estimar(base,anterior)
        for nombre in actual:
            revisa=False
            if candidato is not None and nombre in ("Semanal","PorEvidencia"):
                distancia=float(np.max(np.abs(np.log(candidato/actual[nombre]))))
                if nombre=="Semanal" or distancia>np.log(UMBRAL):
                    revisa=True;actual[nombre]=candidato.copy()
            filas.append(dict(bloque=i,politica=nombre,fechas=fechas,desde=min(fechas),hasta=max(fechas),
                factor=clave(actual[nombre]),revision=revisa,candidato=None if candidato is None else clave(candidato),
                eventos_serv=int(n[0]),eventos_ab=int(n[1])))
    return pd.DataFrame(filas)

def ejecutar(d,plan,curvas):
    partes=[]
    for r in plan.itertuples():
        j=d[d.fecha.isin(r.fechas)]
        g=reconstruir(j,curvas[r.factor],"reactiva",3,1,12)
        g["politica"]=r.politica;g["bloque"]=r.bloque
        assert g.fecha.nunique()==len(r.fechas)
        partes.append(g)
    return pd.concat(partes,ignore_index=True)
