within ;
model Operativa "Modelo hibrido stocks-flows: cantidades integradas en intervalos de media hora"
  parameter String archivo="salida/validacion.txt";
  parameter Boolean replay=true "Solo contraste: recepciones observadas";
  parameter Real incremento(min=0)=0 "Cambio condicional de entradas";
  parameter Real migra(min=0,max=1)=0 "Fraccion de pares existentes que migran";
  parameter Real agrega(min=0,max=1)=0 "Fraccion de americanos sin pan que agregan pan";
  parameter Real nuevoPaquete(min=0,max=1)=0 "Paquetes por persona incremental, resto demanda usual";
  parameter Real factorPan(min=0)=1;
  parameter Integer vidaPan(min=0,max=1)=0 "0 caduca al cierre; 1 queda hasta el cierre siguiente";
  parameter Real impactoCarga(min=0,max=1)=0 "Sensibilidad, no efecto causal identificado";
  parameter Real pSinPago[4]={0.08,0.08,0.13,0.24};
  parameter Real precios[5]={50,30,48,63,80} "Americano, pan, otros cafe, lacteos, avena";
  parameter Real cafe0=3.7, leche0=12, avena0=2, pan0=0;
  parameter Real pendLeche1=0,pendLeche2=0,pendAvena1=0,pendAvena2=0,pendCafe1=0,pendCafe2=0;
  // Dosis y regla de compra heredadas de Cafeteria.Medir / MedirCafe y enero.
  parameter Real dosisCafe=0.0180833235918, gastoCafeDia=0.37744235875;
  parameter Real dosisLeche=0.206593406593,dosisAvena=0.283582089552;
  parameter Real tope[3]={26.025*0.3,110*0.3,22*0.3};
  parameter Real punto[3]={11.25*0.3,52*0.3,9.16667*0.3};
  parameter Real precioPaquete=56;
  Modelica.Blocks.Sources.CombiTimeTable datos(tableOnFile=true,tableName="datos",fileName=archivo,
    columns=2:16,smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,
    extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint);
  discrete Integer paso(start=0,fixed=true);
  // Stocks físicos. Piezas, kg, litros; cantidades fraccionarias son aproximación agregada.
  discrete Real panNuevo(start=0,fixed=true),panViejo(start=pan0,fixed=true);
  discrete Real cafe(start=cafe0,fixed=true);
  discrete Real lecheNueva(start=0,fixed=true),lecheVieja(start=leche0,fixed=true);
  discrete Real avenaNueva(start=0,fixed=true),avenaVieja(start=avena0,fixed=true);
  discrete Real camino1[3](start={pendCafe1,pendLeche1,pendAvena1},each fixed=true);
  discrete Real camino2[3](start={pendCafe2,pendLeche2,pendAvena2},each fixed=true);
  // Flujos integrados por paso, acumulados para verificar balances y contabilizar dinero.
  discrete Real compras[4](each start=0,each fixed=true) "Pan, cafe, leche, avena";
  discrete Real consumo[4](each start=0,each fixed=true);
  discrete Real merma[4](each start=0,each fixed=true);
  discrete Real ventaPan(start=0,fixed=true),ventaCafe(start=0,fixed=true);
  discrete Real ventaLeche(start=0,fixed=true),ventaAvena(start=0,fixed=true);
  discrete Real entradas(start=0,fixed=true),ingreso(start=0,fixed=true);
  discrete Real ingresoLineal(start=0,fixed=true) "Misma demanda y paquete, sin restricciones ni cambio por carga";
  discrete Real paquetes(start=0,fixed=true),paquetesMigrados(start=0,fixed=true);
  discrete Real paquetesAgregados(start=0,fixed=true),paquetesNuevos(start=0,fixed=true);
  discrete Real panNoAtendido(start=0,fixed=true),cafeNoAtendido(start=0,fixed=true);
  discrete Real gruposMuestra(start=0,fixed=true),sinPagoMuestra(start=0,fixed=true);
  discrete Real gruposAlta(start=0,fixed=true),sinPagoAlta(start=0,fixed=true);
  discrete Real diasPanAgotadoProxy(start=0,fixed=true);
  discrete Boolean diaFaltoPan(start=false,fixed=true);
  Real stock[4],errorBalance[4];
