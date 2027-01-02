"""Reducción finita de escenarios: aplica criterios explícitos a trayectorias existentes.
No genera mundos, no asigna probabilidades, no modifica el contrato matemático.
Ejecutar: python descubrir_escenarios.py /ruta/al/artefacto_descomprimido --salida resultado_descubrimiento.json
"""
import argparse
import csv
import hashlib
import json
from collections import defaultdict
from pathlib import Path

SHA = "9037dafe63fb8020710b96907369d674d1b7b27de6b69335effa5a630149128c"
C = {"pan": 12, "cafe": 200, "leche": 28, "avena": 42}
B, LMAX, EPS = 10000, 2000, 250
# Resultados de Neon, f8afcb6, para verificar la identidad económica, no para calibrarla.
G_NEON = {"Bajo": (-10745.62, -11961.34), "Medio": (-447.38, -449.04),
          "Alto": (8678.90, 8572.02), "MedioVida2": (43.42, 29.75),
          "MedioCarga": (-1156.47, -1168.40), "MedioSinRespaldo": (-690.95, -509.51)}
ACTIONS = ("A1", "A1+pan")
VARS = {"ingreso", "entradas", "cafeNoAtendido", "bebidasPorFaltaCafe",
        "bebidasPorFaltaLeche", "bebidasPorFaltaAvena", "paquetesRechazadosPan",
        "panNoAtendido"} | {f"{k}_{i}" for k in ("compras", "stock") for i in C}

def band(g):
    if g < -LMAX: return "perdida_supera_tolerancia"
    if g <= 0: return "no_ganancia_dentro_tolerancia"
    if g < EPS: return "ganancia_no_material"
    return "ganancia_material"

def sign(v):
    return 1 if v > 1e-6 else -1 if v < -1e-6 else 0

def read(root):
    path = root / "trayectorias.csv"
    h = hashlib.sha256()
    with path.open("rb") as f:
        while chunk := f.read(2**20): h.update(chunk)
    assert h.hexdigest() == SHA, "Se requiere el artefacto original, no otra corrida"
    daily = defaultdict(dict)
    with path.open(newline="", encoding="utf-8") as f:
        for r in csv.DictReader(f):
            if r["variable_id"] not in VARS: continue
            t = float(r["t"])
            if abs(t-round(t)) > 1e-9: continue
            key = (r["realization_id"],r["action_id"],int(round(t)))
            v = r["variable_id"]
            assert v not in daily[key]
            daily[key][v] = float(r["value"])
    with (root/"escenarios.csv").open(newline="",encoding="utf-8") as f:
        params = {r["realization_id"]:json.loads(r["parametros"]) for r in csv.DictReader(f)
                  if r["action_id"]=="A1" and r["diseno"]!="control_nulo"}
    assert set(params)==set(G_NEON)
    for rid in params:
        for a in ("A0",)+ACTIONS:
            for t in range(29): assert set(daily[rid,a,t]) == VARS
    return daily, params

def action(daily,rid,a):
    def diff(t,k): return daily[rid,a,t][k]-daily[rid,"A0",t][k]
    # Se restan las compras y se valora el stock útil de cierre de cada día a costo.
    # No se conoce el calendario de la pauta: no se le imputa un pago diario ficticio.
    r=[diff(t,"ingreso") for t in range(29)]
    m=[r[t]-r[0]-sum(c*(diff(t,"compras_"+k)-diff(0,"compras_"+k)
              -diff(t,"stock_"+k)+diff(0,"stock_"+k)) for k,c in C.items())
       for t in range(29)]
    dr=[r[t]-r[t-1] for t in range(1,29)]
    dm=[m[t]-m[t-1] for t in range(1,29)]
    cf=[daily[rid,a,t]["bebidasPorFaltaCafe"]-daily[rid,a,t-1]["bebidasPorFaltaCafe"]
        for t in range(1,29)]
    g=m[-1]-B
    assert abs(g-G_NEON[rid][ACTIONS.index(a)])<.015
    return dict(ganancia_neta=g,pauta_equilibrio=m[-1],clase_economica=band(g),
                entradas_extra=diff(28,"entradas"),bebidas_no_atendidas_extra=diff(28,"cafeNoAtendido"),
                cafe_no_atendido_extra=diff(28,"bebidasPorFaltaCafe"),
                paquetes_rechazados_pan_extra=diff(28,"paquetesRechazadosPan"),
                dias_ingreso_inferior=sum(x<-.5 for x in dr),
                dias_contribucion_pre_pauta_inferior=sum(x<-.5 for x in dm),
                dias_falta_cafe=sum(x>.01 for x in cf),peor_dia_ingreso=min(dr),
                contribucion_pre_pauta_semanal=[m[t] for t in (7,14,21,28)],
                contribucion_pre_pauta_diaria=m,ingreso_incremental_diario=dr,
                falta_cafe_diaria=cf)

def envelope(rows,key):
    return [min(r[key] for r in rows), max(r[key] for r in rows)]

def groups(rows,key):
    d=defaultdict(list)
    for rid,r in rows.items(): d[key(r)].append(rid)
    return list(d.values())

