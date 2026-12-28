"""Corrección de estado estimado; los ajustes NO son entradas ni salidas físicas."""
import numpy as np
import pandas as pd
from replay_cohortes import dias,banda,H
MINUTOS=np.arange(28860,43201,60)
OBSERVAR=np.arange(29100,43201,300)

def kernels(curvas):
    out={}
    for k,z in curvas.items():
        f=np.diff(np.vstack([np.zeros((1,2)),z[:,1:]]),axis=0)
        assert f.min()>-1e-7
        f=np.maximum(f,0)
        # Redondeo del integrador: la cola residual de 7200 s es despreciable.
        assert abs(f.sum()-1)<1e-5
        out[k]=f/f.sum()
    return out

def reconstruir(d,curvas,politica="ninguna",umbral=3,pausa=1,presupuesto=12,ganancia=1.0):
    assert politica in ["ninguna","fija","reactiva"]
    assert 0<=ganancia<=1 and 0<=presupuesto<=48 and pausa>=1
    kk=kernels(curvas)
    # Distribución residual asumida para un stock observado sin masa prevista.
    fallback=kk["PorEdad"][1:].copy();fallback/=fallback.sum()
    filas=[]
    for fecha,g in dias(d):
        qin=np.sort(g.q_in.to_numpy(dtype=int));qout=np.sort(g.q_out.to_numpy(dtype=int))
        t,n=np.unique(qin[qin<=43200],return_counts=True)
        entradas=dict(zip(t,n))
        e=np.zeros((43200+H+1,2))
        llegadas=0.;salidas=0.;ajustes=0.;prev=0;ultima=-10000;usados=0
        predicciones=[]
        tiempos=np.union1d(t,MINUTOS)
        for ti in tiempos:
            flujo=e[prev:ti].sum(0); salidas+=flujo.sum()
            q0=llegadas+ajustes-salidas
            assert q0>=-1e-5,(fecha,ti,q0)
            if ti in entradas:
                ni=entradas[ti];f=kk[banda(max(0,q0))]
                e[ti:ti+len(f)]+=ni*f;llegadas+=ni
            flujo=e[ti];salidas+=flujo.sum()
            q=max(0.,llegadas+ajustes-salidas)
            if ti>=MINUTOS[0] and ti%60==0:
                # Predicción registrada ANTES de preguntar.
                oportunidad=(ti>=OBSERVAR[0] and ti%300==0)
                pide=oportunidad and usados<presupuesto and (
                    (politica=="fija" and (ti-OBSERVAR[0])%1200==0) or
                    (politica=="reactiva" and q>=umbral and ti-ultima>=pausa*300))
                desde=(ti-ultima)/60 if usados else np.nan
                delta=0.;lectura=np.nan
                if pide:
                    # Único acceso al dato real dentro del algoritmo.
                    lectura=float(np.searchsorted(qin,ti,side="right")-np.searchsorted(qout,ti,side="right"))
                    objetivo=q+ganancia*(lectura-q)
                    masa=e[ti+1:].sum()
                    assert abs(masa-q)<1e-5,(masa,q)
                    if masa>1e-8:
                        e[ti+1:]*=objetivo/masa
                    else:
                        e[ti+1:]=0
                        e[ti+1:ti+1+len(fallback)]+=objetivo*fallback
                    delta=objetivo-q;ajustes+=delta
                    assert abs(e[ti+1:].sum()-objetivo)<1e-5
                    usados+=1;ultima=ti
                predicciones.append(dict(fecha=fecha,t=ti,q_pred=q,q_despues=q+delta,lectura=lectura,
                    lee=bool(pide),ajuste=delta,desde=desde))
            prev=ti+1
        # La verdad completa solo se consulta para evaluación retrospectiva.
        real=np.searchsorted(qin,MINUTOS,side="right")-np.searchsorted(qout,MINUTOS,side="right")
        assert len(predicciones)==len(real)
        for row,v in zip(predicciones,real):
            row["q_obs"]=int(v);filas.append(row)
    return pd.DataFrame(filas)

def resumen(g):
    err=np.abs(g.q_pred-g.q_obs)
    # No puntúa q_despues: coincidencia instantánea no es una predicción.
    return dict(dias=g.fecha.nunique(),mae=err.mean(),lecturas=int(g.lee.sum()),
                ajuste_abs=g.ajuste.abs().sum(),altos_detectados=int((g.lee & g.q_obs.ge(5)).sum()),
                mae_no_lectura=err[~g.lee].mean())

def opciones():
    return [("SinLectura","ninguna",3,1,0),("Fija20","fija",3,1,12)]+[
        (f"Q{u}_pausa{p*5}","reactiva",u,p,12) for u in [1,2,3,4,5] for p in [1,2,4]]
