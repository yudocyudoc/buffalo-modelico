"""Enciende el custodio de SDSC en esta máquina, sin mostrar el mundo elegido.
  python custodio.py elegir  RUTA_SDSC CARPETA   elige familias y semilla al azar y guarda la configuración, sin imprimirla
  python custodio.py servir  RUTA_SDSC CARPETA   http://127.0.0.1:8011; la sesión queda en CARPETA/sesion.sqlite y se puede reanudar
CARPETA contiene la configuración del mundo y el token: no subirla al repositorio ni leerla quien investiga."""
import contextlib, importlib, io, json, os, secrets, shutil, sys, tempfile
from pathlib import Path
orden,ruta,A=sys.argv[1],Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve();A.mkdir(parents=True,exist_ok=True);sys.path.insert(0,str(ruta));os.chdir(ruta)
from sdsc.prueba import Sesion, servidor
PUNTOS,AVANCES=1000,12                                                       # de sobra: todas las fuentes abiertas
if orden=="elegir":
    g=importlib.import_module("sdsc.generar_surtido");uno=lambda L:[secrets.choice(list(L))];sal=A/"privado";shutil.rmtree(sal,ignore_errors=True)
    with contextlib.redirect_stdout(io.StringIO()),contextlib.redirect_stderr(io.StringIO()):
        g.construir("casos",uno(g.ESCENARIOS),secrets.randbelow(10**6)+1,str(sal),uno(g.CLIENTELA),uno(g.LLEGADAS),uno(g.SERVICIO),uno(g.DETERIORO),uno(g.ABASTO));F=sorted(sal.rglob("*.json"));e=None
        for p in secrets.SystemRandom().sample(F,len(F)):
            try:r=Sesion(json.loads(p.read_text(encoding="utf-8")),os.path.join(tempfile.mkdtemp(),"x.sqlite"),presupuesto=PUNTOS,cupo=AVANCES).resumen();e=p;break
            except Exception:continue
    if e is None:raise SystemExit("Ninguna configuración sirvió: repetir.")
    (A/"elegido").write_text(str(e));(A/"clave").write_text(secrets.token_hex(24));(A/"clave").chmod(0o600);print("Listo. Fuentes disponibles:",len(r["tarifas"]))
else:
    p=A/(A/"elegido").read_text()                                            # relativa a CARPETA, o absoluta
    if not (A/"clave").exists():(A/"clave").write_text(secrets.token_hex(24));(A/"clave").chmod(0o600)
    servidor(Sesion(json.loads(p.read_text(encoding="utf-8")),str(A/"sesion.sqlite"),presupuesto=PUNTOS,cupo=AVANCES),(A/"clave").read_text(),8011).serve_forever()
