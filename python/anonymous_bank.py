"""Lectura mínima de Anonymous Bank 1999. No conserva identificadores ni nombres."""
import hashlib, io, os, re, urllib.request, zipfile
from functools import lru_cache
from pathlib import Path
import numpy as np
import pandas as pd

URLS={
    "May":("https://serveng.technion.ac.il/files/Homeworks/callcenterdata/MayTxt.ZIP",
               "https://www.math-stat.unibe.ch/unibe/portal/fak_naturwis/a_dept_math/a_dept_ms/content/e237483/e237655/e237803/e237840/e237842/files285545/May.txt_ger.zip"),
    "November":("https://serveng.technion.ac.il/files/Homeworks/callcenterdata/NovemberTxt.ZIP",
               "https://www.math-stat.unibe.ch/unibe/portal/fak_naturwis/a_dept_math/a_dept_ms/content/e237483/e237655/e237803/e237840/e237842/files237853/November.txt_ger.zip"),
    "April":("https://serveng.technion.ac.il/files/Homeworks/callcenterdata/AprilTxt.ZIP",
               "https://www.math-stat.unibe.ch/unibe/portal/fak_naturwis/a_dept_math/a_dept_ms/content/e237483/e237655/e237803/e237840/e237842/files237847/April.txt_ger.zip"),
    "October":("https://serveng.technion.ac.il/files/Homeworks/callcenterdata/OctoberTxt.ZIP",
               "https://www.math-stat.unibe.ch/unibe/portal/fak_naturwis/a_dept_math/a_dept_ms/content/e237483/e237655/e237803/e237840/e237842/files237852/October.txt_ger.zip"),
    "March":("https://serveng.technion.ac.il/files/Homeworks/callcenterdata/MarchTxt.ZIP",
               "https://www.math-stat.unibe.ch/unibe/portal/fak_naturwis/a_dept_math/a_dept_ms/content/e237483/e237655/e237803/e237840/e237842/files237846/March.txt_ger.zip"),
    "June":("https://serveng.technion.ac.il/files/Homeworks/callcenterdata/JuneTxt.ZIP",
               "https://www.math-stat.unibe.ch/unibe/portal/fak_naturwis/a_dept_math/a_dept_ms/content/e237483/e237655/e237803/e237840/e237842/files237848/June.txt_ger.zip"),
    "September":("https://serveng.technion.ac.il/files/Homeworks/callcenterdata/SeptemberTxt.ZIP",
               "https://www.math-stat.unibe.ch/unibe/portal/fak_naturwis/a_dept_math/a_dept_ms/content/e237483/e237655/e237803/e237840/e237842/files237851/September.txt_ger.zip"),
    "December":("https://serveng.technion.ac.il/files/Homeworks/callcenterdata/DecemberTxt.ZIP",
               "https://www.math-stat.unibe.ch/unibe/portal/fak_naturwis/a_dept_math/a_dept_ms/content/e237483/e237655/e237803/e237840/e237842/files237854/December.txt_ger.zip"),
    "January":("https://serveng.technion.ac.il/files/Homeworks/callcenterdata/JanuaryTxt.ZIP",
               "https://www.math-stat.unibe.ch/unibe/portal/fak_naturwis/a_dept_math/a_dept_ms/content/e237483/e237655/e237803/e237840/e237842/files237844/January.txt_ger.zip"),
    "February":("https://serveng.technion.ac.il/files/Homeworks/callcenterdata/FebruaryTxt.ZIP",
                "https://www.math-stat.unibe.ch/unibe/portal/fak_naturwis/a_dept_math/a_dept_ms/content/e237483/e237655/e237803/e237840/e237842/files237845/February.txt_ger.zip")
}
def segundos(x):
    if re.fullmatch(r"\d{6}",x):x=x[:2]+":"+x[2:4]+":"+x[4:]
    if not re.fullmatch(r"\d{1,2}:\d{2}:\d{2}",x):return None
    h,m,s=map(int,x.split(":"))
    return h*3600+m*60+s if 0<=h<=23 and 0<=m<60 and 0<=s<60 else None

def intervalo(inicio,fin,duracion):
    a,b=segundos(inicio),segundos(fin)
    if a is None or b is None or a==0:return None
    if b<a:b+=86400
    try:d=float(duracion.replace(",","."))
    except ValueError:return None
    # No imputar una espera discrepante; tolerancia de 2 segundos declarada.
    if not np.isfinite(d) or abs((b-a)-d)>2 or d<0:return None
    return a,b

@lru_cache(maxsize=4096)
def fecha_registro(s,mes=None):
    s=s.strip()
    candidatos=[]
    formatos=["%y%m%d","%Y%m%d","%Y-%m-%d","%d.%m.%Y","%d.%m.%y",
              "%d/%m/%Y","%m/%d/%Y","%d/%m/%y","%m/%d/%y","%Y/%m/%d"]
    from datetime import datetime
    for f in formatos:
        try:d=datetime.strptime(s,f)
        except ValueError:continue
        if d.year==1999 and (mes is None or d.month==mes) and d not in candidatos:
            candidatos.append(d)
    if len(candidatos)!=1:raise ValueError("Fecha no reconocida o ambigua")
    return candidatos[0]

