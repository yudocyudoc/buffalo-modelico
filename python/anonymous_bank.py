"""Lectura mínima de Anonymous Bank 1999. No conserva identificadores ni nombres."""
import hashlib, io, os, re, urllib.request, zipfile
from pathlib import Path
import numpy as np
import pandas as pd

URLS={
    "January":("https://serveng.technion.ac.il/files/Homeworks/callcenterdata/JanuaryTxt.ZIP",
               "https://www.math-stat.unibe.ch/unibe/portal/fak_naturwis/a_dept_math/a_dept_ms/content/e237483/e237655/e237803/e237840/e237842/files237844/January.txt_ger.zip"),
    "February":("https://serveng.technion.ac.il/files/Homeworks/callcenterdata/FebruaryTxt.ZIP",
                "https://www.math-stat.unibe.ch/unibe/portal/fak_naturwis/a_dept_math/a_dept_ms/content/e237483/e237655/e237803/e237840/e237842/files237845/February.txt_ger.zip")
}
def segundos(x):
    if not re.fullmatch(r"\d{1,2}:\d{2}:\d{2}",x):return None
    h,m,s=map(int,x.split(":"))
    return h*3600+m*60+s if 0<=h<=23 and 0<=m<60 and 0<=s<60 else None

def intervalo(inicio,fin,duracion):
    a,b=segundos(inicio),segundos(fin)
    if a is None or b is None or a==0:return None
    if b<a:b+=86400
    try:d=float(duracion)
    except ValueError:return None
    # No imputar una espera discrepante; tolerancia de 2 segundos declarada.
    if abs((b-a)-d)>2 or d<0:return None
    return a,b

def parsear(texto):
    filas=[]; mal=0; encabezados=0
    for l in texto.splitlines():
        x=l.split()
        if not x:continue
        if x[0].lower().startswith("vru") or x[0].lower()=="line":
            encabezados+=1;continue
        if len(x)<17 or not re.fullmatch(r"\d{6}",x[5]):
            mal+=1;continue
        outcome=x[12].upper()
        if outcome not in ("AGENT","HANG","PHANTOM"):
            mal+=1;continue
        q=intervalo(x[9],x[10],x[11])
        s=intervalo(x[13],x[14],x[15]) if outcome=="AGENT" else None
        filas.append(dict(fecha=x[5],resultado=outcome,tipo=x[4],
                     q_declarada=segundos(x[9]) not in (None,0),
                     q_in=q[0] if q else np.nan,q_out=q[1] if q else np.nan,
                     s_in=s[0] if s else np.nan,s_out=s[1] if s else np.nan))
    df=pd.DataFrame(filas)
    if df.empty:raise ValueError("No se pudo leer el esquema original de 17 columnas")
    assert mal<=max(2,len(df)*.001),(mal,len(df),"Revisar formato, no continuar silenciosamente")
    df["fecha"]=pd.to_datetime(df.fecha,format="%y%m%d",errors="raise")
    return df,dict(registros=len(df),lineas_invalidas=mal,encabezados=encabezados)

def leer_mes(mes):
    local=os.environ.get("BUFFALO_"+mes.upper()+"_ZIP")
    opciones=[local] if local else URLS[mes]
    errores=[]
    for u in opciones:
        try:
            if local:raw=Path(local).read_bytes()
            else:
                req=urllib.request.Request(u,headers={"User-Agent":"Buffalo research notebook"})
                with urllib.request.urlopen(req,timeout=60) as f:raw=f.read()
            with zipfile.ZipFile(io.BytesIO(raw)) as z:
                files=[n for n in z.namelist() if n.lower().endswith((".txt",".dat",".csv")) and not n.startswith("__MACOSX/")]
                assert len(files)==1,files
                txt=z.read(files[0]).decode("latin-1")
            df,meta=parsear(txt)
            esperado={"January":1,"February":2}[mes]
            assert df.fecha.dt.year.eq(1999).all() and df.fecha.dt.month.eq(esperado).all()
            meta.update(mes=mes,fuente=u,sha256=hashlib.sha256(raw).hexdigest(),
                        phantom=int(df.resultado.eq("PHANTOM").sum()),
                        q_invalidas=int((df.q_declarada & df.q_in.isna() & df.resultado.ne("PHANTOM")).sum()),
                        servicio_invalido=int((df.resultado.eq("AGENT") & df.s_in.isna()).sum()))
            return df,meta
        except Exception as e:errores.append(str(e))
    raise RuntimeError(f"No se pudo descargar/leer {mes}. Descarga el ZIP original y define BUFFALO_{mes.upper()}_ZIP con su ruta en Colab. {errores}")

EDGES=np.arange(8*3600,12*3600+1,300)
def conteo(x,edges):
    # Eventos (izquierda, derecha]; estado en los bordes después de eventos simultáneos.
    x=np.sort(np.asarray(x,dtype=float))
    return np.diff(np.searchsorted(x,edges,side="right"))
def stock(a,b,edges):
    a,b=np.asarray(a,dtype=float),np.asarray(b,dtype=float)
    ok=np.isfinite(a)&np.isfinite(b)
    a,b=a[ok],b[ok]
    inst=(np.searchsorted(np.sort(a),edges,side="right")-
          np.searchsorted(np.sort(b),edges,side="right"))
    area=np.maximum(0,np.minimum(b[:,None],edges[None,1:])-
                        np.maximum(a[:,None],edges[None,:-1])).sum(axis=0)
    return inst,area/np.diff(edges)

def reconstruir(df,edges=EDGES):
    # La muestra son registros, no personas únicas. Días domingo-jueves.
    d=df[df.resultado.ne("PHANTOM") & df.fecha.dt.dayofweek.isin([6,0,1,2,3])]
    filas=[]
    for fecha,g in d.groupby("fecha"):
        q=g[g.q_in.notna()]; serv=g[g.s_in.notna()]
        n,medio=stock(q.q_in,q.q_out,edges)
        busy,bmed=stock(serv.s_in,serv.s_out,edges)
        entra=conteo(q.q_in,edges)
        atend=conteo(q.loc[q.resultado.eq("AGENT"),"q_out"],edges)
        aband=conteo(q.loc[q.resultado.eq("HANG"),"q_out"],edges)
        np.testing.assert_array_equal(n[1:]-n[:-1],entra-atend-aband)
        assert np.all(n>=0) and np.all(busy>=0)
        for j in range(len(edges)-1):
            filas.append(dict(fecha=fecha,bin=j,minuto=(edges[j]-edges[0])/60,
                 q0=n[j],q1=n[j+1],qmean=medio[j],entradas=entra[j],
                 atendidas_cola=atend[j],abandonos=aband[j],ocupacion=bmed[j],
                 servicios_iniciados=conteo(serv.s_in,edges)[j],
                 servicios_terminados=conteo(serv.s_out,edges)[j]))
    return pd.DataFrame(filas)