def dynamic_signature(r):
    # Igualdad de la secuencia de episodios diarios, no solo de sus totales.
    return action_signature(r["A1"])

def action_signature(a):
    return (tuple(map(sign,a["contribucion_pre_pauta_semanal"])),
            tuple(x<-.5 for x in a["ingreso_incremental_diario"]),
            tuple(x>.01 for x in a["falta_cafe_diaria"]))

def final_signature(r):
    return dynamic_signature(r)+tuple(r[a]["clase_economica"] for a in ACTIONS)

def summary(rows,member):
    return {"miembros":member,
            "rangos":{a:{k:envelope([rows[r][a] for r in member],k) for k in
              ("ganancia_neta","pauta_equilibrio","dias_ingreso_inferior","dias_falta_cafe",
               "bebidas_no_atendidas_extra","cafe_no_atendido_extra","paquetes_rechazados_pan_extra","peor_dia_ingreso")}
              for a in ACTIONS},
            "efecto_pan_rango":envelope([rows[r] for r in member],"efecto_pan"),
            "trayectoria_semanal_rango":{a:[
                [min(rows[r][a]["contribucion_pre_pauta_semanal"][i] for r in member),
                 max(rows[r][a]["contribucion_pre_pauta_semanal"][i] for r in member)] for i in range(4)] for a in ACTIONS}}

def coverage(member,match):
    overlap=len(set(member)&set(match))
    return {"coverage":overlap/len(member),"density":overlap/len(match),"predichos":match}

def main(root,out):
    daily,params=read(root)
    rows={rid:{a:action(daily,rid,a) for a in ACTIONS} for rid in params}
    for rid,r in rows.items():
        r["parametros"]=params[rid]
        r["efecto_pan"]=r["A1+pan"]["ganancia_neta"]-r["A1"]["ganancia_neta"]
    dyn=groups(rows,dynamic_signature)
    fin=groups(rows,final_signature)
    estricto=groups(rows,lambda r:final_signature(r)+action_signature(r["A1+pan"]))
    # Regiones interpretables DISCOVERED sobre la malla (no causalidad estimada).
    # inc por sí sola reproduce las clases temporales; variables correlacionadas también pueden hacerlo.
    rule_fields=("inc","agrega","nuevoPaquete","migra","vidaPan","congestion","respaldoNuevo")
    equivalent=[k for k in rule_fields if {frozenset(g) for g in groups(rows,lambda r:r["parametros"][k])}
                =={frozenset(g) for g in dyn}]
    assert "inc" in equivalent
    rules=[]
    for mem in fin:
        p=params[mem[0]]
        fields={"inc":p["inc"]}
        if p["inc"]==.1: fields["vidaPan"]=p["vidaPan"]
        match=[rid for rid,q in params.items() if all(q[k]==v for k,v in fields.items())]
        rules.append({"miembros":mem,"regla":fields,**coverage(mem,match)})
    assert all(r["coverage"]==r["density"]==1 for r in rules)
    # Prueba de fidelidad de la compresión: 6/6 retenidos, sin cambio de clase ni de extremos.
    assert sorted(r for g in fin for r in g)==sorted(rows)
    for group in fin: assert len({final_signature(rows[r]) for r in group})==1
    assert len(estricto)==5 and len(fin)==4 and len(dyn)==3
    sums=[summary(rows,g) for g in fin]
    for a in ACTIONS:
        for k in sums[0]["rangos"][a]:
            assert [min(s["rangos"][a][k][0] for s in sums),max(s["rangos"][a][k][1] for s in sums)]==envelope([r[a] for r in rows.values()],k)
    # Sensibilidad a preferencias: variar umbrales NO simula nuevos mundos.
    sens=[]
    for b in (9000,10000,11000):
        for eps in (0,250,500):
            def cls(g):
                z=g+B-b
                return "sobre_tolerancia" if z<-LMAX else "no_ganancia" if z<=0 else "no_material" if z<eps else "material"
            gs=groups(rows,lambda r:dynamic_signature(r)+tuple(cls(r[a]["ganancia_neta"]) for a in ACTIONS))
            sens.append({"pauta":b,"epsilon":eps,"clases":gs})
    result={"origen_sha256":SHA,"costos":C,"pauta":B,"L_max":LMAX,"epsilon":EPS,
            "realizaciones":rows,"clases_dinamicas":[summary(rows,g) for g in dyn],
            "clases_finales":sums,"clases_estrictas_ambas_acciones":[summary(rows,g) for g in estricto],"reglas":rules,"ejes_equivalentes_dinamica":equivalent,
            "sensibilidad_preferencias":sens,"cobertura_diseno":len(rows),"es_probabilidad":False,
            "avances_SDSC":0}
    out.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(json.dumps({"dinamicas":dyn,"finales":fin,"estrictas":estricto,"reglas":rules,"ejes_equivalentes":equivalent,
       "sensibilidad":[(s["pauta"],s["epsilon"],len(s["clases"])) for s in sens]},ensure_ascii=False,indent=2))

if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("artefacto",type=Path)
    p.add_argument("--salida",type=Path,default=Path("resultado_descubrimiento.json"));a=p.parse_args()
    main(a.artefacto,a.salida)