CAMPOS={
    "vruentry":("vruentry",),
    "fecha":("date","fecha"),"tipo":("type","tipo","calltype"),
    "resultado":("outcome","resultado"),
    "qstart":("qstart","queuestart","queueentry"),
    "qexit":("qexit","queueexit","queueend"),
    "qtime":("qtime","queuetime","queueduration"),
    "serstart":("serstart","servicestart","serviceentry"),
    "serexit":("serexit","serviceexit","serviceend"),
    "sertime":("sertime","servicetime","serviceduration")
}
POS={"vruentry":6,"fecha":5,"tipo":4,"resultado":12,"qstart":9,"qexit":10,
     "qtime":11,"serstart":13,"serexit":14,"sertime":15}
def normal(s):return re.sub(r"[^a-z0-9]","",s.lower())
def columnas(cab):
    nombres=[normal(x) for x in cab]
    mapa={}
    for k,alias in CAMPOS.items():
        indices=[i for i,n in enumerate(nombres) if n in alias]
        if len(indices)!=1:return None
        mapa[k]=indices[0]
    return mapa

def parsear(texto,mes=None):
    import csv,shlex
    lineas=[l for l in texto.lstrip("\ufeff").splitlines() if l.strip()]
    if not lineas:raise ValueError("Archivo vacío")
    # Berna puede exportar una tabla R: encabezados con comillas, delimitadores
    # explícitos, nombres con puntos y columna adicional día de semana/índice.
    def separar(l,modo):
        if modo=="espacios":return shlex.split(l,comments=False,posix=True)
        return next(csv.reader([l],delimiter=modo,skipinitialspace=True))
    elegido=None
    for modo in ["\t",";",",","espacios"]:
        if len(modo)!=1 and modo!="espacios":continue
        try:cab=separar(lineas[0],modo)
        except (ValueError,csv.Error):continue
        mapa=columnas(cab)
        if mapa is not None:
            elegido=(modo,cab,mapa,True);break
    if elegido is None:
        # Original sin encabezado: solo aceptar posiciones documentadas y
        # comprobar fecha y resultado en la primera fila.
        for modo in ["\t",";",",","espacios"]:
            try:
                x=separar(lineas[0],modo)
                if len(x)<17:continue
                fecha_registro(x[5],mes)
                if x[12].strip().upper() not in ("AGENT","HANG","PHANTOM"):continue
                elegido=(modo,[],POS,False);break
            except (ValueError,csv.Error,IndexError):continue
    if elegido is None:
        # Solo metadatos seguros: no incluir filas de llamadas ni identificadores.
        raise ValueError("Encabezado/formato no reconocido. Longitud primera línea: "
                         +str(len(lineas[0]))+"; campos por tabulador/coma/espacio: "
                         +str([len(lineas[0].split(sep)) for sep in ["\t",",",None]]))
    modo,cab,mapa,encabezado=elegido
    filas=[];mal=0
    for l in lineas[int(encabezado):]:
        try:
            x=separar(l,modo)
            # read.table/write.table de R: nombres de fila adicionales sin título.
            offset=0
            if encabezado:
                if len(x)==len(cab)+1 and re.fullmatch(r"\d+",x[0].strip()):offset=1
                elif len(x)!=len(cab):raise ValueError("Número de columnas")
            def v(k):return x[mapa[k]+offset].strip().strip('"')
            fecha=fecha_registro(v("fecha"),mes)
            outcome=v("resultado").upper()
            if outcome not in ("AGENT","HANG","PHANTOM"):raise ValueError("Resultado")
            q=intervalo(v("qstart"),v("qexit"),v("qtime"))
            s=intervalo(v("serstart"),v("serexit"),v("sertime")) if outcome=="AGENT" else None
            q_declarada=v("qstart") not in ("","NA","N/A","0","00:00:00","000000","0:00:00")
            filas.append(dict(fecha=fecha,resultado=outcome,tipo=v("tipo"),
                        vru_in=segundos(v("vruentry")),q_declarada=q_declarada,q_in=q[0] if q else np.nan,q_out=q[1] if q else np.nan,
                        s_in=s[0] if s else np.nan,s_out=s[1] if s else np.nan))
        except (ValueError,IndexError,csv.Error):mal+=1
    df=pd.DataFrame(filas)
    if df.empty:raise ValueError("Columnas reconocidas, pero no se encontró una fila válida")
    if mal>max(2,len(df)*.001):
        raise ValueError(f"Filas rechazadas: {mal} de {mal+len(df)}; revisar formato")
    df["fecha"]=pd.to_datetime(df.fecha,errors="raise")
    return df,dict(registros=len(df),lineas_invalidas=mal,encabezados=int(encabezado),
                   formato=repr(modo),columnas_identificadas=list(mapa))

def leer_mes(mes):
    local=os.environ.get("BUFFALO_"+mes.upper()+"_ZIP")
    opciones=[local] if local else tuple(reversed(URLS[mes]))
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
            esperado={"January":1,"February":2,"March":3,"June":6,"September":9,"December":12,"April":4,"October":10,"May":5,"November":11}[mes]
            df,meta=parsear(txt,esperado)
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
