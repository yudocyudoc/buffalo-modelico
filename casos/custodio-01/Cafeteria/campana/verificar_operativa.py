"""Comprueba invariantes y reporta puertas empíricas; no simula ni reajusta."""
import csv,json,math,argparse
from pathlib import Path
def read_run(out,c):
    f=out/(c["name"]+"_res.csv")
    rows={}
    with f.open()as s:
        for r in csv.DictReader(s):
            step=int(round(float(r["paso"])))
            rows[step]=r
    assert set(rows)==set(range(c["dias"]*48+1)),c["name"]
    assert max(rows)==c["dias"]*48,(c["name"],max(rows))
    for k,r in rows.items():
        assert abs(num(r,"cafeNoAtendido")-sum(num(r,x) for x in FALTANTES))<1e-5,(c["name"],k)
        for i in range(1,5):
            assert abs(float(r[f"errorBalance[{i}]"]))<1e-5,(c["name"],k,r[f"errorBalance[{i}]"])
            assert float(r[f"stock[{i}]"])>=-1e-6
    return rows
def num(r,k):
    v=float(r[k]);assert math.isfinite(v),(k,v);return v
FALTANTES=["bebidasPorFaltaCafe","bebidasPorFaltaLeche","bebidasPorFaltaAvena","paquetesRechazadosPan"]
def metrics(r):
    keys=["entradas","ingreso","ingresoLineal","ventaPan","ventaCafe","ventaLeche","ventaAvena","paquetes",
          "paquetesMigrados","paquetesAgregados","paquetesNuevos","panNoAtendido","cafeNoAtendido","diasPanAgotadoProxy",
          "gruposMuestra","sinPagoMuestra","gruposAlta","sinPagoAlta"]
    d={k:num(r,k) for k in keys+FALTANTES}
    for a in ["compras","consumo","merma","stock"]:
        d[a]=[num(r,f"{a}[{i}]")for i in range(1,5)]
    assert abs(d["paquetes"]-sum(d[k]for k in ["paquetesMigrados","paquetesAgregados","paquetesNuevos"]))<1e-6
    assert d["paquetes"]<=min(d["ventaCafe"],d["ventaPan"])+1e-6
    return d
def main(out):
    manifest=json.loads((out/"casos.json").read_text())
    ref=list(csv.DictReader((out/"referencia.csv").open()))
    actual_pan=sum(float(x["panes"])for x in ref);actual_cafe=sum(float(x["cafe"])for x in ref)
    actual_g=sum(float(x["grupos"])for x in ref);actual_u=sum(float(x["sin_pago"])for x in ref)
    alta=[x for x in ref if float(x["entradas"])>=16]
    n_alta=sum(float(x["grupos"])for x in alta);u_alta=sum(float(x["sin_pago"])for x in alta)
    validations=[]; results={}
    from exportar_operativa import exportar
    exportar(out,manifest,read_run,num)
    for c in manifest:
        rows=read_run(out,c);r=metrics(rows[c["dias"]*48])
        if c["validation"]:
            mae=0.
            for day in range(14):
                vp=num(rows[(day+1)*48],"ventaPan")-num(rows[day*48],"ventaPan")
                op=sum(float(x["panes"])for x in ref[day*48:(day+1)*48]);mae+=abs(vp-op)/14
            pp=abs(r["sinPagoMuestra"]/r["gruposMuestra"]-actual_u/actual_g)
            hp=abs(r["sinPagoAlta"]/r["gruposAlta"]-u_alta/n_alta)
            assert r["gruposMuestra"]==actual_g and r["gruposAlta"]==n_alta
            validations.append(dict(caso=c["name"],observado_pan_dia=actual_pan/14,pred_pan_dia=r["ventaPan"]/14,
                error_media_pan=abs(r["ventaPan"]-actual_pan)/14,mae_pan_dia=mae,observado_cafe_dia=actual_cafe/14,pred_cafe_dia=r["ventaCafe"]/14,
                grupos=actual_g,sin_pago_obs=actual_u/actual_g,sin_pago_pred=r["sinPagoMuestra"]/r["gruposMuestra"],error_pp=100*pp,
                grupos_alta=n_alta,sin_pago_alta_obs=u_alta/n_alta,sin_pago_alta_pred=r["sinPagoAlta"]/r["gruposAlta"],error_alta_pp=100*hp,
                puerta_pan_media=abs(r["ventaPan"]-actual_pan)/14<=2,puerta_grupos=pp<=0.05,puerta_alta=hp<=0.10,
                puerta_disp_pan="NO EVALUABLE: no hay conteos de stock físico; merma no equivale a sobrante",
                recepciones="observadas: no prueban capacidad predictiva de compra"))
        else:results[c["name"]]=r
    # paired differences versus A0, same state/profile, only prescribed action differences.
    output=[]
    for c in manifest:
        if c["validation"] or c["name"].endswith("A0"):continue
        a="A1Pan" if c["name"].endswith("A1Pan") else "A1"
        condition=c["name"][:-len(a)];base=results[condition+"A0"];r=results[c["name"]]
        if a=="A1Pan":
            prior=results[condition+"A1"];assert abs(prior["entradas"]-r["entradas"])<1e-6
        output.append(dict(caso=c["name"],delta_entradas=r["entradas"]-base["entradas"],
             delta_ingreso=r["ingreso"]-base["ingreso"],delta_ingreso_lineal=r["ingresoLineal"]-base["ingresoLineal"],
             delta_pan=r["ventaPan"]-base["ventaPan"],paquetes=r["paquetes"],pan_no_atendido=r["panNoAtendido"],
             delta_bebidas_no_atendidas=r["cafeNoAtendido"]-base["cafeNoAtendido"],
             delta_faltantes={k:r[k]-base[k] for k in FALTANTES},
             delta_compras=[x-y for x,y in zip(r["compras"],base["compras"])],
             delta_stock=[x-y for x,y in zip(r["stock"],base["stock"])],
             delta_merma=[x-y for x,y in zip(r["merma"],base["merma"])]))
    # Null identity: baseline reruns on same shelf-life/capacity same data and rules.
    for k in ["BajoA0","AltoA0","MedioCargaA0"]:
        for metric in ["entradas","ingreso","ventaPan","ventaCafe"]:
            assert math.isclose(results[k][metric],results["MedioA0"][metric],rel_tol=0,abs_tol=1e-6),(k,metric)
    # Null identity on all 49 states at every step, not merely terminal totals.
    null={c["name"]:read_run(out,c) for c in manifest if c["name"].startswith("Nulo")}
    for action in ["NuloA1","NuloA1Pan"]:
        for k,r in null[action].items():
            for i in range(1,50):
                v=f"estado[{i}]"
                assert math.isclose(num(r,v),num(null["NuloA0"][k],v),rel_tol=0,abs_tol=1e-6),(action,k,v)
    report=dict(validaciones=validations,resultados=results,comparaciones=output,
        advertencia="Sensibilidad estructural condicionada, no pronostico ni utilidad neta. Costos ausentes; puerta de disponibilidad no evaluable.")
    (out/"operativa_resultados.json").write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n")
    print(json.dumps(dict(validaciones=validations,comparaciones=output),ensure_ascii=False,indent=2))
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("--salida",type=Path,default=Path("salida"));main(p.parse_args().salida)
