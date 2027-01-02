"""Interfaz de salida física de OpenModelica. No aplica el contrato ni asigna pesos."""
import csv,json,hashlib
from datetime import datetime,timedelta
from pathlib import Path
INS=("pan","cafe","leche","avena")
UNITS=("pieza","kg","L","L")
def exportar(out,manifest,read_run,num):
    source=json.loads((out/"insumos_operativa.json").read_text())
    profile=hashlib.sha256((out/"futuro.txt").read_bytes()).hexdigest()
    state=hashlib.sha256(json.dumps(source["inicial_futuro"],sort_keys=True).encode()).hexdigest()
    model=hashlib.sha256((Path(__file__).parent/"modelos/Operativa.mo").read_bytes()).hexdigest()
    cases=[]
    variables={x:(x,"bebida","cantidad_acumulada") for x in (
        "ventaCafe","ventaLeche","ventaAvena","cafeNoAtendido","bebidasPorFaltaCafe","bebidasPorFaltaLeche","bebidasPorFaltaAvena")}
    for x in ("ventaPan","panNoAtendido","paquetes","paquetesMigrados","paquetesAgregados","paquetesNuevos","paquetesRechazadosPan"):
        variables[x]=(x,"pieza" if x in ("ventaPan","panNoAtendido") else "paquete","cantidad_acumulada")
    variables.update(entradas=("entradas","persona","cantidad_acumulada"),ingreso=("ingreso","MXN","cantidad_acumulada"),
                     ingresoLineal=("ingresoLineal","MXN","cantidad_acumulada"),diasPanAgotadoProxy=("diasPanAgotadoProxy","dia","cantidad_acumulada"))
    for field in ("stock","compras","consumo","merma","errorBalance"):
        for i,(a,u) in enumerate(zip(INS,UNITS),1):
            variables[f"{field}_{a}"]=(f"{field}[{i}]",u,"stock" if field=="stock" else "residual" if field=="errorBalance" else "cantidad_acumulada")
    for field in ("camino1","camino2"):
        for i,(a,u) in enumerate(zip(INS[1:],UNITS[1:]),1):
            variables[f"{field}_{a}"]=(f"{field}[{i}]",u,"stock_pendiente")
    start=datetime(2025,1,31)
    with (out/"trayectorias.csv").open("w",newline="") as f:
        w=csv.writer(f);w.writerow(["realization_id","action_id","t","unidad_t","zona_horaria","fecha_hora_fin","franja","duracion_intervalo_h","variable_id","value","unit","tipo","disponibilidad","restriccion"])
        for c in manifest:
            if c["validation"]:continue
            name=c["name"]
            suffix=next(a for a in ("A1Pan","A0","A1") if name.endswith(a))
            rid=name[:-len(suffix)];act="A1+pan" if suffix=="A1Pan" else suffix
            params={k:c[k] for k in ("inc","migra","agrega","nuevoPaquete","factorPan","vidaPan","congestion","respaldoNuevo","precioPaquete")}
            cases.append(dict(realization_id=rid,action_id=act,model_id="Operativa",model_version=model,state0_id=state,
                external_profile_id=profile,horizonte_dias=28,calendario="2025-01-31/2025-02-27",zona_horaria="America/Mexico_City",
                parametros=json.dumps(params,sort_keys=True),procedencia="respuesta comercial hipotetica; insumos y perfil calibrados enero",
                admisibilidad="condicional_no_validada",diseno="control_nulo" if rid=="Nulo" else "malla_sin_probabilidades"))
            rows=read_run(out,c)
            for k,r in sorted(rows.items()):
                header=[rid,act,k/48,"dia","America/Mexico_City",(start+timedelta(minutes=30*k)).isoformat(),(k-1)%48 if k else "",0.5 if k else 0]
                for key,(col,u,kind) in variables.items():
                    w.writerow(header+[key,num(r,col),u,kind,"simulado","proxy" if key=="diasPanAgotadoProxy" else ""])
                w.writerow(header+["entradas_intervalo",num(r,"entradas")-num(rows[k-1],"entradas") if k else 0,"persona","cantidad_integrada","simulado","no equivale a grupos"])
                for key,u in (("grupos_sin_pago","grupo"),("espera","min"),("saturacion","grupo"),("ventas_sku_desagregadas","pieza"),("costos_otros_alimentos","MXN")):
                    w.writerow(header+[key,"",u,"no_disponible","no_disponible","no identificado en la proyeccion"])
    with (out/"escenarios.csv").open("w",newline="") as f:
        w=csv.DictWriter(f,fieldnames=list(cases[0]));w.writeheader();w.writerows(cases)
    absent=lambda unit:dict(valor=None,unidad=unit,estatus="faltante",fuente="requiere dueño")
    prices={k:dict(valor=v,unidad="MXN/pieza",estatus="observado_promedio_entrenamiento",fuente="POS enero 5–14") for k,v in zip(("americano","pan","otros_cafe","lacteos","avena"),source["precios"])}
    prices["paquete"]=dict(valor=56,unidad="MXN/paquete",estatus="hipotetico",base=80,descuento=0.30)
    econ=dict(moneda="MXN",convencion_devengo="recepcion",convencion_ingreso="precio cobrado, sin tratamiento fiscal identificado",
        precios=prices,costo_unitario={a:absent("MXN/"+u) for a,u in zip(INS,UNITS)},
        valor_inventario="coste de adquisicion del inventario util; vida remanente segun escenario",
        costos_variables_otros=absent("MXN"),B={"A0":{"valor":0,"estatus":"sin campaña"},"A1":absent("MXN"),"A1+pan":absent("MXN")},
        costo_implementacion=absent("MXN"),costo_reversion=absent("MXN"),objetivo="contribucion incremental 28 dias",
        L_max=absent("MXN"),epsilon=absent("MXN"),estado="bloqueado para resultado economico definitivo; no imputar cero",
        notas="Control Nulo desactiva descuento (precio 80), respuesta comercial y ajuste de pan. A0 repetidos son comparadores, no evidencia independiente.")
    (out/"economia.json").write_text(json.dumps(econ,ensure_ascii=False,indent=2)+"\n")
