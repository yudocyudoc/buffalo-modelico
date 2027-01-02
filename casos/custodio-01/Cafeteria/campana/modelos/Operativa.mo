within ;
model Operativa "Modelo hibrido de stocks-flows: una transicion explicita por media hora"
  parameter String archivo="salida/validacion.txt";
  parameter Boolean replay=true "Solo contraste: recepciones observadas";
  parameter Real incremento(min=0)=0 "Cambio condicional de entradas";
  parameter Real migra(min=0,max=1)=0 "Fraccion de pares existentes que migran";
  parameter Real agrega(min=0,max=1)=0 "Fraccion de americanos sin pan que agregan pan";
  parameter Real nuevoPaquete(min=0,max=1)=0 "Paquetes por persona incremental, resto demanda usual";
  parameter Real respaldoNuevo(min=0,max=1)=1 "Fraccion de nuevos solicitantes que acepta cafe solo sin pan";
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
  parameter Real estadoInicial[49]={0,0,pan0,cafe0,0,leche0,0,avena0,pendCafe1,pendLeche1,pendAvena1,pendCafe2,pendLeche2,pendAvena2,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};
  discrete Real estado[49](start=estadoInicial,each fixed=true);
  Integer paso;
  Real panNuevo;
  Real panViejo;
  Real cafe;
  Real lecheNueva;
  Real lecheVieja;
  Real avenaNueva;
  Real avenaVieja;
  Real camino1[3];
  Real camino2[3];
  Real compras[4];
  Real consumo[4];
  Real merma[4];
  Real ventaPan;
  Real ventaCafe;
  Real ventaLeche;
  Real ventaAvena;
  Real entradas;
  Real ingreso;
  Real ingresoLineal;
  Real paquetes;
  Real paquetesMigrados;
  Real paquetesAgregados;
  Real paquetesNuevos;
  Real panNoAtendido;
  Real cafeNoAtendido;
  Real bebidasPorFaltaCafe,bebidasPorFaltaLeche,bebidasPorFaltaAvena,paquetesRechazadosPan;
  Real gruposMuestra;
  Real sinPagoMuestra;
  Real gruposAlta;
  Real sinPagoAlta;
  Real diasPanAgotadoProxy;
  Boolean diaFaltoPan;
  Real stock[4],errorBalance[4];
  function tramo
    input Real n; output Integer j;
  algorithm
    j:=if n<=6 then 1 elseif n<=10 then 2 elseif n<=15 then 3 else 4;
  end tramo;
  function avanzar
    input Real anterior[49];
    input Real datosPaso[15];
    input Boolean replay;
    input Real incremento;
    input Real migra;
    input Real agrega;
    input Real nuevoPaquete;
    input Real respaldoNuevo;
    input Real factorPan;
    input Integer vidaPan;
    input Real impactoCarga;
    input Real pSinPago[4];
    input Real precios[5];
    input Real dosisCafe;
    input Real gastoCafeDia;
    input Real dosisLeche;
    input Real dosisAvena;
    input Real tope[3];
    input Real punto[3];
    input Real precioPaquete;
    output Real siguiente[49];
  protected
    Integer paso;
    Real panNuevo;
    Real panViejo;
    Real cafe;
    Real lecheNueva;
    Real lecheVieja;
    Real avenaNueva;
    Real avenaVieja;
    Real camino1[3];
    Real camino2[3];
    Real compras[4];
    Real consumo[4];
    Real merma[4];
    Real ventaPan;
    Real ventaCafe;
    Real ventaLeche;
    Real ventaAvena;
    Real entradas;
    Real ingreso;
    Real ingresoLineal;
    Real paquetes;
    Real paquetesMigrados;
    Real paquetesAgregados;
    Real paquetesNuevos;
    Real panNoAtendido;
    Real cafeNoAtendido;
  Real bebidasPorFaltaCafe,bebidasPorFaltaLeche,bebidasPorFaltaAvena,paquetesRechazadosPan;
    Real gruposMuestra;
    Real sinPagoMuestra;
    Real gruposAlta;
    Real sinPagoAlta;
    Real diasPanAgotadoProxy;
    Boolean diaFaltoPan;
  Integer k,b0,b1;
  Real recib[4];
  Real base,extra,rel;
  Real d[8];
  // Cafe requests: pairs normal, migrated pairs, single americano, added-pan americano,
  // new visitor package, other black, milk, oats.
  Real q[8];
  Real demandados[8];
  Real fCafe,fPan,rechazoNuevo;
  Real fijo,quierePan;
  Real vendidosPan,vendidosCafe;
  Real vendidoLeche,vendidoAvena;
  Real gastoL,gastoA,gastoC;
  Real usoViejo;
  Real compraCierre[3];
  Real pos[3];
  Real redimidos;
  Real soloCafe;
  algorithm
    paso:=integer(anterior[1]);
    panNuevo:=anterior[2];
    panViejo:=anterior[3];
    cafe:=anterior[4];
    lecheNueva:=anterior[5];
    lecheVieja:=anterior[6];
    avenaNueva:=anterior[7];
    avenaVieja:=anterior[8];
    camino1:=anterior[9:11];
    camino2:=anterior[12:14];
    compras:=anterior[15:18];
    consumo:=anterior[19:22];
    merma:=anterior[23:26];
    ventaPan:=anterior[27];
    ventaCafe:=anterior[28];
    ventaLeche:=anterior[29];
    ventaAvena:=anterior[30];
    entradas:=anterior[31];
    ingreso:=anterior[32];
    ingresoLineal:=anterior[33];
    paquetes:=anterior[34];
    paquetesMigrados:=anterior[35];
    paquetesAgregados:=anterior[36];
    paquetesNuevos:=anterior[37];
    panNoAtendido:=anterior[38];
    cafeNoAtendido:=anterior[39];
    gruposMuestra:=anterior[40];
    sinPagoMuestra:=anterior[41];
    gruposAlta:=anterior[42];
    sinPagoAlta:=anterior[43];
    diasPanAgotadoProxy:=anterior[44];
    diaFaltoPan:=(anterior[45]>0.5);
    k:=mod(integer(anterior[1]),48);
    paso:=integer(anterior[1])+1;
    // Bring current stocks forward. New receipts at opening-day start and aging at daily close.
    panNuevo:=anterior[2]; panViejo:=anterior[3];
    cafe:=anterior[4];
    lecheNueva:=anterior[5]; lecheVieja:=anterior[6];
    avenaNueva:=anterior[7]; avenaVieja:=anterior[8];
    camino1:=anterior[9:11]; camino2:=anterior[12:14];
    compras:=anterior[15:18]; consumo:=anterior[19:22]; merma:=anterior[23:26];
    recib:=zeros(4);
    diaFaltoPan:=(anterior[45]>0.5);
    if k==0 then
      recib:={datosPaso[3]*factorPan,
        if replay then datosPaso[4] else anterior[9],
        if replay then datosPaso[5] else anterior[10],
        if replay then datosPaso[6] else anterior[11]};
      camino1:=anterior[12:14]; camino2:=zeros(3);
      panNuevo:=panNuevo+recib[1]; cafe:=cafe+recib[2];
      lecheNueva:=lecheNueva+recib[3]; avenaNueva:=avenaNueva+recib[4];
      compras:=compras+recib;
      diaFaltoPan:=false;
    end if;
    base:=if datosPaso[2]>0.5 then datosPaso[1] else 0; extra:=base*incremento;
    b0:=tramo(base); b1:=tramo(base+extra);
    // Baseline demand calibrated from paid sales; only relative load effect in counterfactual,
    // so no second deduction of normal groups without observed payment.
    rel:=1-impactoCarga*(1-min(1,(1-pSinPago[b1])/max(0.001,1-pSinPago[b0])));
    d:=if datosPaso[2]>0.5 then {datosPaso[j+7] for j in 1:8} else zeros(8);
    q:={d[1]*(1-migra)+d[1]*incremento*(1-nuevoPaquete),
         d[1]*migra,
         d[2]*(1-agrega)+d[2]*incremento*(1-nuevoPaquete),
         d[2]*agrega,
         extra*nuevoPaquete,
         d[4]*(1+incremento*(1-nuevoPaquete)),
         d[5]*(1+incremento*(1-nuevoPaquete)),
         d[6]*(1+incremento*(1-nuevoPaquete))};
    ingresoLineal:=anterior[33]+precioPaquete*(q[2]+q[4]+q[5])+precios[1]*(q[1]+q[3])
      +precios[2]*(q[1]+d[3]*(1+incremento*(1-nuevoPaquete)))+precios[3]*q[6]+precios[4]*q[7]+precios[5]*q[8]
      +d[8]*(1+incremento*(1-nuevoPaquete));
    q:=q*rel;
    if datosPaso[2]<0.5 then q:=zeros(8); end if;
    demandados:=q;
    q[7]:=min(q[7],max(0,lecheNueva+lecheVieja)/dosisLeche);
    q[8]:=min(q[8],max(0,avenaNueva+avenaVieja)/dosisAvena);
    // Actual Sunday hours 08:00–15:00; other days 07:00–20:00.
    fijo:=if datosPaso[2]>0.5 then min(max(0,cafe),gastoCafeDia/(if mod(div(integer(anterior[1]),48)+(if replay then 2 else 4),7)==6 then 14 else 26)) else 0;
    fCafe:=if sum(q)>0 then min(1,max(0,cafe-fijo)/(dosisCafe*sum(q))) else 1;
    bebidasPorFaltaLeche:=anterior[47]+demandados[7]-q[7];
    bebidasPorFaltaAvena:=anterior[48]+demandados[8]-q[8];
    bebidasPorFaltaCafe:=anterior[46]+sum(q)*(1-fCafe);
    q:=q*fCafe;
    vendidosCafe:=sum(q);
    vendidoLeche:=q[7]; vendidoAvena:=q[8];
    quierePan:=q[1]+q[2]+q[4]+q[5]+d[3]*(1+incremento*(1-nuevoPaquete))*rel;
    fPan:=if quierePan>0 then min(1,max(0,panNuevo+panViejo)/quierePan) else 1;
    vendidosPan:=quierePan*fPan;
    rechazoNuevo:=q[5]*(1-fPan)*(1-respaldoNuevo);
    vendidosCafe:=vendidosCafe-rechazoNuevo;
    paquetesRechazadosPan:=anterior[49]+rechazoNuevo;
    usoViejo:=min(panViejo,vendidosPan);panViejo:=panViejo-usoViejo;panNuevo:=panNuevo-(vendidosPan-usoViejo);
    gastoL:=dosisLeche*vendidoLeche; usoViejo:=min(lecheVieja,gastoL); lecheVieja:=lecheVieja-usoViejo; lecheNueva:=lecheNueva-(gastoL-usoViejo);
    gastoA:=dosisAvena*vendidoAvena; usoViejo:=min(avenaVieja,gastoA); avenaVieja:=avenaVieja-usoViejo; avenaNueva:=avenaNueva-(gastoA-usoViejo);
    gastoC:=dosisCafe*vendidosCafe;cafe:=cafe-gastoC-fijo;
    consumo:=consumo+{vendidosPan,gastoC,gastoL,gastoA};
    merma[2]:=merma[2]+fijo;
    // Both parts of package served; if bread not available, conditional fallback to normal americano; new visitors may reject.
    // Released coffee remains in stock; no same-interval reallocation.
    redimidos:=(q[2]+q[4]+q[5])*fPan;
    soloCafe:=q[1]+q[2]+q[3]+q[4]+q[5]-redimidos-rechazoNuevo;
    ingreso:=anterior[32]+precioPaquete*redimidos+precios[1]*soloCafe+precios[2]*(vendidosPan-redimidos)
       +precios[3]*q[6]+precios[4]*vendidoLeche+precios[5]*vendidoAvena+d[8]*(1+incremento*(1-nuevoPaquete))*rel;
    paquetes:=anterior[34]+redimidos;
    paquetesMigrados:=anterior[35]+q[2]*fPan;
    paquetesAgregados:=anterior[36]+q[4]*fPan;
    paquetesNuevos:=anterior[37]+q[5]*fPan;
    entradas:=anterior[31]+base+extra;
    ventaPan:=anterior[27]+vendidosPan;ventaCafe:=anterior[28]+vendidosCafe;
    ventaLeche:=anterior[29]+vendidoLeche;ventaAvena:=anterior[30]+vendidoAvena;
    panNoAtendido:=anterior[38]+quierePan-vendidosPan;
    cafeNoAtendido:=anterior[39]+sum(demandados)-vendidosCafe;
    gruposMuestra:=anterior[40]+datosPaso[7];sinPagoMuestra:=anterior[41]+datosPaso[7]*pSinPago[b0];
    gruposAlta:=anterior[42]+(if b0==4 then datosPaso[7] else 0);
    sinPagoAlta:=anterior[43]+(if b0==4 then datosPaso[7]*pSinPago[b0] else 0);
    diaFaltoPan:=diaFaltoPan or (quierePan-vendidosPan>0.001);
    diasPanAgotadoProxy:=anterior[44];
    if k==47 then
      diasPanAgotadoProxy:=anterior[44]+(if diaFaltoPan then 1 else 0);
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
    siguiente[1]:=paso;
    siguiente[2]:=panNuevo;
    siguiente[3]:=panViejo;
    siguiente[4]:=cafe;
    siguiente[5]:=lecheNueva;
    siguiente[6]:=lecheVieja;
    siguiente[7]:=avenaNueva;
    siguiente[8]:=avenaVieja;
    siguiente[9:11]:=camino1;
    siguiente[12:14]:=camino2;
    siguiente[15:18]:=compras;
    siguiente[19:22]:=consumo;
    siguiente[23:26]:=merma;
    siguiente[27]:=ventaPan;
    siguiente[28]:=ventaCafe;
    siguiente[29]:=ventaLeche;
    siguiente[30]:=ventaAvena;
    siguiente[31]:=entradas;
    siguiente[32]:=ingreso;
    siguiente[33]:=ingresoLineal;
    siguiente[34]:=paquetes;
    siguiente[35]:=paquetesMigrados;
    siguiente[36]:=paquetesAgregados;
    siguiente[37]:=paquetesNuevos;
    siguiente[38]:=panNoAtendido;
    siguiente[39]:=cafeNoAtendido;
    siguiente[40]:=gruposMuestra;
    siguiente[41]:=sinPagoMuestra;
    siguiente[42]:=gruposAlta;
    siguiente[43]:=sinPagoAlta;
    siguiente[44]:=diasPanAgotadoProxy;
    siguiente[45]:=if diaFaltoPan then 1 else 0;
    siguiente[46]:=bebidasPorFaltaCafe;
    siguiente[47]:=bebidasPorFaltaLeche;
    siguiente[48]:=bebidasPorFaltaAvena;
    siguiente[49]:=paquetesRechazadosPan;
  end avanzar;
