"""Balance de la leche por edad, en Python, y su contraste con lo que pasó. Uso: python balance_leche.py
Es un ensayo: la versión en OpenModelica está pendiente."""
import json
import numpy as np
import pandas as pd
from analizar import G, H, LB, inv, ped, num, CASO

ped["q"]=num(ped.cantidad);L=ped[ped.insumo=="leche"].groupby("fecha").q.sum().reindex(G.index);c=G.conteo
# ¿cuándo se decide el pedido? con el cambio, conteo al cierre + pedido del mismo día = tope
n=(G.index>="2025-01-05")&L.notna()&c.notna();tope=float((c+L)[n].median());con_pedido=c[n];sin_pedido=c[(G.index>="2025-01-05")&L.isna()&c.notna()]
print("conteo al cierre + pedido: mediana %.1f L, de %.1f a %.1f"%(tope,(c+L)[n].min(),(c+L)[n].max()));print("conteos al cierre con pedido:",sorted(con_pedido.round(1))," sin pedido:",sorted(sin_pedido.round(1)))
pool={j:(H.lacteos*LB)[(H.dow==j)&(H.lacteos>5)&(H.mes>=10)].to_numpy() for j in range(7)}
def corre(S,s,al_cierre,dias=28,n=400,sem=0):
    """La leche sirve el día que llega y el siguiente. Devuelve % de demanda sin cubrir, litros comprados y tirados por día y % de días en cero."""
    rg=np.random.default_rng(sem);falta=demanda=compra=tira=cero=0.
    for _ in range(n):
        ayer=hoy=0.;llega=S
        for t in range(dias+6):
            ayer=hoy;hoy=llega;m=ayer+hoy;x=rg.choice(pool[t%7]);a=min(ayer,x);b=min(hoy,x-a);ayer-=a;hoy-=b
            stock=ayer+hoy if al_cierre else m;llega=max(0.,S-stock) if stock<=s else 0.
            if t>=6:falta+=x-a-b;demanda+=x;compra+=llega;tira+=ayer;cero+=(a+b)<.05*x
    return dict(falta_pct=round(100*falta/demanda,1),compra_L_dia=round(compra/n/dias,1),tira_L_dia=round(tira/n/dias,1),dias_en_cero_pct=round(100*cero/n/dias,1))
f=lambda g:dict(falta_pct=None,compra_L_dia=round(g.compra.mean(),1),tira_L_dia=round(g.compra.mean()-g.lacteos.mean()*LB,1),dias_en_cero_pct=round(100*float((g.lacteos<=5).mean()),1))
R={"antes · registros 2024":f(H),"antes · balance, pedido al abrir":corre(110,50,False),"antes · balance, pedido al cerrar":corre(110,50,True),"cambio · registros desde el 5 ene":f(G[G.index>="2025-01-05"]),"cambio · balance, pedido al abrir":corre(33,15,False),"cambio · balance, pedido al cerrar":corre(33,15,True)}
print(pd.DataFrame(R).T.to_string());(CASO/"resultados"/"balance.json").write_text(json.dumps(R,ensure_ascii=False,indent=1),encoding="utf-8")
