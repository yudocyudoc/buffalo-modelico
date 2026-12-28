"""Reproducción causal de entradas registradas: no pronostica demanda."""
import numpy as np
import pandas as pd
CORTES=np.array([0,15,30,60,120,180,300])
GRUPOS=["PorEdad","Q01","Q24","Q5mas"]
H=7200
HORAS=np.arange(28800,43201,300)
def banda(q):
    return "Q01" if q<=1 else "Q24" if q<=4 else "Q5mas"

def dias(d):
    q=d[d.resultado.isin(["AGENT","HANG"]) & d.q_in.notna() & d.q_out.notna()].copy()
    assert (q.q_out>=q.q_in).all()
    assert (q.q_out<86400+28800).all(), "Arrastre nocturno no modelado"
    # Si hay arrastre después de medianoche, no puede alcanzar la ventana de evaluación.
    for fecha,g in q[q.fecha.dt.dayofweek.isin([6,0,1,2,3])].groupby("fecha"):
        yield fecha,g

def ajustar(d):
    partes=[]
    for fecha,q in dias(d):
        e=q[q.q_in.ge(28800)&q.q_in.lt(43200)].copy()
        t=e.q_in.to_numpy()
        e["q_pre"]=np.searchsorted(np.sort(q.q_in),t,side="left")-np.searchsorted(np.sort(q.q_out),t,side="left")
        e["banda"]=e.q_pre.map(banda)
        e["edad"]=e.q_out-e.q_in
        partes.append(e)
    e=pd.concat(partes)
    def tasas(g):
        g=g[g.edad>0]; out=[]
        for a,b in zip(CORTES[:-1],CORTES[1:]):
            exp=np.clip(g.edad.to_numpy()-a,0,b-a).sum()
            f=g.edad.gt(a)&g.edad.le(b)
            out.append([exp,(f&g.resultado.eq("AGENT")).sum()/exp if exp else 0,(f&g.resultado.eq("HANG")).sum()/exp if exp else 0])
        return np.array(out)
    base=tasas(e); assert (base[:,0]>0).all()
    r={};atom={}
    for k in GRUPOS:
        g=e if k=="PorEdad" else e[e.banda==k]
        assert len(g)>0
        t=tasas(g); t[t[:,0]<300,1:]=base[t[:,0]<300,1:]
        r[k]=t[:,1:]
        atom[k]=np.array([(g.edad>0).mean(),((g.edad==0)&g.resultado.eq("AGENT")).mean(),((g.edad==0)&g.resultado.eq("HANG")).mean()])
        assert abs(atom[k].sum()-1)<1e-12
    return r,atom

def referencia(r):
    a=np.zeros((H+1,3));a[0]=[1,0,0]
    for t in range(H):
        ms,ma=r[min(np.searchsorted(CORTES[1:],t,side="right"),len(r)-1)]
        total=ms+ma
        delta=a[t,0]*(-np.expm1(-total)) if total else 0
        a[t+1]=a[t]+np.array([-delta,delta*ms/total if total else 0,delta*ma/total if total else 0])
    return a

def con_atomos(curvas,atom):
    salida={}
    for k,v in curvas.items():
        z=v*atom[k][0];z[:,1:]+=atom[k][1:]
        np.testing.assert_allclose(z.sum(1),1,atol=2e-6)
        assert np.min(np.diff(z[:,1:],axis=0))>-1e-7
        salida[k]=z
    return salida

def reproducir(d,curvas,modo):
    kernels={k:np.diff(np.vstack([np.zeros((1,2)),z[:,1:]]),axis=0) for k,z in curvas.items()}
    filas=[]
    for fecha,g in dias(d):
        qin=np.sort(g.q_in.to_numpy(dtype=int)); qout=np.sort(g.q_out.to_numpy(dtype=int))
        # Instantes con llegada; las simultáneas comparten el estado previo.
        t,n=np.unique(qin[qin<=HORAS[-1]],return_counts=True)
        e=np.zeros((HORAS[-1]+1,2));en=np.zeros(HORAS[-1]+1)
        en[t]=n;prev=0;saldo=0.;suma=0.
        for ti,ni in zip(t,n):
            suma+=e[prev:ti].sum()
            pred=saldo-suma
            obs=np.searchsorted(qin,ti,side="left")-np.searchsorted(qout,ti,side="left")
            k="PorEdad" if modo=="edad" else banda(pred if modo=="endogena" else obs)
            fin=min(len(e)-ti,len(kernels[k]))
            e[ti:ti+fin]+=ni*kernels[k][:fin]
            saldo+=ni;prev=ti
        cum=e.cumsum(0); ent=en.cumsum()
        Q=ent-cum.sum(1)
        assert Q.min()>-1e-4
        real=np.searchsorted(qin,HORAS,side="right")-np.searchsorted(qout,HORAS,side="right")
        for i,t0 in enumerate(HORAS[1:],1):
            ta=HORAS[i-1]
            sub=g[g.q_out.gt(ta)&g.q_out.le(t0)]
            sp,ap=cum[t0]-cum[ta]
            filas.append(dict(fecha=fecha,t=t0,q_obs=real[i],q_pred=max(0,Q[t0]),serv_obs=int(sub.resultado.eq("AGENT").sum()),ab_obs=int(sub.resultado.eq("HANG").sum()),serv_pred=sp,ab_pred=ap))
    return pd.DataFrame(filas)

def resumen(g):
    por_dia=g.groupby("fecha")[["serv_obs","ab_obs","serv_pred","ab_pred"]].sum()
    return dict(dias=len(por_dia),mae_cola=np.abs(g.q_obs-g.q_pred).mean(),sesgo_cola=(g.q_pred-g.q_obs).mean(),mae_serv_dia=np.abs(por_dia.serv_pred-por_dia.serv_obs).mean(),mae_ab_dia=np.abs(por_dia.ab_pred-por_dia.ab_obs).mean())

def politica(g,umbral=None,pausa=4,presupuesto=12):
    filas=[]
    for fecha,x in g.groupby("fecha"):
        x=x.sort_values("t"); ultima=-100; usados=0; hits=0
        for i,r in enumerate(x.itertuples()):
            pide=(i%4==0) if umbral is None else (r.q_pred>=umbral and i-ultima>=pausa)
            if pide and usados<presupuesto:
                usados+=1;ultima=i;hits+=int(r.q_obs>=5)
        filas.append(dict(fecha=fecha,lecturas=usados,aciertos=hits,altos=int((x.q_obs>=5).sum()),falsas=usados-hits))
    return pd.DataFrame(filas)

def candidatos():
    return [("Fija20",None,4)]+[(f"Q{u}_pausa{p*5}",u,p) for u in [1,2,3,4,5] for p in [1,2,4]]