protected
  discrete Integer k(start=0,fixed=true),b0(start=1,fixed=true),b1(start=1,fixed=true);
  discrete Real recib[4](each start=0,each fixed=true);
  discrete Real base(start=0,fixed=true),extra(start=0,fixed=true),rel(start=1,fixed=true);
  discrete Real d[8](each start=0,each fixed=true);
  // Cafe requests: pairs normal, migrated pairs, single americano, added-pan americano,
  // new visitor package, other black, milk, oats.
  discrete Real q[8](each start=0,each fixed=true);
  discrete Real demandados[8](each start=0,each fixed=true);
  discrete Real fCafe(start=1,fixed=true),fPan(start=1,fixed=true);
  discrete Real fijo(start=0,fixed=true),quierePan(start=0,fixed=true);
  discrete Real vendidosPan(start=0,fixed=true),vendidosCafe(start=0,fixed=true);
  discrete Real vendidoLeche(start=0,fixed=true),vendidoAvena(start=0,fixed=true);
  discrete Real gastoL(start=0,fixed=true),gastoA(start=0,fixed=true),gastoC(start=0,fixed=true);
  discrete Real usoViejo(start=0,fixed=true);
  discrete Real compraCierre[3](each start=0,each fixed=true);
  discrete Real pos[3](each start=0,each fixed=true);
  discrete Real redimidos(start=0,fixed=true);
  discrete Real soloCafe(start=0,fixed=true);
  function tramo
    input Real n; output Integer j;
  algorithm
    j:=if n<=6 then 1 elseif n<=10 then 2 elseif n<=15 then 3 else 4;
  end tramo;
equation
  stock={panNuevo+panViejo,cafe,lecheNueva+lecheVieja,avenaNueva+avenaVieja};
  errorBalance={pan0,cafe0,leche0,avena0}+compras-consumo-merma-stock;
