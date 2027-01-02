"""Por qué M-04 exageró «dos horas» y «doble», con las cafeterías del número 53. Uso: python m04_por_horario.py
Datos: m04_numero_53_por_hora.npz, arreglo [mundo, cafetería, día, hora 7 a 19, medida]. Medidas: entradas, peatones, grupos
seguidos, seguidos que no compraron, compraron con espera mayor a su paciencia, y sin mesa (del conteo, solo para diagnóstico)."""
from pathlib import Path
import numpy as np
import pandas as pd
H=np.load(Path(__file__).with_name("m04_numero_53_por_hora.npz"))["h"].astype(float);MUNDOS=("base","sin cierre","otro cajero","dos horas","cobro lento","doble")
en,pe,n,nc,la,sm=(H[...,j] for j in range(6));DIA=np.arange(168);dw=DIA%7;SI=~np.isin(np.arange(84),(0,35,77));SI2=np.r_[SI,np.zeros(84,bool)]          # 1 ene, 5 feb y 18 mar: festivos
sem=lambda Z:Z.reshape(*Z.shape[:-1],-1,7).sum(-1);w=lambda Z:Z.sum((0,2)).reshape(24,7).sum(1);REAL=[100*((w(en[m])/w(pe[m]))/(w(en[0])/w(pe[0]))-1) for m in range(6)]
z=slice(140,168);cap=lambda m:en[m][:,z].sum((0,1))/np.maximum(1,pe[m][:,z].sum((0,1)))
print("Entradas de cada cien que pasan, % contra la base, tercer mes, por hora");print(pd.DataFrame({MUNDOS[m]:(100*(cap(m)/cap(0)-1)).round(0) for m in range(1,6)},index=range(7,20)).T.astype(int).to_string())
def niveles(x,x0,k,T):
    L=1/(1+k*T*x0);o=np.zeros_like(x)
    for t in range(x.shape[-1]):r=k*x[...,t]+1/T;Le=(1/T)/r;L1=Le+(L-Le)*np.exp(-r);o[...,t]=Le+(L-L1)/r;L=L1
    return o
def version(cortes,peso,fijo=None):
    """cortes: horas que separan a la clientela. peso: cuánto cuenta no encontrar mesa como mala visita."""
    e,p,nn,c,l,s=(np.stack([Z[...,a-7:b-7].sum(-1) for a,b in zip(cortes[:-1],cortes[1:])],2) for Z in (en,pe,n,nc,la,sm));gr=np.maximum(1,nn);x=np.clip((c+l)/gr-(1-peso)*np.minimum(c/gr,s*.66/gr),0,1)
    x0=x[0][...,:28].mean(-1);nor=(DIA<28)&SI2;c0=e[0][...,nor].sum(-1)/np.maximum(1,p[0][...,nor].sum(-1));f=np.array([e[0][...,nor&(dw==j)].sum((0,2))/np.maximum(1e-9,(p[0][...,nor&(dw==j)]*c0[...,None]).sum((0,2))) for j in range(7)])
    pf=p*f[dw].T[None,None];y=np.log(sem((e[0][...,:84]*SI).sum(1)));best=(9e9,)
    for k in np.geomspace(.01,.6,22) if fijo is None else (fijo[0],):
        for T in np.geomspace(8,600,18) if fijo is None else (fijo[1],):
            L0=1/(1+k*T*x0);r=y-np.log(sem((pf[0][...,:84]*c0[...,None]*niveles(x[0][...,:84],x0,k,T)/L0[...,None]*SI).sum(1)));r-=r.mean(1,keepdims=True);q=(r**2).sum()
            if q<best[0]:best=(q,k,T)
    _,k,T=best;L0=1/(1+k*T*x0);E=[sem((pf[m]*c0[...,None]*niveles(x[m],x0,k,T)/L0[...,None]).sum((0,1)))/sem(p[m].sum((0,1))) for m in range(6)];return k,T,[100*(E[m]/E[0]-1) for m in range(6)]
S1,S3=slice(12,16),slice(20,24);t=lambda P:[f"{P[m][S1].mean():+.1f} / {P[m][S3].mean():+.1f}" for m in range(1,6)];out=[("SDSC","","",*t(REAL),"")];H5=(7,10,12,14,17,20)
for nom,co,pw,fi in (("junta (M-04)",(7,20),1,None),("5 horarios",H5,1,None),("5 horarios, mismos números de M-04",H5,1,(.0854,280)),("por hora",tuple(range(7,21)),1,None),("junta, sin mesa no cuenta",(7,20),0,None),("5 horarios, sin mesa no cuenta",H5,0,None)):
    k,T,P=version(co,pw,fi);out.append((nom,round(k,3),round(T),*t(P),round(float(np.mean([abs(P[m][s].mean()-REAL[m][s].mean()) for m in range(1,6) for s in (S1,S3)])),1)))
print("\nPrimer mes / tercer mes, %");print(pd.DataFrame(out,columns=["clientela","alejan","tardan",*MUNDOS[1:],"error"]).to_string(index=False))
