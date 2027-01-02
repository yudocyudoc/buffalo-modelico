"""Prepara entradas/referencias, sin simular. Entrena 5–14 enero; contrasta 15–28."""
from pathlib import Path
from datetime import date,timedelta
from collections import defaultdict, Counter
import csv,json,argparse
from preparar import leer, media_hora, tramo

START=date(2025,1,5); TRAIN_END=date(2025,1,14); VAL_START=date(2025,1,15); VAL_END=date(2025,1,28)
END=date(2025,1,30)
N=48
ARTS=["latte","capuchino","cortado","latte_frio"]
INS=["pan_dulce","cafe","leche","avena"]
def dates(a,b):return [a+timedelta(days=k) for k in range((b-a).days+1)]
def bin30(h):
    x,m=map(int,h.split(":")[:2]);return 2*x+m//30
def band(k):return 0 if k<20 else 1 if k<26 else 2 if k<32 else 3
def write_table(path,name,rows):
    with path.open("w") as f:
        f.write(f"#1\ndouble {name}({len(rows)},{len(rows[0])})\n")
        for r in rows:f.write(" ".join(f"{float(x):.12g}" for x in r)+"\n")
def prepare(evidencia,out):
    out.mkdir(parents=True,exist_ok=True)
    p=leer(evidencia,"pos"); s=leer(evidencia,"sensor")
    inv=leer(evidencia,"inventario"); ped=leer(evidencia,"pedidos_insumos"); m=leer(evidencia,"muestra")
    entradas=defaultdict(int); cobertura=set()
    for r in s:
        d=date.fromisoformat(r["fecha"])
        if START<=d<=END:
            k=(d,bin30(r["hora"]));entradas[k]+=r["entradas"];cobertura.add(k)
    tickets=defaultdict(list)
    for r in p:
        d=date.fromisoformat(r["fecha"])
        if START<=d<=END:tickets[(d,r["ticket_id"])].append(r)
    qty=defaultdict(lambda:[0.]*8)
    price_sum=[0.]*5;price_n=[0.]*5
    outside=Counter()
    for (d,_),rs in tickets.items():
        # Pair at transaction level, time of first line. All POS channels retained.
        k=bin30(min(r["hora"] for r in rs)); q=Counter(); revenue=Counter()
        for r in rs:
            q[r["articulo"]]+=r["cantidad"];revenue[r["articulo"]]+=r["cantidad"]*r["precio_unitario"]
        pair=min(q["americano"],q["pan_dulce"])
        # pair, americano unmatched, pan unmatched, other black, dairy, oat, other food units, other food revenue
        vals=[pair,q["americano"]-pair,q["pan_dulce"]-pair,q["espresso"]+q["cafe_del_dia"],
              sum(q[a] for a in ARTS),q["latte_avena"],sum(q[a] for a in ["chapata","cuernito_jamon","gelatina_yogurt"]),
              sum(revenue[a] for a in ["chapata","cuernito_jamon","gelatina_yogurt"])]
        if (d,k) not in cobertura:outside[d.isoformat()]+=sum(vals[:7]);continue
        for j,x in enumerate(vals):qty[d,k][j]+=x
        if d<=TRAIN_END:
            for j,group in enumerate([["americano"],["pan_dulce"],["espresso","cafe_del_dia"],ARTS,["latte_avena"]]):
                price_sum[j]+=sum(revenue[a] for a in group);price_n[j]+=sum(q[a] for a in group)
    recep=defaultdict(Counter); counts={}; merma=defaultdict(Counter)
    for r in inv:
        d=date.fromisoformat(r["fecha"]);a=r["insumo"]
        if r["tipo"]=="compra":recep[d][a]+=r["cantidad"]
        elif r["tipo"]=="conteo":counts[d,a]=r["cantidad"]
        elif r["tipo"]=="merma":merma[d][a]+=r["cantidad"]
    sn=defaultdict(int);su=defaultdict(int)
    for r in m:
        d=date.fromisoformat(r["fecha"]);k=bin30(r["hora"])
        if START<=d<=VAL_END:
            assert (d,k) in cobertura
            sn[d,k]+=1;su[d,k]+=not r["pago_observado"]
    # Rates per entrant, by 4 time bands; calibrate on train only.
    rate=[]; pp=[]; pn=[]
    for b in range(4):
        keys=[(d,k) for d,k in cobertura if d<=TRAIN_END and band(k)==b]
        den=sum(entradas[t] for t in keys)
        rate.append([sum(qty[t][j] for t in keys)/den for j in range(8)])
        keys=[(d,k) for d,k in cobertura if d<=TRAIN_END and tramo(entradas[d,k])==b]
        n=sum(sn[t] for t in keys); u=sum(su[t] for t in keys)
        if n==0:raise ValueError("No hay grupos de entrenamiento en un tramo")
        pp.append(u/n);pn.append(n)
    prices=[s/n for s,n in zip(price_sum,price_n)]
    # Rows: time, entrants, open, receipts pan/cafe/milk/oat, sample groups, 8 base demand quantities
    # Validation receives observed purchases; campaign pan scheduled from weekday mean, drinks endogenous.
    def row(t,d,k,base,opened,rec,groups):
        return [(t+0.5)/N,base,int(opened),*(rec if k==0 else [0]*4),groups,*[base*r for r in rate[band(k)]]]
    validation=[]; ref=[]
    for j,d in enumerate(dates(VAL_START,VAL_END)):
        for k in range(N):
            t=j*N+k;base=entradas[d,k]; opened=(d,k) in cobertura
            validation.append(row(t,d,k,base,opened,[recep[d][a] for a in INS],sn[d,k]))
            vals=qty[d,k]
            ref.append(dict(step=t+1,fecha=d.isoformat(),franja=k,entradas=base,grupos=sn[d,k],sin_pago=su[d,k],
                panes=vals[0]+vals[2],cafe=vals[0]+vals[1]+vals[3]+vals[4]+vals[5],leche=vals[4],avena=vals[5]))
    forecast=[]
    for j,d in enumerate(dates(date(2025,1,31),date(2025,2,27))):
        same=[x for x in dates(START,END) if x.weekday()==d.weekday()]
        qpan=sum(recep[x]["pan_dulce"] for x in same)/len(same)
        for k in range(N):
            base=sum(entradas[x,k] for x in same)/len(same)
            opened=any((x,k) in cobertura for x in same)
            forecast.append(row(j*N+k,d,k,base,opened,[qpan,0,0,0],0))
    for mode,rows in [("validacion",validation),("futuro",forecast)]:
        # At sample step end, last input is current half-hour, no event coincident with sample.
        rows.insert(0,[0,*rows[0][1:]])
        write_table(out/(mode+".txt"),"datos",rows)
    with (out/"referencia.csv").open("w",newline="") as f:
        w=csv.DictWriter(f,fieldnames=list(ref[0]));w.writeheader();w.writerows(ref)
    def ini(corte):
        # Same expiry logic as prior model: only today's receipt can survive after close.
        result={"cafe0":counts[corte,"cafe"],"leche0":min(counts[corte,"leche"],recep[corte]["leche"]),
                "avena0":min(counts[corte,"avena"],recep[corte]["avena"]),
                "pan0":0}
        for key,a in [("pendLeche","leche"),("pendAvena","avena"),("pendCafe","cafe")]:
            for delta in (1,2):
                due=corte+timedelta(days=delta)
                result[key+str(delta)]=sum(r["cantidad_confirmada"] for r in ped
                    if date.fromisoformat(r["fecha"])<=corte and r["insumo"]==a and date.fromisoformat(r["fecha_prevista"])==due)
        return result
    summary={"train":[str(START),str(TRAIN_END)],"validacion":[str(VAL_START),str(VAL_END)],
             "tasas":rate,"p_sin_pago":pp,"n_train_por_tramo":pn,"precios":prices,
             "pos_fuera_cobertura":dict(outside),"inicial_val":ini(VAL_START-timedelta(days=1)),"inicial_futuro":ini(END)}
    (out/"insumos_operativa.json").write_text(json.dumps(summary,ensure_ascii=False,indent=2)+"\n")
    # Generate Modelica parameter wrappers with measured initial conditions and independent scenario controls.
    def numeric(x):return format(x,'.12g')
    def overrides(d):
        return ",".join(k+"="+numeric(v) for k,v in d.items())
    def arr(v):return "{"+",".join(map(numeric,v))+"}"
    base="pSinPago="+arr(pp)+",precios="+arr(prices)
    # Fixed grid rather than a probabilistic forecast. The forecast model is also run if empirical gate fails,
    # clearly labeled structural sensitivity, not a validated prediction.
    cases=[("Validacion",ini(VAL_START-timedelta(days=1)),"validacion.txt",True,0,0,0,1,0,0,0,1),
           ("ValidacionDosDias",ini(VAL_START-timedelta(days=1)),"validacion.txt",True,0,0,0,1,1,0,0,1)]
    # per response and uptake: A0, A1, A1+pan, for same exogenous profile; alternative bread shelf-life and congestion.
    for exp,inc,mig,add,new,life,cong,respaldo in [
        ("Bajo",0,0.5,0.10,0.0,0,0,1),("Medio",.10,.5,.25,.15,0,0,1),
        ("Alto",.25,1,.50,.30,0,0,1),("MedioVida2",.10,.5,.25,.15,1,0,1),
        ("MedioCarga",.10,.5,.25,.15,0,1,1),("MedioSinRespaldo",.10,.5,.25,.15,0,0,0),
        ("Nulo",0,0,0,0,0,0,1)]:
        for act,promo,pf in [("A0",0,1),("A1",1,1),("A1Pan",1,1.25)]:
            cases.append((exp+act,ini(END),"futuro.txt",False,inc*promo,mig*promo,add*promo,pf if exp!="Nulo" else 1,life,cong,new*promo,respaldo))
    manifest=[]
    with (out/"Casos.mo").open("w") as f:
        f.write("within ;\npackage Casos\n")
        for name,initial,file,val,inc,mig,add,pf,life,cong,new,respaldo in cases:
            f.write(f'  model {name}\n    extends Operativa(archivo="salida/{file}",replay={str(val).lower()},incremento={inc},migra={mig},agrega={add},factorPan={pf},vidaPan={life},impactoCarga={cong},nuevoPaquete={new},respaldoNuevo={respaldo},precioPaquete={80 if name.startswith("Nulo") else 56},'+base+","+overrides(initial)+");\n  end "+name+";\n")
            manifest.append(dict(name=name,validation=val,dias=14 if val else 28,inc=inc,migra=mig,agrega=add,factorPan=pf,vidaPan=life,congestion=cong,nuevoPaquete=new,respaldoNuevo=respaldo,precioPaquete=80 if name.startswith("Nulo") else 56,estado_inicial=initial))
        f.write("end Casos;\n")
    (out/"casos.json").write_text(json.dumps(manifest,indent=2)+"\n")
    with (out/"correr_operativa.mos").open("w") as f:
        f.write('loadModel(Modelica,{"4.0.0"}); getErrorString();\nloadFile("modelos/Operativa.mo"); getErrorString();\nloadFile("salida/Casos.mo"); getErrorString();\n')
        for c in manifest:
            n=c["name"];d=c["dias"]
            f.write(f'r:=simulate(Casos.{n},stopTime={d},numberOfIntervals={d*48},outputFormat="csv",fileNamePrefix="{n}"); r.messages; getErrorString();\n')
    return summary

if __name__=="__main__":
    a=argparse.ArgumentParser();a.add_argument("--evidencia",type=Path,default=Path(__file__).resolve().parents[2]/"evidencia")
    a.add_argument("--salida",type=Path,default=Path("salida"))
    x=a.parse_args();print(json.dumps(prepare(x.evidencia,x.salida),ensure_ascii=False,indent=2))