algorithm
  when sample(1/48,1/48) then
    k:=mod(pre(paso),48);
    paso:=pre(paso)+1;
    // Bring current stocks forward. New receipts at opening-day start and aging at daily close.
    panNuevo:=pre(panNuevo); panViejo:=pre(panViejo);
    cafe:=pre(cafe);
    lecheNueva:=pre(lecheNueva); lecheVieja:=pre(lecheVieja);
    avenaNueva:=pre(avenaNueva); avenaVieja:=pre(avenaVieja);
    camino1:=pre(camino1); camino2:=pre(camino2);
    compras:=pre(compras); consumo:=pre(consumo); merma:=pre(merma);
    recib:=zeros(4);
    diaFaltoPan:=pre(diaFaltoPan);
    if k==0 then
      recib:={datos.y[3]*factorPan,
        if replay then datos.y[4] else pre(camino1[1]),
        if replay then datos.y[5] else pre(camino1[2]),
        if replay then datos.y[6] else pre(camino1[3])};
      camino1:=pre(camino2); camino2:=zeros(3);
      panNuevo:=panNuevo+recib[1]; cafe:=cafe+recib[2];
      lecheNueva:=lecheNueva+recib[3]; avenaNueva:=avenaNueva+recib[4];
      compras:=compras+recib;
      diaFaltoPan:=false;
    end if;
    base:=datos.y[1]; extra:=base*incremento;
    b0:=tramo(base); b1:=tramo(base+extra);
    // Baseline demand calibrated from paid sales; only relative load effect in counterfactual,
    // so no second deduction of normal groups without observed payment.
    rel:=1-impactoCarga*(1-min(1,(1-pSinPago[b1])/max(0.001,1-pSinPago[b0])));
    d:={datos.y[j+7] for j in 1:8};
    q:={d[1]*(1-migra)+d[1]*incremento*(1-nuevoPaquete),
         d[1]*migra,
         d[2]*(1-agrega)+d[2]*incremento*(1-nuevoPaquete),
         d[2]*agrega,
         extra*nuevoPaquete,
         d[4]*(1+incremento*(1-nuevoPaquete)),
         d[5]*(1+incremento*(1-nuevoPaquete)),
         d[6]*(1+incremento*(1-nuevoPaquete))};
    ingresoLineal:=pre(ingresoLineal)+precioPaquete*(q[2]+q[4]+q[5])+precios[1]*(q[1]+q[3])
      +precios[2]*(q[1]+d[3]*(1+incremento*(1-nuevoPaquete)))+precios[3]*q[6]+precios[4]*q[7]+precios[5]*q[8]
      +d[8]*(1+incremento*(1-nuevoPaquete));
    q:=q*rel;
    if datos.y[2]<0.5 then q:=zeros(8); end if;
    demandados:=q;
    q[7]:=min(q[7],(lecheNueva+lecheVieja)/dosisLeche);
    q[8]:=min(q[8],(avenaNueva+avenaVieja)/dosisAvena);
    // Actual Sunday hours 08:00–15:00; other days 07:00–20:00.
    fijo:=if datos.y[2]>0.5 then min(cafe,gastoCafeDia/(if mod(div(pre(paso),48)+(if replay then 2 else 4),7)==6 then 14 else 26)) else 0;
    fCafe:=if sum(q)>0 then min(1,max(0,cafe-fijo)/(dosisCafe*sum(q))) else 1;
    q:=q*fCafe;
    vendidosCafe:=sum(q);
    vendidoLeche:=q[7]; vendidoAvena:=q[8];
    quierePan:=q[1]+q[2]+q[4]+q[5]+d[3]*(1+incremento*(1-nuevoPaquete))*rel;
    fPan:=if quierePan>0 then min(1,(panNuevo+panViejo)/quierePan) else 1;
    vendidosPan:=quierePan*fPan;
    usoViejo:=min(panViejo,vendidosPan);panViejo:=panViejo-usoViejo;panNuevo:=panNuevo-(vendidosPan-usoViejo);
    gastoL:=dosisLeche*vendidoLeche; usoViejo:=min(lecheVieja,gastoL); lecheVieja:=lecheVieja-usoViejo; lecheNueva:=lecheNueva-(gastoL-usoViejo);
    gastoA:=dosisAvena*vendidoAvena; usoViejo:=min(avenaVieja,gastoA); avenaVieja:=avenaVieja-usoViejo; avenaNueva:=avenaNueva-(gastoA-usoViejo);
    gastoC:=dosisCafe*vendidosCafe;cafe:=cafe-gastoC-fijo;
    consumo:=consumo+{vendidosPan,gastoC,gastoL,gastoA};
    merma[2]:=merma[2]+fijo;
    // Both parts of package served; if bread not available, conditional fallback to normal americano.
    redimidos:=(q[2]+q[4]+q[5])*fPan;
    soloCafe:=q[1]+q[2]+q[3]+q[4]+q[5]-redimidos;
    ingreso:=pre(ingreso)+precioPaquete*redimidos+precios[1]*soloCafe+precios[2]*(vendidosPan-redimidos)
       +precios[3]*q[6]+precios[4]*vendidoLeche+precios[5]*vendidoAvena+d[8]*(1+incremento*(1-nuevoPaquete))*rel;
    paquetes:=pre(paquetes)+redimidos;
    paquetesMigrados:=pre(paquetesMigrados)+q[2]*fPan;
    paquetesAgregados:=pre(paquetesAgregados)+q[4]*fPan;
    paquetesNuevos:=pre(paquetesNuevos)+q[5]*fPan;
    entradas:=pre(entradas)+base+extra;
    ventaPan:=pre(ventaPan)+vendidosPan;ventaCafe:=pre(ventaCafe)+vendidosCafe;
    ventaLeche:=pre(ventaLeche)+vendidoLeche;ventaAvena:=pre(ventaAvena)+vendidoAvena;
    panNoAtendido:=pre(panNoAtendido)+quierePan-vendidosPan;
    cafeNoAtendido:=pre(cafeNoAtendido)+sum(demandados)-vendidosCafe;
    gruposMuestra:=pre(gruposMuestra)+datos.y[7];sinPagoMuestra:=pre(sinPagoMuestra)+datos.y[7]*pSinPago[b0];
    gruposAlta:=pre(gruposAlta)+(if b0==4 then datos.y[7] else 0);
    sinPagoAlta:=pre(sinPagoAlta)+(if b0==4 then datos.y[7]*pSinPago[b0] else 0);
    diaFaltoPan:=diaFaltoPan or (quierePan-vendidosPan>0.001);
    diasPanAgotadoProxy:=pre(diasPanAgotadoProxy);
    if k==47 then
      diasPanAgotadoProxy:=pre(diasPanAgotadoProxy)+(if diaFaltoPan then 1 else 0);
      // Original policy counts physical stock before expiry and outstanding receipts.
      pos:={cafe,lecheNueva+lecheVieja,avenaNueva+avenaVieja}+camino1+camino2;
      compraCierre:={if pos[j]<=punto[j]+0.01 then max(0,tope[j]-pos[j]) else 0 for j in 1:3};
      if not replay then
        camino1[2]:=camino1[2]+compraCierre[2];
        camino2[1]:=camino2[1]+compraCierre[1];
        camino2[3]:=camino2[3]+compraCierre[3];
      end if;
      merma[1]:=merma[1]+panViejo+(if vidaPan==0 then panNuevo else 0);
      merma[3]:=merma[3]+lecheVieja;merma[4]:=merma[4]+avenaVieja;
      panViejo:=if vidaPan==1 then panNuevo else 0;panNuevo:=0;
      lecheVieja:=lecheNueva;lecheNueva:=0;
      avenaVieja:=avenaNueva;avenaNueva:=0;
    end if;
    assert(min({panNuevo,panViejo,cafe,lecheNueva,lecheVieja,avenaNueva,avenaVieja})>=-1e-8,"Stock fisico negativo");
  end when;
end Operativa;
