"""Preparación de datos y contraste descriptivo; no simula la respuesta comercial."""
import argparse
import collections as c
import csv
import datetime as dt
import gzip
import json
from pathlib import Path

BEBIDAS = {"americano", "espresso", "cafe_del_dia", "latte", "cortado",
           "capuchino", "latte_frio", "latte_avena"}
PAN = "pan_dulce"
INICIO = dt.date(2024, 1, 1)
FIN = dt.date(2025, 1, 30)
PERIODOS = {"2024": ("2024-01-01", "2024-12-31"),
            "enero_politica": ("2025-01-05", "2025-01-30")}

def leer(evidencia, nombre):
    with gzip.open(evidencia / (nombre + ".json.gz"), "rt", encoding="utf8") as f:
        return json.load(f)

def media(a):
    return sum(a) / len(a) if a else None

def media_hora(r):
    h, m = map(int, r["hora"].split(":")[:2])
    return r["fecha"], h * 2 + m // 30

def tramo(n):
    return 0 if n <= 6 else 1 if n <= 10 else 2 if n <= 15 else 3

def preparar(evidencia, salida):
    salida.mkdir(parents=True, exist_ok=True)
    dias = {(INICIO + dt.timedelta(days=j)).isoformat(): c.Counter()
            for j in range((FIN - INICIO).days + 1)}
    folios = c.defaultdict(list)
    for r in leer(evidencia, "pos"):
        dias[r["fecha"]]["filas_pos"] += 1
        folios[(r["fecha"], r["ticket_id"])].append(r)
        if r["articulo"] == PAN:
            dias[r["fecha"]]["venta"] += r["cantidad"]
    for r in leer(evidencia, "inventario"):
        if r["insumo"] == PAN:
            if r["unidad"] != "pieza":
                # No convertir unidades desconocidas; piezas y pzas son las etiquetas permitidas.
                if r["unidad"] not in {"piezas", "pza", "pzas"}:
                    raise ValueError(f"Unidad de pan inesperada: {r['unidad']}")
            dias[r["fecha"]][r["tipo"]] += r["cantidad"]
            dias[r["fecha"]]["fila_" + r["tipo"]] += 1
    for (fecha, _), rs in folios.items():
        arts = {r["articulo"] for r in rs}
        if PAN in arts and arts & BEBIDAS:
            dias[fecha]["folios_bebida_pan"] += 1
            dias[fecha]["importe_total_folios_bebida_pan"] += sum(
                r["cantidad"] * r["precio_unitario"] for r in rs)
            dias[fecha]["importe_bebida_pan"] += sum(
                r["cantidad"] * r["precio_unitario"] for r in rs
                if r["articulo"] in BEBIDAS | {PAN})
        if "americano" in arts and PAN in arts:
            a = sum(r["cantidad"] for r in rs if r["articulo"] == "americano")
            b = sum(r["cantidad"] for r in rs if r["articulo"] == PAN)
            dias[fecha]["folios_americano_pan"] += 1
            dias[fecha]["pares_americano_pan"] += min(a, b)
        if arts == {"americano"}:
            dias[fecha]["folios_americano_solo"] += 1
    campos = ["fecha", "compra", "venta", "merma", "fila_compra", "fila_merma",
              "fila_conteo", "filas_pos", "residual", "folios_bebida_pan",
              "importe_total_folios_bebida_pan", "importe_bebida_pan",
              "folios_americano_pan", "pares_americano_pan", "folios_americano_solo"]
    filas = []
    for fecha, d in dias.items():
        if d["fila_compra"] == 0 or d["filas_pos"] == 0:
            raise ValueError(f"Sin compra o registro POS de jornada: {fecha}")
        f = {"fecha": fecha, **{k: d[k] for k in campos[1:]}}
        f["residual"] = d["compra"] - d["venta"] - d["merma"]
        filas.append(f)
    with (salida / "pan_diario.csv").open("w", encoding="utf8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=campos); w.writeheader(); w.writerows(filas)
    # Entrada diaria a Modelica. La merma sin fila es cero registrado, NO cero físico.
    # La compra y venta son tasas medias por día solo para reconstruir el balance diario,
    # no para inferir horas de llegada, agotamiento o cola.
    with (salida / "pan_modelica.txt").open("w", encoding="utf8") as f:
        f.write(f"#1\ndouble pan({len(filas)+1},4)\n")
        for j, r in enumerate(filas):
            f.write(f"{j} {r['compra']} {r['venta']} {r['merma']}\n")
        f.write(f"{len(filas)} 0 0 0\n")
    resumen = {}
    for k,(a,b) in PERIODOS.items():
        v = [r for r in filas if a <= r["fecha"] <= b]
        n = len(v)
        sums = {q: sum(r[q] for r in v) for q in campos[1:]}
        resumen[k] = {"dias":n, "totales":sums,
                      "media_diaria":{q:sums[q]/n for q in
                        ("compra","venta","merma","residual","folios_bebida_pan",
                         "pares_americano_pan","folios_americano_solo")},
                      "dias_sin_merma_registrada":sum(r["merma"]==0 for r in v),
                      "dias_compra_igual_venta":sum(r["compra"]==r["venta"] for r in v),
                      "dias_residual_positivo":sum(r["residual"]>0 for r in v),
                      "dias_residual_negativo":sum(r["residual"]<0 for r in v),
                      "dias_conteo_pan":sum(r["fila_conteo"]>0 for r in v),
                      "importe_medio_folio_bebida_pan":sums["importe_total_folios_bebida_pan"]/sums["folios_bebida_pan"],
                      "importe_medio_lineas_bebida_pan":sums["importe_bebida_pan"]/sums["folios_bebida_pan"]}
    entradas = c.defaultdict(int)
    for r in leer(evidencia,"sensor"):
        entradas[media_hora(r)] += r["entradas"]
    grupos=c.defaultdict(list)
    for r in leer(evidencia,"muestra"):
        if media_hora(r) not in entradas:
            raise ValueError(f"Muestra no emparejada: {r['fecha']} {r['hora']}")
        n=entradas[media_hora(r)]
        if not isinstance(r["pago_observado"],bool):
            raise ValueError("Pago observado debe ser booleano")
        grupos[tramo(n)].append(r)
    resumen["muestra"]=[{"tramo":label,"grupos":len(v),
        "sin_pago":sum(not r["pago_observado"] for r in v),
        "fraccion_sin_pago":media([not r["pago_observado"] for r in v]),
        "espera_media_compradores_min":media([r["espera_min"] for r in v
            if r["pago_observado"] and r["espera_min"] is not None])}
        for j,label in enumerate(("0–6","7–10","11–15","16+")) for v in [grupos[j]]]
    surtido=leer(evidencia,"muestra_surtido")
    resumen["surtido_pan"]={}
    for etiqueta, v in [("enero_muestra",surtido),("politica_muestra",[r for r in surtido if r["fecha"]>="2025-01-05"])]:
        faltantes=[r for r in v if PAN in r["agotados"].split(";")]
        resumen["surtido_pan"][etiqueta]={"grupos_muestreados":len(v),
            "grupos_con_pan_agotado_registrado":len(faltantes),
            "dias_con_pan_agotado_registrado":dict(c.Counter(r["fecha"] for r in faltantes)),
            "grupos_con_pan_agotado_sin_pago_observado":sum(not r["pago_observado"] for r in faltantes)}
    resumen["entrevista"] = leer(evidencia, "entrevista")
    (salida/"evidencia_resumen.json").write_text(json.dumps(resumen,ensure_ascii=False,indent=2)+"\n",encoding="utf8")
    return resumen

if __name__ == "__main__":
    a=argparse.ArgumentParser()
    a.add_argument("--evidencia",type=Path,default=Path(__file__).resolve().parents[2]/"evidencia")
    a.add_argument("--salida",type=Path,default=Path("salida"))
    args=a.parse_args()
    preparar(args.evidencia,args.salida)
