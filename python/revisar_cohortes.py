"""Contrastes condicionales de riesgos competitivos; no identifican causas."""
import numpy as np
import pandas as pd
from replay_cohortes import dias,banda,CORTES
BANDAS=("Q01","Q24","Q5mas")
HORAS=("Temprano","Tarde")
TAU=3000.0 # segundos-llamada de exposición previa, constante didáctica

def episodios(d):
    partes=[]
    for fecha,q in dias(d):
        g=q[q.q_in.ge(28800)&q.q_in.lt(43200)&q.q_out.gt(q.q_in)].copy()
        t=g.q_in.to_numpy()
        g["q_pre"]=np.searchsorted(np.sort(q.q_in),t,side="left")-np.searchsorted(np.sort(q.q_out),t,side="left")
        assert g.q_pre.ge(0).all()
        g["banda"]=g.q_pre.map(banda)
        g["hora"]=np.where(t<36000,"Temprano","Tarde")
        g["edad"]=g.q_out-g.q_in
        partes.append(g[["fecha","banda","hora","edad","resultado"]])
    return pd.concat(partes,ignore_index=True)

def conteos(g):
    x=g.edad.to_numpy()
    ev=[];exp=[]
    for a,b in zip(CORTES[:-1],CORTES[1:]):
        expos=np.clip(x-a,0,b-a).sum()
        intervalo=(x>a)&(x<=b)
        ev.append([(intervalo & g.resultado.eq(k).to_numpy()).sum() for k in ["AGENT","HANG"]])
        exp.append(expos)
    return np.asarray(exp,dtype=float)[:,None],np.asarray(ev,dtype=float)

def enero_base(d):
    # Identical positive-wait table and sparse-band fallback to notebook 25.
    exp,n=conteos(d);assert (exp>0).all()
    global_=n/exp
    ts={}
    for k in BANDAS:
        e,n=conteos(d[d.banda==k])
        ts[k]=np.divide(n,e,out=global_.copy(),where=e>=300)
    return ts

def curvas(tabla):
    x=np.asarray(tabla,dtype=float)
    assert x.shape==(6,2) and np.isfinite(x).all() and (x>=0).all()
    s=1.;fs=fa=0.;out=[[s,fs,fa]]
    for (ls,la),dt in zip(x,np.diff(CORTES)):
        z=ls+la
        q=s*(-np.expm1(-z*dt))
        if z>0:fs+=q*ls/z;fa+=q*la/z
        s-=q
        out.append([s,fs,fa])
    c=np.array(out)
    np.testing.assert_allclose(c.sum(1),1,atol=1e-12)
    return c

def predicciones(g,tablas,por_hora=False):
    cs={k:curvas(v) for k,v in tablas.items()}
    # DataFrames have unique index from episodios, but do not rely on index.
    keys=list(zip(g.banda,g.hora)) if por_hora else list(g.banda)
    return np.stack([cs[k][1:] for k in keys])

def verdad(g):
    t=g.edad.to_numpy()[:,None];c=CORTES[1:][None,:]
    acaba=t<=c
    return np.stack([~acaba,acaba & g.resultado.eq("AGENT").to_numpy()[:,None],
                     acaba & g.resultado.eq("HANG").to_numpy()[:,None]],axis=-1).astype(float)

def evaluar(g,tablas,por_hora=False,precalculadas=None):
    y=verdad(g)
    if precalculadas is None:p=predicciones(g,tablas,por_hora)
    else:
        keys=list(zip(g.banda,g.hora)) if por_hora else list(g.banda)
        p=np.stack([precalculadas[k][1:] for k in keys])
    assert p.shape==y.shape
    err=((p-y)**2).sum(-1).mean(1)
    dias=pd.DataFrame({"fecha":g.fecha,"brier":err}).groupby("fecha").brier.mean()
    return dict(n=len(y),brier=float(err.mean()),brier_120=float(((p[:,3]-y[:,3])**2).sum(1).mean()),
        servicio120_obs=float(y[:,3,1].mean()),servicio120_pred=float(p[:,3,1].mean()),
        abandono120_obs=float(y[:,3,2].mean()),abandono120_pred=float(p[:,3,2].mean())),dias

def diagnostico(g,base):
    filas=[]
    for h in HORAS:
        for k in BANDAS:
            j=g[(g.hora==h)&(g.banda==k)]
            if not len(j):continue
            e,n=conteos(j);es=(e*base[k]).sum(0);ob=n.sum(0)
            res,_=evaluar(j,{k:base[k]})
            filas.append(dict(hora=h,banda=k,n=len(j),serv_real=ob[0],serv_esperado=es[0],
                ab_real=ob[1],ab_esperado=es[1],sesgo_serv120=res["servicio120_obs"]-res["servicio120_pred"],
                sesgo_ab120=res["abandono120_obs"]-res["abandono120_pred"]))
    return pd.DataFrame(filas)

def candidatos(base,g):
    # Mismo riesgo por edad y cola; dos factores globales de cambio de régimen.
    num=np.zeros(2);den=np.zeros(2)
    for k in BANDAS:
        e,n=conteos(g[g.banda==k]);num+=n.sum(0);den+=(e*base[k]).sum(0)
    factor=np.divide(num,den,out=np.ones(2),where=den>0)
    escala={k:base[k]*factor for k in BANDAS}
    # Contracción explícita hacia el modelo previo; no elegida en los meses de examen.
    local={}
    for k in BANDAS:
        e,n=conteos(g[g.banda==k]);local[k]=(n+TAU*escala[k])/(e+TAU)
    contexto={}
    for k in BANDAS:
        for h in HORAS:
            e,n=conteos(g[(g.banda==k)&(g.hora==h)])
            contexto[k,h]=(n+TAU*local[k])/(e+TAU)
    return {"Enero":(base,False),"Escala":(escala,False),"Recalibrado":(local,False),
            "ContextoHora":(contexto,True)},factor