equation
  paso=integer(estado[1]);
  panNuevo=estado[2];
  panViejo=estado[3];
  cafe=estado[4];
  lecheNueva=estado[5];
  lecheVieja=estado[6];
  avenaNueva=estado[7];
  avenaVieja=estado[8];
  camino1=estado[9:11];
  camino2=estado[12:14];
  compras=estado[15:18];
  consumo=estado[19:22];
  merma=estado[23:26];
  ventaPan=estado[27];
  ventaCafe=estado[28];
  ventaLeche=estado[29];
  ventaAvena=estado[30];
  entradas=estado[31];
  ingreso=estado[32];
  ingresoLineal=estado[33];
  paquetes=estado[34];
  paquetesMigrados=estado[35];
  paquetesAgregados=estado[36];
  paquetesNuevos=estado[37];
  panNoAtendido=estado[38];
  cafeNoAtendido=estado[39];
  gruposMuestra=estado[40];
  sinPagoMuestra=estado[41];
  gruposAlta=estado[42];
  sinPagoAlta=estado[43];
  diasPanAgotadoProxy=estado[44];
  diaFaltoPan=(estado[45]>0.5);
  bebidasPorFaltaCafe=estado[46];
  bebidasPorFaltaLeche=estado[47];
  bebidasPorFaltaAvena=estado[48];
  paquetesRechazadosPan=estado[49];
  stock={panNuevo+panViejo,cafe,lecheNueva+lecheVieja,avenaNueva+avenaVieja};
  errorBalance={pan0,cafe0,leche0,avena0}+compras-consumo-merma-stock;
  when sample(1/48,1/48) then
    estado=avanzar(pre(estado),datos.y,replay,incremento,migra,agrega,nuevoPaquete,respaldoNuevo,factorPan,vidaPan,impactoCarga,pSinPago,precios,dosisCafe,gastoCafeDia,dosisLeche,dosisAvena,tope,punto,precioPaquete);
  end when;
end Operativa;
