"""Recalcula, desde evidencia/, todos los números del informe. Uso: python analizar.py
Requiere numpy, pandas y matplotlib. No usa SDSC ni la API."""
import gzip, json
from pathlib import Path
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

CASO=Path(__file__).resolve().parents[1]
def tabla(f):
    with gzip.open(CASO/"evidencia"/f"{f}.json.gz","rt",encoding="utf-8") as x:return pd.DataFrame(json.load(x))
num=lambda s:pd.to_numeric(s,errors="coerce")
LACTEOS=["latte","capuchino","cortado","latte_frio"]                      # bebidas con leche de vaca
SALIDA={}

# --- un renglón por día -------------------------------------------------------
pos,sensor,inv,ped,ctx=(tabla(f) for f in ("pos","sensor","inventario","pedidos_insumos","contexto"))
pos["q"]=num(pos.cantidad);pos["v"]=pos.q*num(pos.precio_unitario);inv["q"]=num(inv.cantidad)
dias=pd.date_range("2024-01-01",pos.fecha.max());G=pd.DataFrame(index=[str(x.date()) for x in dias])
por=lambda d,c:d.groupby("fecha")[c].sum().reindex(G.index).fillna(0)
G["entradas"]=por(sensor.assign(x=num(sensor.entradas)),"x");G["folios"]=pos.groupby("fecha").ticket_id.nunique().reindex(G.index).fillna(0);G["mxn"]=por(pos,"v")
G["lacteos"]=por(pos[pos.articulo.isin(LACTEOS)],"q");G["avena"]=por(pos[pos.articulo=="latte_avena"],"q")
i=inv[inv.insumo=="leche"];G["conteo"]=i[i.tipo=="conteo"].groupby("fecha").q.mean().reindex(G.index);G["compra"]=por(i[i.tipo=="compra"],"q")
ctx=ctx.set_index("fecha").reindex(G.index);G["lluvia"]=num(ctx.lluvia_mm);G["festivo"]=num(ctx.festivo);G["dow"]=dias.dayofweek;G["mes"]=dias.month
H=G[G.index<"2025-01-01"].copy();sin=(H.lacteos<=5).to_numpy();N=len(H)

# --- regresión de Poisson con sobredispersión --------------------------------
def poisson(X,y):
    b=np.zeros(X.shape[1]);b[0]=np.log(y.mean())
    for _ in range(40):
        m=np.exp(X@b);b=b+np.linalg.solve((X*m[:,None]).T@X+1e-9*np.eye(X.shape[1]),X.T@(y-m))
    m=np.exp(X@b);phi=((y-m)**2/m).sum()/(len(y)-X.shape[1]);return b,np.sqrt(np.diag(np.linalg.inv((X*m[:,None]).T@X+1e-9*np.eye(X.shape[1])))*phi)
BASE=np.c_[np.ones(N),*[(H.dow==j)*1. for j in range(1,7)],H.festivo,H.lluvia>0,np.log1p(H.lluvia)].astype(float)
pct=lambda b,s:dict(efecto=round(100*(np.exp(b)-1),1),mas_menos=round(196*s*np.exp(b),1))

# --- 1. la leche --------------------------------------------------------------
z=H.conteo.to_numpy();uso=np.array([(z[j-1]-z[j],H.lacteos.iloc[j]) for j in range(1,N) if z[j]>0 and z[j-1]>0]);LB=uso[:,0].sum()/uso[:,1].sum()
X=np.c_[BASE,np.arange(N)/N,sin,H.avena==0].astype(float);ef={}
for n,c in (("folios","folios"),("venta","mxn"),("entradas","entradas")):
    b,s=poisson(X,H[c].to_numpy(float));ef[n]=pct(b[-2],s[-2])
    if c=="mxn":sinx=X.copy();sinx[:,-2]=0;falta=float((np.exp(sinx@b)-np.exp(X@b)).sum())
SALIDA["leche_2024"]=dict(dias_sin_leche=int(sin.sum()),dias=N,litros_por_bebida=round(float(LB),3),comprada_L=round(float(H.compra.sum())),usada_L=round(float(H.lacteos.sum()*LB)),efecto_del_dia_sin_leche_pct=ef,venta_que_falto_MXN=round(falta),venta_que_falto_pct=round(100*falta/float(H.mxn.sum()),1),vispera_de_quedar_en_cero_L=float(np.median([z[j-1] for j in range(1,N) if z[j]==0 and z[j-1]>5])))

