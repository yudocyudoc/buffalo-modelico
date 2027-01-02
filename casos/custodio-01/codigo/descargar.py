"""Autoriza y guarda todas las fuentes históricas por la API. Uso: SDSC_URL=... SDSC_TOKEN=... python descargar.py CARPETA"""
import gzip, json, os, sys, urllib.request
from pathlib import Path
U,K=os.environ["SDSC_URL"].rstrip("/"),os.environ["SDSC_TOKEN"];O=urllib.request.build_opener(urllib.request.ProxyHandler({})) if "127.0.0.1" in U else urllib.request.build_opener()
def api(ruta,cuerpo=None,metodo=None):
    d=None if cuerpo is None else json.dumps(cuerpo).encode();r=urllib.request.Request(U+ruta,data=d,method=metodo or ("POST" if d else "GET"),headers={"Authorization":"Bearer "+K,"Content-Type":"application/json"})
    with O.open(r,timeout=1200) as x:return json.loads(x.read())
if __name__=="__main__":
    D=Path(sys.argv[1]);D.mkdir(parents=True,exist_ok=True);e=api("/estado")
    for f in sorted(e["tarifas"]):
        if f not in e["autorizadas"]:
            if f in e["prospectivas"]:continue                                  # se reservan antes de avanzar: POST /medir/{f} {"dias":28,"desde":7,"hasta":20}
            api("/medir/"+f,metodo="POST")
        o=api("/datos/"+f);(D/f"{f}.json.gz").write_bytes(gzip.compress(json.dumps(o,ensure_ascii=False).encode(),9,mtime=0));print(f,len(o))