# --- 2. cada vez entra menos gente -------------------------------------------
b,s=poisson(np.c_[BASE,*[(H.mes==j)*1. for j in range(2,13)]].astype(float),H.entradas.to_numpy(float));SALIDA["entradas_por_mes_contra_enero_pct"]={int(j+2):pct(b[10+j],s[10+j]) for j in range(11)}
M=H.groupby("mes").agg(entradas=("entradas","mean"),folios=("folios","mean"),mxn=("mxn","mean"),lluvia=("lluvia","sum"));M["folios_por_100_entradas"]=100*H.groupby("mes").folios.sum()/H.groupby("mes").entradas.sum();SALIDA["por_mes"]=M.round(1).to_dict("index")

# --- 3. los 28 días con el cambio --------------------------------------------
antes=G[(G.index>="2024-10-01")&(G.index<"2025-01-01")];con=G[G.index>="2025-01-04"]
def resume(g):return dict(dias=len(g),sin_leche=int((g.lacteos<=5).sum()),sin_avena=int((g.avena==0).sum()),folios_por_100_entradas=round(100*g.folios.sum()/g.entradas.sum(),1),mxn_por_entrada=round(g.mxn.sum()/g.entradas.sum(),1),mxn_por_dia=round(g.mxn.mean()),entradas_por_dia=round(g.entradas.mean(),1),leche_comprada_L_dia=round(g.compra.mean(),1),leche_tirada_L_dia=round(g.compra.mean()-g.lacteos.mean()*LB,1))
rg=np.random.default_rng(1)
def bloques(g,k=7):
    j=np.concatenate([np.arange(a,a+k)%len(g) for a in rg.integers(0,len(g),len(g)//k+1)])[:len(g)];y=g.iloc[j];return y.mxn.sum()/y.entradas.sum(),y.folios.sum()/y.entradas.sum()
B=np.array([[*bloques(con),*bloques(antes)] for _ in range(3000)]);razon=lambda a,c:dict(efecto=round(100*(con[a].sum()/con.entradas.sum()/(antes[a].sum()/antes.entradas.sum())-1),1),ic95=[round(float(v),1) for v in 100*(np.quantile(B[:,c]/B[:,c+2],[.025,.975])-1)])
cero={}
for x in ("leche","avena","cafe","vasos"):
    v=inv[(inv.insumo==x)&(inv.tipo=="conteo")&(inv.fecha>="2025-01-04")].q;cero[x]=dict(conteos=len(v),en_cero=int((v<=0).sum()),minimo=float(v.min()))
SALIDA["cambio"]=dict(oct_dic_2024=resume(antes),con_el_cambio=resume(con),venta_por_entrada_pct=razon("mxn",0),folios_por_entrada_pct=razon("folios",1),venta_adicional_MXN_dia=round(float((con.mxn.sum()-con.entradas.sum()*antes.mxn.sum()/antes.entradas.sum())/len(con))),conteos=cero)

(CASO/"resultados"/"resultados.json").write_text(json.dumps(SALIDA,ensure_ascii=False,indent=1),encoding="utf-8");G.round(2).to_csv(CASO/"resultados"/"dias.csv",index_label="fecha")
# --- figuras ------------------------------------------------------------------
v=G[G.index>="2024-11-15"];x=pd.to_datetime(v.index);fig,ax=plt.subplots(2,1,figsize=(11,6),sharex=True);c=pd.Timestamp("2025-01-03")
ax[0].plot(x,v.conteo,color="#1f4e79",lw=1.6,marker="o",ms=3);ax[0].set_title("Leche al cierre, litros",loc="left",fontsize=11);ax[1].bar(x,v.mxn,color=np.where(v.lacteos<=5,"#c0392b","#9db4c8"),width=.8);ax[1].set_title("Venta del día, MXN. En rojo, los días sin bebidas con leche",loc="left",fontsize=11)
for a in ax:a.axvline(c,color="#333",lw=1,ls="--");a.spines[["top","right"]].set_visible(False)
ax[0].annotate("cambio de abasto",(c,ax[0].get_ylim()[1]*.93),xytext=(6,0),textcoords="offset points",fontsize=10);fig.tight_layout();fig.savefig(CASO/"resultados"/"leche.png",dpi=130);plt.close(fig)
e=SALIDA["entradas_por_mes_contra_enero_pct"];fig,a=plt.subplots(figsize=(8,3.6));k=list(e);a.axhline(0,color="#555",lw=.8);a.errorbar(k,[e[j]["efecto"] for j in k],[e[j]["mas_menos"] for j in k],color="#1f4e79",fmt="o",capsize=3);a.set_title("Entradas de cada mes contra enero, %, sin lluvia, festivos ni día de la semana",loc="left",fontsize=11);a.set_xticks(k,["feb","mar","abr","may","jun","jul","ago","sep","oct","nov","dic"]);a.spines[["top","right"]].set_visible(False);fig.tight_layout();fig.savefig(CASO/"resultados"/"entradas.png",dpi=130);plt.close(fig)
print(json.dumps(SALIDA,ensure_ascii=False,indent=1))
