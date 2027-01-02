within ;
package Cafeteria "Abasto de una cafetería en niveles y flujos. Tiempo en días; cada día abre en el número entero"
  constant Real cierre=13/24 "parte del día en que está abierto: de 7 a 20 h";
  constant Real hora=1/24;

  block Encargado "Cuenta al cerrar y decide cuánto pedir. Lo pedido entra en la hora antes de abrir"
    parameter Real tope "nivel hasta el que pide";
    parameter Real punto "nivel que dispara el pedido";
    parameter Integer demora=1 "1: llega la mañana siguiente; 2: una mañana después";
    parameter Integer regla=1 "1 por lo que hay al cerrar, 2 por lo que había al abrir, 3 por calendario" annotation(Evaluate=false);
    parameter Integer cada=3 "días, si es por calendario" annotation(Evaluate=false);
    parameter Integer desfase=0 annotation(Evaluate=false);
    parameter Integer soloUtil=0 "1: no cuenta lo que ya no servirá cuando llegue el pedido" annotation(Evaluate=false);
    Modelica.Blocks.Interfaces.RealInput existencia annotation(Placement(transformation(extent={{-120,20},{-80,60}}),iconTransformation(extent={{-120,30},{-100,50}})));
    Modelica.Blocks.Interfaces.RealInput porCaducar "lo que se pierde esta noche" annotation(Placement(transformation(extent={{-120,-60},{-80,-20}}),iconTransformation(extent={{-120,-50},{-100,-30}})));
    Modelica.Blocks.Interfaces.RealInput factor "1" annotation(Placement(transformation(extent={{-20,-120},{20,-80}},rotation=90),iconTransformation(origin={0,-110},extent={{-10,-10},{10,10}},rotation=90)));
    Modelica.Blocks.Interfaces.RealOutput recepcion "unidad/día" annotation(Placement(transformation(origin={0,110},extent={{-10,-10},{10,10}},rotation=90)));
    discrete Real contado(start=0,fixed=true) "conteo de la noche";
    parameter Real alAbrir0=0 "lo que hay al abrir el primer día" annotation(Evaluate=false);
    discrete Real alAbrir(start=alAbrir0,fixed=true);
    discrete Real cuenta(start=0,fixed=true) "lo que cree tener para decidir";
    discrete Real pedido(start=0,fixed=true) "unidad, decidido esta noche";
    discrete Real llega(start=0,fixed=true) "unidad, entra la mañana siguiente";
    discrete Real espera(start=0,fixed=true) "unidad, entra una mañana después";
    discrete Integer noche(start=-1,fixed=true);
    discrete Integer pedidos(start=0,fixed=true) "cuántos van";
    discrete Boolean entrando(start=false,fixed=true);
    Boolean cierra=sample(cierre,1);
    Boolean abre=sample(1,1);
    Boolean entrega=sample(1-hora,1);
  equation
    when cierra then
      noche=pre(noche)+1;
      contado=existencia;
      cuenta=pre(espera)+(if soloUtil==1 then (if demora==1 then existencia-porCaducar else 0) elseif regla==2 then pre(alAbrir) else existencia);
      pedido=if regla==3 then (if mod(noche+cada-desfase,cada)==0 then tope*factor else 0) elseif cuenta<=punto*factor+0.01 then max(0.0,tope*factor-cuenta) else 0;
      llega=if demora==1 then pedido else pre(espera);
      espera=if demora==2 then pedido else 0;
      pedidos=pre(pedidos)+(if pedido>0 then 1 else 0);
    end when;
    when abre then
      alAbrir=existencia;
    end when;
    when {entrega,abre} then
      entrando=entrega;
    end when;
    recepcion=if entrando then llega/hora else 0;
    annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,0},fillColor={255,245,215},fillPattern=FillPattern.Solid),Text(extent={{-96,50},{96,0}},textString="%name"),Text(extent={{-96,-10},{96,-50}},textString="decide al cerrar",textColor={90,90,90})}));
  end Encargado;

  block Vida "Cuánto se pierde: lo que no llegó esta mañana ya no sirve mañana"
    parameter Integer perdida=1 "1 vida de dos días, 0 no se pierde, 2 se pierde de a poco" annotation(Evaluate=false);
    parameter Real merma=0 "1/día, si se pierde de a poco" annotation(Evaluate=false);
    parameter Real llego0=0 "lo que llegó la primera mañana" annotation(Evaluate=false);
    Modelica.Blocks.Interfaces.RealInput existencia annotation(Placement(transformation(extent={{-120,20},{-80,60}}),iconTransformation(extent={{-120,30},{-100,50}})));
    Modelica.Blocks.Interfaces.RealInput recepcion "unidad/día" annotation(Placement(transformation(extent={{-120,-60},{-80,-20}}),iconTransformation(extent={{-120,-50},{-100,-30}})));
    Modelica.Blocks.Interfaces.RealOutput caducidad "unidad/día" annotation(Placement(transformation(origin={0,110},extent={{-10,-10},{10,10}},rotation=90)));
    Modelica.Blocks.Interfaces.RealOutput porCaducar "unidad" annotation(Placement(transformation(origin={0,-110},extent={{-10,-10},{10,10}},rotation=-90)));
    Real recibido(start=llego0,fixed=true) "unidad, desde el inicio";
    Real perdido(start=0,fixed=true) "unidad, desde el inicio";
    discrete Real antes(start=0,fixed=true) "recibido hasta anoche";
    discrete Real tira(start=0,fixed=true);
    discrete Boolean tirando(start=false,fixed=true);
    Boolean cierra=sample(cierre,1);
    Boolean fin=sample(cierre+hora,1);
  equation
    der(recibido)=recepcion;
    der(perdido)=caducidad;
    porCaducar=if perdida==1 then max(0.0,existencia-(recibido-antes)) else 0;
    when cierra then
      tira=porCaducar;
    end when;
    when fin then
      antes=recibido;
    end when;
    when {cierra,fin} then
      tirando=cierra;
    end when;
    caducidad=if perdida==2 then merma*existencia elseif tirando then tira/hora else 0;
    annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,0},fillColor={250,226,220},fillPattern=FillPattern.Solid),Text(extent={{-96,50},{96,0}},textString="%name"),Text(extent={{-96,-10},{96,-50}},textString="sirve dos días",textColor={90,90,90})}));
  end Vida;

  model Insumo "Un nivel, una entrada y dos salidas"
    parameter Real inicial=0 "lo que hay al abrir el primer día" annotation(Evaluate=false);
    Modelica.Blocks.Interfaces.RealInput piden "unidad/día" annotation(Placement(transformation(origin={60,120},extent={{-10,-10},{10,10}},rotation=-90),iconTransformation(extent={{-120,30},{-100,50}})));
    Modelica.Blocks.Interfaces.RealInput factor annotation(Placement(transformation(extent={{-180,-110},{-160,-90}}),iconTransformation(extent={{-120,-50},{-100,-30}})));
    Modelica.Blocks.Interfaces.RealOutput hay "unidad" annotation(Placement(transformation(extent={{160,-110},{180,-90}}),iconTransformation(extent={{100,-10},{120,10}})));
    SystemDynamics.Sources.Source proveedor annotation(Placement(transformation(extent={{-170,10},{-150,30}})));
    SystemDynamics.Rates.Rate_1 recepcion annotation(Placement(transformation(extent={{-130,0},{-90,40}})));
    SystemDynamics.Levels.Level2b existencia(x0=inicial) annotation(Placement(transformation(extent={{-50,-10},{10,50}})));
    SystemDynamics.Rates.Rate_1 uso annotation(Placement(transformation(extent={{40,90},{80,50}})));
    SystemDynamics.Sources.Sink clientes annotation(Placement(transformation(extent={{110,60},{130,80}})));
    SystemDynamics.Rates.Rate_1 caducidad annotation(Placement(transformation(extent={{40,-20},{80,20}})));
    SystemDynamics.Sources.Sink basura annotation(Placement(transformation(extent={{110,-10},{130,10}})));
    Encargado encargado(alAbrir0=inicial) annotation(Placement(transformation(extent={{-130,-80},{-90,-40}})));
    Vida vida annotation(Placement(transformation(extent={{40,-80},{80,-40}})));
  equation
    connect(proveedor.MassInPort1,recepcion.y) annotation(Line(points={{-149,20},{-120,20}},color={95,0,191}));
    connect(recepcion.y1,existencia.u1) annotation(Line(points={{-100,20},{-53,20}},color={95,0,191}));
    connect(uso.y,existencia.u2) annotation(Line(points={{50,70},{26,70},{26,32},{13,32}},color={95,0,191}));
    connect(uso.y1,clientes.MassInPort1) annotation(Line(points={{70,70},{109,70}},color={95,0,191}));
    connect(caducidad.y,existencia.u3) annotation(Line(points={{50,0},{26,0},{26,8},{13,8}},color={95,0,191}));
    connect(caducidad.y1,basura.MassInPort1) annotation(Line(points={{70,0},{109,0}},color={95,0,191}));
    connect(piden,uso.u) annotation(Line(points={{60,120},{60,91}},color={0,0,127}));
    connect(encargado.recepcion,recepcion.u) annotation(Line(points={{-110,-38},{-110,-1}},color={0,0,127}));
    connect(vida.caducidad,caducidad.u) annotation(Line(points={{60,-38},{60,-21}},color={0,0,127}));
    connect(existencia.y3,encargado.existencia) annotation(Line(points={{-42.5,0.5},{-42.5,-28},{-146,-28},{-146,-52},{-132,-52}},color={0,0,127}));
    connect(existencia.y1,vida.existencia) annotation(Line(points={{2.5,0.5},{2.5,-52},{38,-52}},color={0,0,127}));
    connect(recepcion.y1,vida.recepcion) annotation(Line(points={{-100,20},{-76,20},{-76,-68},{38,-68}},color={0,0,127}));
    connect(vida.porCaducar,encargado.porCaducar) annotation(Line(points={{60,-82},{60,-94},{-146,-94},{-146,-68},{-132,-68}},color={0,0,127}));
    connect(factor,encargado.factor) annotation(Line(points={{-170,-100},{-110,-100},{-110,-82}},color={0,0,127}));
    connect(existencia.y2,hay) annotation(Line(points={{-20,0.5},{-20,-104},{150,-104},{150,-100},{170,-100}},color={0,0,127}));
    annotation(preferredView="diagram",Diagram(coordinateSystem(extent={{-180,-120},{180,130}})),Icon(graphics={Rectangle(extent={{-100,70},{100,-70}},lineColor={95,0,191},lineThickness=0.5,fillColor={232,239,250},fillPattern=FillPattern.Solid),Text(extent={{-96,30},{96,-30}},textString="%name")}));
  end Insumo;

  block Fijo "Se usa cada día que abren, se venda o no"
    parameter Real porDia=0 "kg por día; 0 es el modelo de referencia" annotation(Evaluate=false);
    Modelica.Blocks.Interfaces.RealInput existencia annotation(Placement(transformation(extent={{-120,20},{-80,60}}),iconTransformation(extent={{-120,30},{-100,50}})));
    Modelica.Blocks.Interfaces.RealOutput gasto "kg/día" annotation(Placement(transformation(origin={0,110},extent={{-10,-10},{10,10}},rotation=90)));
    Real gastado(start=0,fixed=true) "kg, desde el inicio";
    discrete Boolean abierto(start=true,fixed=true);
    Boolean cierra=sample(cierre,1);
    Boolean abre=sample(1,1);
  equation
    when {abre,cierra} then
      abierto=abre;
    end when;
    gasto=if abierto and existencia>0.01 then porDia/cierre else 0;
    der(gastado)=gasto;
    annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,0},fillColor={235,228,216},fillPattern=FillPattern.Solid),Text(extent={{-96,50},{96,0}},textString="%name"),Text(extent={{-96,-10},{96,-50}},textString="cada día abierto",textColor={90,90,90})}));
  end Fijo;

  model InsumoCafe "Café: un nivel, una entrada y dos salidas, lo que llevan las bebidas y lo que se usa sin venderse"
    parameter Real inicial=0 "lo que hay al abrir el primer día" annotation(Evaluate=false);
    Modelica.Blocks.Interfaces.RealInput piden "kg/día" annotation(Placement(transformation(origin={60,120},extent={{-10,-10},{10,10}},rotation=-90),iconTransformation(extent={{-120,30},{-100,50}})));
    Modelica.Blocks.Interfaces.RealInput factor annotation(Placement(transformation(extent={{-180,-110},{-160,-90}}),iconTransformation(extent={{-120,-50},{-100,-30}})));
    Modelica.Blocks.Interfaces.RealOutput hay "kg" annotation(Placement(transformation(extent={{160,-110},{180,-90}}),iconTransformation(extent={{100,-10},{120,10}})));
    SystemDynamics.Sources.Source proveedor annotation(Placement(transformation(extent={{-170,10},{-150,30}})));
    SystemDynamics.Rates.Rate_1 recepcion annotation(Placement(transformation(extent={{-130,0},{-90,40}})));
    SystemDynamics.Levels.Level2b existencia(x0=inicial) annotation(Placement(transformation(extent={{-50,-10},{10,50}})));
    SystemDynamics.Rates.Rate_1 uso annotation(Placement(transformation(extent={{40,90},{80,50}})));
    SystemDynamics.Sources.Sink bebidas annotation(Placement(transformation(extent={{110,60},{130,80}})));
    SystemDynamics.Rates.Rate_1 sinVender annotation(Placement(transformation(extent={{40,-20},{80,20}})));
    SystemDynamics.Sources.Sink sinCobrar annotation(Placement(transformation(extent={{110,-10},{130,10}})));
    Encargado encargado(alAbrir0=inicial) annotation(Placement(transformation(extent={{-130,-80},{-90,-40}})));
    Fijo fijo annotation(Placement(transformation(extent={{40,-80},{80,-40}})));
    Modelica.Blocks.Sources.Constant noCaduca(k=0) annotation(Placement(transformation(extent={{-174,-76},{-158,-60}})));
  equation
    connect(proveedor.MassInPort1,recepcion.y) annotation(Line(points={{-149,20},{-120,20}},color={95,0,191}));
    connect(recepcion.y1,existencia.u1) annotation(Line(points={{-100,20},{-53,20}},color={95,0,191}));
    connect(uso.y,existencia.u2) annotation(Line(points={{50,70},{26,70},{26,32},{13,32}},color={95,0,191}));
    connect(uso.y1,bebidas.MassInPort1) annotation(Line(points={{70,70},{109,70}},color={95,0,191}));
    connect(sinVender.y,existencia.u3) annotation(Line(points={{50,0},{26,0},{26,8},{13,8}},color={95,0,191}));
    connect(sinVender.y1,sinCobrar.MassInPort1) annotation(Line(points={{70,0},{109,0}},color={95,0,191}));
    connect(piden,uso.u) annotation(Line(points={{60,120},{60,91}},color={0,0,127}));
    connect(encargado.recepcion,recepcion.u) annotation(Line(points={{-110,-38},{-110,-1}},color={0,0,127}));
    connect(fijo.gasto,sinVender.u) annotation(Line(points={{60,-38},{60,-21}},color={0,0,127}));
    connect(existencia.y3,encargado.existencia) annotation(Line(points={{-42.5,0.5},{-42.5,-28},{-146,-28},{-146,-52},{-132,-52}},color={0,0,127}));
    connect(existencia.y1,fijo.existencia) annotation(Line(points={{2.5,0.5},{2.5,-52},{38,-52}},color={0,0,127}));
    connect(noCaduca.y,encargado.porCaducar) annotation(Line(points={{-157.2,-68},{-132,-68}},color={0,0,127}));
    connect(factor,encargado.factor) annotation(Line(points={{-170,-100},{-110,-100},{-110,-82}},color={0,0,127}));
    connect(existencia.y2,hay) annotation(Line(points={{-20,0.5},{-20,-100},{170,-100}},color={0,0,127}));
    annotation(preferredView="diagram",Diagram(coordinateSystem(extent={{-180,-120},{180,130}})),Icon(graphics={Rectangle(extent={{-100,70},{100,-70}},lineColor={95,0,191},lineThickness=0.5,fillColor={232,239,250},fillPattern=FillPattern.Solid),Text(extent={{-96,30},{96,-30}},textString="%name")}));
  end InsumoCafe;

  block Venta "Lo que piden quienes entran, mientras haya con qué"
    parameter Real quiereLeche=-1 "bebidas con leche por persona que entra" annotation(Evaluate=false);
    parameter Real quiereAvena=-1 annotation(Evaluate=false);
    parameter Real quiereSolas=-1 annotation(Evaluate=false);
    parameter Real quiereComida=-1 annotation(Evaluate=false);
    parameter Real lechePorBebida=-1 "L" annotation(Evaluate=false);
    parameter Real avenaPorBebida=-1 "L" annotation(Evaluate=false);
    parameter Real cafePorBebida=-1 "kg" annotation(Evaluate=false);
    parameter Real vasosPorBebida=-1 annotation(Evaluate=false);
    parameter Integer segunRegistro=0 "1: el café se gasta con las bebidas registradas, para aislar el error de la venta" annotation(Evaluate=false);
    parameter Real precioLeche=-1 "MXN" annotation(Evaluate=false);
    parameter Real precioAvena=-1 annotation(Evaluate=false);
    parameter Real precioSolas=-1 annotation(Evaluate=false);
    parameter Real precioComida=-1 annotation(Evaluate=false);
    Modelica.Blocks.Interfaces.RealInput entran "personas ese día" annotation(Placement(transformation(extent={{-120,-10},{-100,10}})));
    Modelica.Blocks.Interfaces.RealInput registradas "bebidas de ese día en los registros" annotation(Placement(transformation(extent={{-120,-70},{-100,-50}})));
    Modelica.Blocks.Interfaces.RealInput hayLeche annotation(Placement(transformation(origin={-60,-110},extent={{-10,-10},{10,10}},rotation=90)));
    Modelica.Blocks.Interfaces.RealInput hayAvena annotation(Placement(transformation(origin={0,-110},extent={{-10,-10},{10,10}},rotation=90)));
    Modelica.Blocks.Interfaces.RealInput hayCafe annotation(Placement(transformation(origin={60,-110},extent={{-10,-10},{10,10}},rotation=90)));
    Modelica.Blocks.Interfaces.RealOutput usoLeche "L/día" annotation(Placement(transformation(extent={{100,65},{120,85}})));
    Modelica.Blocks.Interfaces.RealOutput usoAvena "L/día" annotation(Placement(transformation(extent={{100,15},{120,35}})));
    Modelica.Blocks.Interfaces.RealOutput usoCafe "kg/día" annotation(Placement(transformation(extent={{100,-35},{120,-15}})));
    Modelica.Blocks.Interfaces.RealOutput usoVasos "piezas/día" annotation(Placement(transformation(extent={{100,-85},{120,-65}})));
    Real llegan "personas/día, mientras está abierto";
    Real conLeche "bebidas/día";
    Real conAvena "bebidas/día";
    Real solas "bebidas/día";
    Real vendido(start=0,fixed=true) "MXN, desde el inicio";
    Real sinLeche(start=0,fixed=true) "días abiertos sin leche, desde el inicio";
    Real sinAvena(start=0,fixed=true);
    Real sinCafe(start=0,fixed=true);
    discrete Boolean abierto(start=true,fixed=true);
    Boolean cierra=sample(cierre,1);
    Boolean abre=sample(1,1);
    Boolean leche=hayLeche>0.01;
    Boolean avena=hayAvena>0.01;
    Boolean cafe=hayCafe>0.01;
  equation
    when {abre,cierra} then
      abierto=abre;
    end when;
    llegan=if abierto then entran/cierre else 0;
    conLeche=if leche and cafe then quiereLeche*llegan else 0;
    conAvena=if avena and cafe then quiereAvena*llegan else 0;
    solas=if cafe then quiereSolas*llegan else 0;
    usoLeche=lechePorBebida*conLeche;
    usoAvena=avenaPorBebida*conAvena;
    usoCafe=cafePorBebida*(if segunRegistro==1 then (if abierto and cafe then registradas/cierre else 0) else conLeche+conAvena+solas);
    usoVasos=vasosPorBebida*(conLeche+conAvena+solas);
    der(vendido)=precioLeche*conLeche+precioAvena*conAvena+precioSolas*solas+precioComida*quiereComida*llegan;
    der(sinLeche)=if abierto and not leche then 1/cierre else 0;
    der(sinAvena)=if abierto and not avena then 1/cierre else 0;
    der(sinCafe)=if abierto and not cafe then 1/cierre else 0;
    annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,0},fillColor={226,241,229},fillPattern=FillPattern.Solid),Text(extent={{-90,40},{90,-10}},textString="%name"),Text(extent={{-90,-20},{90,-55}},textString="si hay, se vende",textColor={90,90,90})}));
  end Venta;

  model Negocio "Cuatro niveles atados a la misma política y a la misma venta"
    parameter Real topeLeche=-1 "L" annotation(Evaluate=false);
    parameter Real topeAvena=-1 "L" annotation(Evaluate=false);
    parameter Real topeCafe=-1 "kg" annotation(Evaluate=false);
    parameter Real topeVasos=-1 annotation(Evaluate=false);
    parameter Real puntoLeche=-1 "L; 2024 no deja verlo" annotation(Evaluate=false);
    parameter Real puntoAvena=-1 "L; 2024 no deja verlo" annotation(Evaluate=false);
    parameter Real puntoCafe=-1 "kg" annotation(Evaluate=false);
    parameter Real puntoVasos=-1 annotation(Evaluate=false);
    parameter Real avena0=0 annotation(Evaluate=false);
    parameter Real cafe0=0 annotation(Evaluate=false);
    parameter Real vasos0=0 annotation(Evaluate=false);
    parameter Real desde=368 "día en que cambia el factor: 368 es el 3 de enero de 2025" annotation(Evaluate=false);
    parameter Real factor=0.3 "de punto y tope, leche y avena" annotation(Evaluate=false);
    parameter Real factorOtros=0.3 "de punto y tope, café y vasos" annotation(Evaluate=false);
    parameter Real gente=1 "multiplica a quienes entran" annotation(Evaluate=false);
    Modelica.Blocks.Sources.CombiTimeTable registros(tableOnFile=true,tableName="datos",fileName=Modelica.Utilities.Files.loadResource("modelica://Cafeteria/datos.txt"),columns=2:22,smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint) "un renglón por día" annotation(Placement(transformation(extent={{-180,50},{-150,80}})));
    Modelica.Blocks.Math.Gain entran(k=gente) "personas por día" annotation(Placement(transformation(extent={{-130,55},{-110,75}})));
    Venta venta annotation(Placement(transformation(extent={{-90,35},{-30,95}})));
    Insumo leche(encargado(tope=topeLeche,punto=puntoLeche,demora=1),vida(perdida=1)) annotation(Placement(transformation(extent={{50,90},{110,130}})));
    Insumo avena(inicial=avena0,encargado(tope=topeAvena,punto=puntoAvena,demora=2),vida(perdida=1,llego0=avena0)) annotation(Placement(transformation(extent={{50,40},{110,80}})));
    Modelica.Blocks.Math.Add3 bebidas "registradas ese día" annotation(Placement(transformation(extent={{-130,20},{-110,40}})));
    InsumoCafe cafe(inicial=cafe0,encargado(tope=topeCafe,punto=puntoCafe,demora=2)) annotation(Placement(transformation(extent={{50,-10},{110,30}})));
    Insumo vasos(inicial=vasos0,encargado(tope=topeVasos,punto=puntoVasos,demora=2),vida(perdida=0)) annotation(Placement(transformation(extent={{50,-60},{110,-20}})));
    Modelica.Blocks.Sources.Step politica(offset=1,height=factor-1,startTime=desde) "factor común" annotation(Placement(transformation(extent={{-180,-50},{-160,-30}})));
    Modelica.Blocks.Sources.Step politicaOtros(offset=1,height=factorOtros-1,startTime=desde) annotation(Placement(transformation(extent={{-180,-90},{-160,-70}})));
  equation
    connect(registros.y[1],entran.u) annotation(Line(points={{-148.5,65},{-132,65}},color={0,0,127}));
    connect(registros.y[2],bebidas.u1) annotation(Line(points={{-148.5,65},{-142,65},{-142,38},{-132,38}},color={0,0,127}));
    connect(registros.y[3],bebidas.u2) annotation(Line(points={{-148.5,65},{-142,65},{-142,30},{-132,30}},color={0,0,127}));
    connect(registros.y[4],bebidas.u3) annotation(Line(points={{-148.5,65},{-142,65},{-142,22},{-132,22}},color={0,0,127}));
    connect(bebidas.y,venta.registradas) annotation(Line(points={{-109,30},{-100,30},{-100,47},{-93,47}},color={0,0,127}));
    connect(entran.y,venta.entran) annotation(Line(points={{-109,65},{-93,65}},color={0,0,127}));
    connect(venta.usoLeche,leche.piden) annotation(Line(points={{-27,87.5},{10,87.5},{10,118},{47,118}},color={0,0,127}));
    connect(venta.usoAvena,avena.piden) annotation(Line(points={{-27,72.5},{10,72.5},{10,68},{47,68}},color={0,0,127}));
    connect(venta.usoCafe,cafe.piden) annotation(Line(points={{-27,57.5},{10,57.5},{10,18},{47,18}},color={0,0,127}));
    connect(venta.usoVasos,vasos.piden) annotation(Line(points={{-27,42.5},{4,42.5},{4,-32},{47,-32}},color={0,0,127}));
    connect(leche.hay,venta.hayLeche) annotation(Line(points={{113,110},{150,110},{150,-76},{-78,-76},{-78,32}},color={95,0,191}));
    connect(avena.hay,venta.hayAvena) annotation(Line(points={{113,60},{142,60},{142,-70},{-60,-70},{-60,32}},color={95,0,191}));
    connect(cafe.hay,venta.hayCafe) annotation(Line(points={{113,10},{134,10},{134,-64},{-42,-64},{-42,32}},color={95,0,191}));
    connect(politica.y,leche.factor) annotation(Line(points={{-159,-40},{28,-40},{28,102},{47,102}},color={170,110,0}));
    connect(politica.y,avena.factor) annotation(Line(points={{-159,-40},{28,-40},{28,52},{47,52}},color={170,110,0}));
    connect(politicaOtros.y,cafe.factor) annotation(Line(points={{-159,-80},{36,-80},{36,2},{47,2}},color={170,110,0}));
    connect(politicaOtros.y,vasos.factor) annotation(Line(points={{-159,-80},{36,-80},{36,-48},{47,-48}},color={170,110,0}));
    annotation(preferredView="diagram",Diagram(coordinateSystem(extent={{-190,-100},{160,140}})),experiment(StopTime=396,Interval=0.25,Tolerance=1e-8));
  end Negocio;

  function escribir
    input Real quiere[4]; input Real precio[4]; input Real porBebida[4]; input Real tope[4]; input Real conPedido[4]; input Real sinPedido[4]; input Real inicio[4]; input Real primer; input Real plano;
  protected
    constant String Q[4]={"Leche","Avena","Solas","Comida"};
    constant String I[4]={"Leche","Avena","Cafe","Vasos"};
    constant String B[4]={"leche","avena","cafe","vasos"};
    String f="medidas.txt";
    String g="medidas_referencia.txt";
  algorithm
    Modelica.Utilities.Files.removeFile(f);
    Modelica.Utilities.Files.removeFile(g);
    for i in 1:4 loop
      Modelica.Utilities.Streams.print("venta.quiere"+Q[i]+"="+String(quiere[i],significantDigits=12),f);
      Modelica.Utilities.Streams.print("venta.precio"+Q[i]+"="+String(precio[i],significantDigits=12),f);
      Modelica.Utilities.Streams.print("venta."+B[i]+"PorBebida="+String(porBebida[i],significantDigits=12),if i==3 then g else f);
      Modelica.Utilities.Streams.print("tope"+I[i]+"="+String(tope[i],significantDigits=12),f);
      Modelica.Utilities.Streams.print("punto"+I[i]+"="+String((conPedido[i]+sinPedido[i])/2,significantDigits=12),f);
    end for;
    Modelica.Utilities.Streams.print("avena0="+String(tope[2],significantDigits=12),f);
    Modelica.Utilities.Streams.print("cafe0="+String(inicio[3]+porBebida[3]*primer,significantDigits=12),g);
    Modelica.Utilities.Streams.print("vasos0="+String(inicio[4]+porBebida[4]*primer,significantDigits=12),f);
    Modelica.Utilities.Streams.print("plano="+String(plano,significantDigits=12),f);
  end escribir;

  model Medir "Saca los parámetros de los registros, de enero a junio de 2024, y los escribe en medidas.txt"
    parameter Integer hasta=182 "días";
    Modelica.Blocks.Sources.CombiTimeTable r(tableOnFile=true,tableName="datos",fileName=Modelica.Utilities.Files.loadResource("modelica://Cafeteria/datos.txt"),columns=2:22,smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint);
    Real quiere[4] "por persona que entra: con leche, con avena, café solo, comida";
    Real precio[4] "MXN";
    Real porBebida[4] "leche L, avena L, café kg, vasos";
    Real tope[4];
    Real conPedido[4](each start=-1,each fixed=true) "mayor conteo con pedido";
    Real sinPedido[4](each start=1e9,each fixed=true) "menor conteo sin pedido ni nada en camino";
    Real cierreCafe[2](start={1e9,-1e9},each fixed=true) "kg: pedido más lo que había al cerrar, menor y mayor";
    Real abreCafe[2](start={1e9,-1e9},each fixed=true) "kg: pedido más lo que había al abrir, menor y mayor";
    Real conLeche(start=-1,fixed=true) "L, desde el cambio de enero: mayor conteo con pedido";
    Real sinLeche(start=1e9,fixed=true) "L, desde el cambio: menor conteo sin pedido";
    Real conAvena(start=-1,fixed=true) "L";
    Real sinAvena(start=1e9,fixed=true) "L, sin pedido ni nada en camino";
    Real avenaAnoche(start=0,fixed=true);
    Real inicio[4](each start=0,each fixed=true) "conteo del primer día más lo vendido: avena, café, vasos";
  protected
    Integer dia(start=-1,fixed=true);
    Real b[4](each start=0,each fixed=true);
    Real u[4](each start=0,each fixed=true) "todas las piezas";
    Real vendido(start=0,fixed=true);
    Real gente(start=0,fixed=true);
    Real primer(start=0,fixed=true) "bebidas del primer día";
    Real e[4](each start=0,each fixed=true);
    Real m[4](each start=0,each fixed=true);
    Real gasto[4](each start=0,each fixed=true);
    Real usan[4](each start=0,each fixed=true);
    Real suma[4](each start=0,each fixed=true);
    Real n[4](each start=0,each fixed=true);
    Real anoche[4](each start=-1,each fixed=true);
    Real anteayer[4](each start=0,each fixed=true) "pedido de la noche anterior";
    Real v;
    Real c;
  algorithm
    when sample(0.9,1) then
      dia:=pre(dia)+1;
      if dia<hasta then
        gente:=pre(gente)+r.y[1];
        vendido:=pre(vendido)+r.y[6]+r.y[7]+r.y[8]+r.y[9];
        if dia==0 then primer:=r.y[2]+r.y[3]+r.y[4]; end if;
        for i in 1:4 loop
          v:=r.y[1+i];
          if i>2 or v>(if i==1 then 5 else 0) then b[i]:=pre(b[i])+v; e[i]:=pre(e[i])+r.y[1]; end if;
          m[i]:=pre(m[i])+r.y[5+i];
          u[i]:=pre(u[i])+r.y[1+i];
          c:=r.y[9+i];
          v:=if i==1 then r.y[2] elseif i==2 then r.y[3] else r.y[2]+r.y[3]+r.y[4];
          if c>0 and pre(anoche[i])>0 and r.y[13+i]<=0 then gasto[i]:=pre(gasto[i])+pre(anoche[i])-c; usan[i]:=pre(usan[i])+v; end if;
          if r.y[17+i]>0 and c>=0 then suma[i]:=pre(suma[i])+c+r.y[17+i]; n[i]:=pre(n[i])+1; conPedido[i]:=max(pre(conPedido[i]),c); end if;
          if r.y[17+i]<=0 and c>=0 and (i==1 or pre(anteayer[i])<=0) then sinPedido[i]:=min(pre(sinPedido[i]),c); end if;
          if dia==0 then inicio[i]:=c; end if;
          if i==3 and r.y[20]>0 and c>=0 and pre(anoche[3])>0 then
            cierreCafe:={min(pre(cierreCafe[1]),c+r.y[20]),max(pre(cierreCafe[2]),c+r.y[20])};
            abreCafe:={min(pre(abreCafe[1]),pre(anoche[3])+r.y[20]),max(pre(abreCafe[2]),pre(anoche[3])+r.y[20])};
          end if;
          anoche[i]:=c;
          anteayer[i]:=r.y[17+i];
        end for;
      end if;
      if dia>=368 and r.y[10]>=0 and r.y[18]>0 then conLeche:=max(pre(conLeche),r.y[10]); end if;
      if dia>=368 and r.y[10]>=0 and r.y[18]<=0 then sinLeche:=min(pre(sinLeche),r.y[10]); end if;
      if dia>=368 and r.y[11]>=0 and r.y[19]>0 then conAvena:=max(pre(conAvena),r.y[11]); end if;
      if dia>=368 and r.y[11]>=0 and r.y[19]<=0 and pre(avenaAnoche)<=0 then sinAvena:=min(pre(sinAvena),r.y[11]); end if;
      avenaAnoche:=r.y[19];
    end when;
    when terminal() then
      for i in 1:4 loop
        quiere[i]:=b[i]/e[i]; precio[i]:=m[i]/u[i]; porBebida[i]:=gasto[i]/usan[i]; tope[i]:=suma[i]/n[i];
      end for;
      escribir(quiere,precio,porBebida,tope,conPedido,sinPedido,inicio,primer,vendido/gente);
    end when;
  end Medir;
  model Historia "El negocio corriendo solo desde el 1 de enero de 2024, comparado noche a noche con los registros"
    extends Negocio;
    parameter Integer del=182 "primer día que se compara: 182 es el 1 de julio de 2024" annotation(Evaluate=false);
    parameter Integer al=365 "último día: 365 es el 31 de diciembre de 2024" annotation(Evaluate=false);
    parameter Real plano=-1 "MXN por persona si siempre gastaran lo mismo" annotation(Evaluate=false);
    Real reg[7](each start=0,each fixed=true) "sumas de los registros";
    Real mod[7](each start=0,each fixed=true) "las mismas sumas en el modelo";
    Real leche_registro(start=0,fixed=true) "L al cerrar; si no contaron, repite el anterior";
    Real leche_modelo(start=0,fixed=true) "L al cerrar";
    Real cafe_registro(start=15.2,fixed=true) "kg al cerrar; si no contaron, repite el anterior";
    Real cafe_modelo(start=0,fixed=true) "kg al cerrar";
    Real iguales[2](each start=0,each fixed=true) "noches en que coinciden en si hay o no: leche, avena";
    Real noches[3](each start=0,each fixed=true) "noches con conteo: leche, avena, café";
    Real cafeMes[13](each start=0,each fixed=true) "kg, suma por mes de lo que se aparta el café";
    Real cafeNoches[13](each start=0,each fixed=true);
    Real misma(start=0,fixed=true) "pedidos de café en la misma noche que los registros";
    Real aparta[3](each start=0,each fixed=true) "se aparta: café kg, venta MXN, venta plana MXN";
  protected
    Integer dia(start=-1,fixed=true);
    Real antes[6](each start=0,each fixed=true);
    Integer mes(start=1,fixed=true);
    constant Integer inicia[13]={31,60,91,121,152,182,213,244,274,305,335,366,397};
    Real hoy[6];
    Real contado[3];
    Real v;
  algorithm
    when sample(0.94,1) then
      dia:=pre(dia)+1;
      hoy:={venta.vendido,leche.vida.recibido,leche.vida.perdido,cafe.encargado.pedidos,avena.vida.recibido,0};
      contado:={leche.encargado.contado,avena.encargado.contado,cafe.encargado.contado};
      mes:=pre(mes);
      if dia>=inicia[mes] then mes:=mes+1; end if;
      cafeMes:=pre(cafeMes);
      cafeNoches:=pre(cafeNoches);
      if registros.y[12]>=0 then cafeMes[mes]:=cafeMes[mes]+abs(contado[3]-registros.y[12]); cafeNoches[mes]:=cafeNoches[mes]+1; end if;
      leche_modelo:=contado[1];
      cafe_modelo:=contado[3];
      if registros.y[10]>=0 then leche_registro:=registros.y[10]; end if;
      if registros.y[12]>=0 then cafe_registro:=registros.y[12]; end if;
      if dia>=del and dia<=al then
        for i in 1:3 loop
          if registros.y[9+i]>=0 then
            noches[i]:=pre(noches[i])+1;
            reg[i]:=pre(reg[i])+(if registros.y[9+i]<=0.01 then 1 else 0);
            mod[i]:=pre(mod[i])+(if contado[i]<=0.05 then 1 else 0);
          end if;
        end for;
        if registros.y[10]>=0 then iguales[1]:=pre(iguales[1])+(if (registros.y[10]<=0.01)==(contado[1]<=0.05) then 1 else 0); end if;
        if registros.y[11]>=0 then iguales[2]:=pre(iguales[2])+(if (registros.y[11]<=0.01)==(contado[2]<=0.05) then 1 else 0); end if;
        if registros.y[12]>=0 then aparta[1]:=pre(aparta[1])+abs(contado[3]-registros.y[12]); end if;
        v:=registros.y[6]+registros.y[7]+registros.y[8]+registros.y[9];
        reg[4]:=pre(reg[4])+v;
        mod[4]:=pre(mod[4])+hoy[1]-pre(antes[1]);
        reg[5]:=pre(reg[5])+registros.y[14];
        mod[5]:=pre(mod[5])+hoy[2]-pre(antes[2]);
        reg[6]:=pre(reg[6])+registros.y[14]-venta.lechePorBebida*registros.y[2];
        mod[6]:=pre(mod[6])+hoy[3]-pre(antes[3]);
        reg[7]:=pre(reg[7])+(if registros.y[20]>0 then 1 else 0);
        mod[7]:=pre(mod[7])+hoy[4]-pre(antes[4]);
        misma:=pre(misma)+(if registros.y[20]>0 and hoy[4]-pre(antes[4])>0 then 1 else 0);
        aparta[2]:=pre(aparta[2])+abs(hoy[1]-pre(antes[1])-v);
        aparta[3]:=pre(aparta[3])+abs(plano*registros.y[1]-v);
      end if;
      antes:=hoy;
    end when;
  end Historia;
  function cuantoUsa "Mínimos cuadrados: cuánto café explica cada cosa, y qué tan seguro es"
    input Real A[:,:] "suma de x por x";
    input Real b[size(A,1)] "suma de x por café usado";
    input Real yy "suma del café usado al cuadrado";
    input Real n "intervalos entre conteos";
    input Real S[size(A,1),:] "qué entra en la explicación";
    output Real kg[size(S,2)];
    output Real mas_menos[size(S,2)] "dos errores estándar";
    output Real error "kg por intervalo";
  protected
    Real I[size(S,2),size(S,2)];
    Real s2;
  algorithm
    I:=Modelica.Math.Matrices.inv(transpose(S)*A*S);
    kg:=I*(transpose(S)*b);
    s2:=(yy-kg*(transpose(S)*b))/(n-size(S,2));
    error:=sqrt(max(0,s2));
    for i in 1:size(S,2) loop
      mas_menos[i]:=2*sqrt(max(0,s2*I[i,i]));
    end for;
  end cuantoUsa;

  model MedirCafe "¿Cuánto café usa cada bebida? Entre un conteo y el siguiente: lo que había, más lo que llegó, menos lo que queda"
    parameter Integer fuente=1 "1 piezas preparadas (comandas), 2 piezas cobradas (pos)" annotation(Evaluate=false);
    Modelica.Blocks.Sources.CombiTimeTable r(tableOnFile=true,tableName="cafe",fileName=Modelica.Utilities.Files.loadResource("modelica://Cafeteria/cafe.txt"),columns=2:20,smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint);
    constant Integer P=11 "ocho bebidas, días, bebidas de julio en adelante, días de temporada de café del día";
    constant Real una[P,1]=[1;1;1;1;1;1;1;1;0;0;0];
    constant Real cada[P,8]=[identity(8);zeros(3,8)];
    constant Real dia1[P,1]=[0;0;0;0;0;0;0;0;1;0;0];
    constant Real sube[P,1]=[0;0;0;0;0;0;0;0;0;1;0];
    constant Real lote[P,1]=[0;0;0;0;0;0;0;0;0;0;1];
    constant Integer C=17 "trece meses, con compra, sin compra, sin bebidas de leche, con ellas";
    Real A[2,P,P](each start=0,each fixed=true);
    Real b[2,P](each start=0,each fixed=true);
    Real yy[2](each start=0,each fixed=true);
    Real n[2](each start=0,each fixed=true);
    Real sx[C,P](each start=0,each fixed=true);
    Real sy[C](each start=0,each fixed=true);
    Real sn[C](each start=0,each fixed=true);
  protected
    Integer d(start=-1,fixed=true);
    Integer w;
    Integer mes(start=1,fixed=true);
    Real x[P](each start=0,each fixed=true) "desde el último conteo";
    Real llego(start=0,fixed=true);
    Real antes(start=-1,fixed=true);
    Real y;
    constant Integer inicia[13]={31,60,91,121,152,182,213,244,274,305,335,366,397};
  algorithm
    when sample(0.9,1) then
      d:=pre(d)+1;
      mes:=pre(mes);
      if d>=inicia[mes] then mes:=mes+1; end if;
      x:=pre(x);
      if fuente==1 then x[1:8]:=x[1:8]+r.y[1:8]; else x[1:8]:=x[1:8]+r.y[9:16]; end if;
      x[9]:=x[9]+1;
      if d>=182 then x[10]:=x[10]+(if fuente==1 then sum(r.y[1:8]) else sum(r.y[9:16])); end if;
      if (d>=154 and d<=167) or (d>=196 and d<=209) or (d>=266 and d<=279) or d>=392 then x[11]:=x[11]+1; end if;
      llego:=pre(llego)+r.y[18];
      A:=pre(A); b:=pre(b); yy:=pre(yy); n:=pre(n); sx:=pre(sx); sy:=pre(sy); sn:=pre(sn); antes:=pre(antes);
      if r.y[17]>=0 then
        if antes>=0 then
          y:=antes+llego-r.y[17];
          w:=if d<182 then 1 else 2;
          if d<366 then
            for i in 1:P loop
              for j in 1:P loop A[w,i,j]:=A[w,i,j]+x[i]*x[j]; end for;
              b[w,i]:=b[w,i]+x[i]*y;
            end for;
            yy[w]:=yy[w]+y*y;
            n[w]:=n[w]+1;
          end if;
          for i in 1:P loop sx[mes,i]:=sx[mes,i]+x[i]; end for;
          sy[mes]:=sy[mes]+y;
          sn[mes]:=sn[mes]+1;
          if d<366 then
            w:=if llego>0 then 14 else 15;
            for i in 1:P loop sx[w,i]:=sx[w,i]+x[i]; end for;
            sy[w]:=sy[w]+y; sn[w]:=sn[w]+1;
            w:=if x[1]+x[2]+x[3]+x[4]<1 then 16 else 17;
            for i in 1:P loop sx[w,i]:=sx[w,i]+x[i]; end for;
            sy[w]:=sy[w]+y; sn[w]:=sn[w]+1;
          end if;
        end if;
        antes:=r.y[17];
        x:=zeros(P);
        llego:=0;
      end if;
    end when;
    when terminal() then
      reporteCafe(fuente,A,b,yy,n,sx,sy,sn,una,cada,dia1,sube,lote,r.y[17]);
    end when;
  end MedirCafe;

  function reporteCafe
    input Integer fuente; input Real A[2,:,:]; input Real b[2,:]; input Real yy[2]; input Real n[2]; input Real sx[:,:]; input Real sy[:]; input Real sn[:];
    input Real una[:,:]; input Real cada[:,:]; input Real dia1[:,:]; input Real sube[:,:]; input Real lote[:,:]; input Real nada;
  protected
    String f="cafe_medidas.md";
    constant String B[8]={"latte","capuchino","cortado","latte_frio","latte_avena","americano","espresso","cafe_del_dia"};
    constant String M[17]={"ene","feb","mar","abr","may","jun","jul","ago","sep","oct","nov","dic","ene 2025","intervalos con compra","intervalos sin compra","sin bebidas con leche","con bebidas con leche"};
    Real k1[1]; Real m1[1]; Real k8[8]; Real m8[8]; Real k2[2]; Real m2[2]; Real k9[9]; Real m9[9]; Real k10[10]; Real m10[10]; Real k3[3]; Real m3[3]; Real e; Real e2; Real r1; Real r8;
    Real T1[size(una,1)] "dosis igual, medida en el primer semestre"; Real T8[size(una,1)]; Real T9[size(una,1)];
    function pon input String t; input String f; algorithm Modelica.Utilities.Streams.print(t,f); end pon;
    function g input Real v; output String s; algorithm s:=String(1000*v,significantDigits=4); end g;
    function fuera "error típico en el segundo semestre, kg por intervalo"
      input Real T[:]; input Real A[:,:]; input Real b[:]; input Real yy; input Real n; output Real e;
    algorithm
      e:=sqrt(max(0,(yy-2*(T*b)+T*(A*T))/n));
    end fuera;
  algorithm
    pon("\n# Café, con las piezas "+(if fuente==1 then "preparadas (comandas)" else "cobradas (pos)")+"\n",f);
    for w in 1:2 loop
      pon("Semestre "+String(w)+": usaron "+String(sum(sy[6*w-5:6*w]))+" kg en "+String(sum(sx[6*w-5:6*w,1:8]))+" bebidas: "+g(sum(sy[6*w-5:6*w])/sum(sx[6*w-5:6*w,1:8]))+" g por bebida. Intervalos: "+String(n[w]),f);
    end for;
    (k1,m1,e):=cuantoUsa(A[1,:,:],b[1,:],yy[1],n[1],una); T1:=una*k1;
    pon("\nUna dosis igual: "+g(k1[1])+" ± "+g(m1[1])+" g. Error ene-jun "+String(e)+" kg, jul-dic "+String(fuera(T1,A[2,:,:],b[2,:],yy[2],n[2])),f);
    (k8,m8,e):=cuantoUsa(A[1,:,:],b[1,:],yy[1],n[1],cada); T8:=cada*k8;
    pon("Dosis por tipo. Error ene-jun "+String(e)+", jul-dic "+String(fuera(T8,A[2,:,:],b[2,:],yy[2],n[2])),f);
    for i in 1:8 loop pon("  "+B[i]+": "+g(k8[i])+" ± "+g(m8[i])+" g",f); end for;
    (k2,m2,e):=cuantoUsa(A[1,:,:],b[1,:],yy[1],n[1],[una,dia1]);
    pon("Una dosis igual más un gasto fijo por día: "+g(k2[1])+" ± "+g(m2[1])+" g y "+g(k2[2])+" ± "+g(m2[2])+" g por día. Error ene-jun "+String(e)+", jul-dic "+String(fuera([una,dia1]*k2,A[2,:,:],b[2,:],yy[2],n[2])),f);
    if fuente==1 then
      Modelica.Utilities.Files.removeFile("medidas_cafe.txt");
      pon("venta.cafePorBebida="+String(k2[1],significantDigits=12)+"\ncafe.fijo.porDia="+String(k2[2],significantDigits=12)+"\ncafe0="+String(15.2+51*k2[1]+k2[2],significantDigits=12),"medidas_cafe.txt");
    end if;
    (k9,m9,e):=cuantoUsa(A[1,:,:],b[1,:],yy[1],n[1],[cada,dia1]); T9:=[cada,dia1]*k9;
    pon("Dosis por tipo más un gasto fijo por día: "+g(k9[9])+" ± "+g(m9[9])+" g por día. Error ene-jun "+String(e)+", jul-dic "+String(fuera(T9,A[2,:,:],b[2,:],yy[2],n[2])),f);
    pon("\nCon todo 2024:",f);
    (k2,m2,e):=cuantoUsa(A[1,:,:]+A[2,:,:],b[1,:]+b[2,:],yy[1]+yy[2],n[1]+n[2],[una,sube]);
    pon("Dosis igual que cambia en julio: "+g(k2[1])+" ± "+g(m2[1])+" g, y desde julio "+g(k2[2])+" ± "+g(m2[2])+" g más. Error "+String(e),f);
    (k9,m9,e):=cuantoUsa(A[1,:,:]+A[2,:,:],b[1,:]+b[2,:],yy[1]+yy[2],n[1]+n[2],[cada,sube]);
    pon("Dosis por tipo que cambia en julio: desde julio "+g(k9[9])+" ± "+g(m9[9])+" g más. Error "+String(e),f);
    (k9,m9,e):=cuantoUsa(A[1,:,:]+A[2,:,:],b[1,:]+b[2,:],yy[1]+yy[2],n[1]+n[2],[cada,dia1]);
    pon("Dosis por tipo más gasto fijo: "+g(k9[9])+" ± "+g(m9[9])+" g por día. Error "+String(e),f);
    for i in 1:8 loop pon("  "+B[i]+": "+g(k9[i])+" ± "+g(m9[i])+" g",f); end for;
    (k2,m2,e2):=cuantoUsa(A[1,:,:]+A[2,:,:],b[1,:]+b[2,:],yy[1]+yy[2],n[1]+n[2],[una,dia1]);
    pon("Una dosis igual más gasto fijo: "+g(k2[1])+" ± "+g(m2[1])+" g y "+g(k2[2])+" ± "+g(m2[2])+" g por día. Error "+String(e2)+". ¿Hacen falta dosis distintas? F = "+String(((e2^2*(n[1]+n[2]-2)-e^2*(n[1]+n[2]-9))/7)/e^2),f);
    (k3,m3,e2):=cuantoUsa(A[1,:,:]+A[2,:,:],b[1,:]+b[2,:],yy[1]+yy[2],n[1]+n[2],[una,dia1,sube]);
    pon("  y si además cambia en julio: gasto fijo "+g(k3[2])+" ± "+g(m3[2])+" g por día, desde julio "+g(k3[3])+" ± "+g(m3[3])+" g más por bebida",f);
    (k3,m3,e2):=cuantoUsa(A[1,:,:]+A[2,:,:],b[1,:]+b[2,:],yy[1]+yy[2],n[1]+n[2],[una,dia1,lote]);
    pon("  y si además hay café de lote en temporada: gasto fijo "+g(k3[2])+" ± "+g(m3[2])+" g por día, en temporada "+g(k3[3])+" ± "+g(m3[3])+" g más por día",f);
    (k10,m10,e):=cuantoUsa(A[1,:,:]+A[2,:,:],b[1,:]+b[2,:],yy[1]+yy[2],n[1]+n[2],[cada,dia1,sube]);
    pon("Todo junto: gasto fijo "+g(k10[9])+" ± "+g(m10[9])+" g por día; desde julio "+g(k10[10])+" ± "+g(m10[10])+" g más. Error "+String(e),f);
    pon("\n| | Intervalos | Café usado, kg | g por bebida | Falta explicar, kg: dosis igual | dosis por tipo | por tipo más fijo |\n| --- | --- | --- | --- | --- | --- | --- |",f);
    for i in 1:17 loop
      if sn[i]>0 then
        pon("| "+M[i]+" | "+String(sn[i])+" | "+String(sy[i],significantDigits=4)+" | "+g(sy[i]/max(1,sum(sx[i,1:8])))+" | "+String(sy[i]-T1*sx[i,:],significantDigits=3)+" | "+String(sy[i]-T8*sx[i,:],significantDigits=3)+" | "+String(sy[i]-T9*sx[i,:],significantDigits=3)+" |",f);
      end if;
    end for;
  end reporteCafe;
  model CafeRegistrado "El nivel de café con lo recibido y lo preparado según los registros, sin ninguna decisión del modelo"
    parameter Real dosis=-1 "kg por bebida" annotation(Evaluate=false);
    parameter Real porDia=0 "kg por día abierto, se venda o no" annotation(Evaluate=false);
    parameter Real cafe0=0 "kg al abrir el primer día" annotation(Evaluate=false);
    Modelica.Blocks.Sources.CombiTimeTable registros(tableOnFile=true,tableName="cafe",fileName=Modelica.Utilities.Files.loadResource("modelica://Cafeteria/cafe.txt"),columns=2:20,smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint) "un renglón por día" annotation(Placement(transformation(extent={{-170,-80},{-140,-50}})));
    Modelica.Blocks.Sources.Pulse abierto(amplitude=1/cierre,width=100*cierre,period=1) "1 al día, repartido en el horario" annotation(Placement(transformation(extent={{-170,-120},{-150,-100}})));
    Modelica.Blocks.Math.Sum bebidas(nin=8) "preparadas ese día" annotation(Placement(transformation(extent={{-60,-75},{-40,-55}})));
    Modelica.Blocks.Math.Gain porBebida(k=dosis) annotation(Placement(transformation(extent={{-20,-75},{0,-55}})));
    Modelica.Blocks.Sources.Constant fijo(k=porDia) annotation(Placement(transformation(extent={{20,-130},{40,-110}})));
    Modelica.Blocks.Math.Product llega annotation(Placement(transformation(extent={{-10,-10},{10,10}},rotation=90,origin={-110,-28})));
    Modelica.Blocks.Math.Product gasta annotation(Placement(transformation(extent={{20,-80},{40,-60}})));
    Modelica.Blocks.Math.Product pierde annotation(Placement(transformation(extent={{70,-120},{90,-100}})));
    SystemDynamics.Sources.Source proveedor annotation(Placement(transformation(extent={{-170,20},{-150,40}})));
    SystemDynamics.Rates.Rate_1 recepcion annotation(Placement(transformation(extent={{-130,10},{-90,50}})));
    SystemDynamics.Levels.Level2b existencia(x0=cafe0) annotation(Placement(transformation(extent={{-50,0},{10,60}})));
    SystemDynamics.Rates.Rate_1 uso annotation(Placement(transformation(extent={{40,40},{80,80}})));
    SystemDynamics.Rates.Rate_1 sinVender annotation(Placement(transformation(extent={{90,-15},{130,25}})));
    SystemDynamics.Sources.Sink enBebidas annotation(Placement(transformation(extent={{150,50},{170,70}})));
    SystemDynamics.Sources.Sink sinCobrar annotation(Placement(transformation(extent={{150,-5},{170,15}})));
    Real cafe_registro(start=15.2,fixed=true) "kg al cerrar; si no contaron, repite el anterior";
    Real cafe_modelo(start=0,fixed=true) "kg al cerrar";
    Real suma[13](each start=0,each fixed=true) "kg, modelo menos conteo, por mes";
    Real noches[13](each start=0,each fixed=true);
    Real absoluto(start=0,fixed=true);
    Real peor(start=0,fixed=true);
  protected
    Integer dia(start=-1,fixed=true);
    Integer mes(start=1,fixed=true);
    constant Integer inicia[13]={31,60,91,121,152,182,213,244,274,305,335,366,397};
  equation
    connect(proveedor.MassInPort1,recepcion.y) annotation(Line(points={{-149,30},{-120,30}},color={95,0,191}));
    connect(recepcion.y1,existencia.u1) annotation(Line(points={{-100,30},{-53,30}},color={95,0,191}));
    connect(uso.y,existencia.u2) annotation(Line(points={{50,60},{26,60},{26,42},{13,42}},color={95,0,191}));
    connect(uso.y1,enBebidas.MassInPort1) annotation(Line(points={{70,60},{149,60}},color={95,0,191}));
    connect(sinVender.y,existencia.u3) annotation(Line(points={{100,5},{26,5},{26,18},{13,18}},color={95,0,191}));
    connect(sinVender.y1,sinCobrar.MassInPort1) annotation(Line(points={{120,5},{149,5}},color={95,0,191}));
    connect(registros.y[18],llega.u1) annotation(Line(points={{-138.5,-65},{-116,-65},{-116,-40}},color={0,0,127}));
    connect(abierto.y,llega.u2) annotation(Line(points={{-149,-110},{-104,-110},{-104,-40}},color={170,110,0}));
    connect(llega.y,recepcion.u) annotation(Line(points={{-110,-17},{-110,9}},color={0,0,127}));
    connect(registros.y[1:8],bebidas.u) annotation(Line(points={{-138.5,-65},{-62,-65}},color={0,0,127}));
    connect(bebidas.y,porBebida.u) annotation(Line(points={{-39,-65},{-22,-65}},color={0,0,127}));
    connect(porBebida.y,gasta.u1) annotation(Line(points={{1,-65},{8,-65},{8,-64},{18,-64}},color={0,0,127}));
    connect(abierto.y,gasta.u2) annotation(Line(points={{-149,-110},{8,-110},{8,-76},{18,-76}},color={170,110,0}));
    connect(gasta.y,uso.u) annotation(Line(points={{41,-70},{60,-70},{60,39}},color={0,0,127}));
    connect(abierto.y,pierde.u1) annotation(Line(points={{-149,-110},{8,-110},{8,-104},{68,-104}},color={170,110,0}));
    connect(fijo.y,pierde.u2) annotation(Line(points={{41,-120},{54,-120},{54,-116},{68,-116}},color={0,0,127}));
    connect(pierde.y,sinVender.u) annotation(Line(points={{91,-110},{110,-110},{110,-16}},color={0,0,127}));
  algorithm
    when sample(0.9,1) then
      dia:=pre(dia)+1;
      mes:=pre(mes);
      if dia>=inicia[mes] then mes:=mes+1; end if;
      suma:=pre(suma);
      noches:=pre(noches);
      cafe_modelo:=existencia.level;
      if registros.y[17]>=0 then
        cafe_registro:=registros.y[17];
        suma[mes]:=suma[mes]+existencia.level-registros.y[17];
        noches[mes]:=noches[mes]+1;
        absoluto:=pre(absoluto)+abs(existencia.level-registros.y[17]);
        peor:=max(pre(peor),abs(existencia.level-registros.y[17]));
      end if;
    end when;
    annotation(preferredView="diagram",Diagram(coordinateSystem(extent={{-180,-140},{180,90}})));
  end CafeRegistrado;
  package Visitas "¿Por qué entra menos gente desde noviembre? Lee visitas.txt, compara explicaciones y escribe visitas.md"
    constant Integer K=14 "constante, seis días de semana, festivo, llueve, cuánto llueve, cuatro del avance del mes";
    constant Integer corte=301 "28 de octubre de 2024";

    function leer
      input String archivo; input Integer n; input Integer c; output Real T[n,c];
    protected
      String L; Integer i; Real v;
    algorithm
      for f in 1:n loop
        L:=Modelica.Utilities.Streams.readLine(archivo,f+2);
        i:=1;
        for j in 1:c loop
          (v,i):=Modelica.Utilities.Strings.scanReal(L,i);
          T[f,j]:=v;
        end for;
      end for;
    end leer;

    function calendario "Lo que se espera de un día por su fecha y su lluvia"
      input Real T[:,:]; output Real X[size(T,1),14];
    protected
      Real a;
      constant Real p=6.283185307179586;
    algorithm
      X:=zeros(size(T,1),14);
      for f in 1:size(T,1) loop
        X[f,1]:=1;
        for d in 1:6 loop X[f,1+d]:=if abs(T[f,2]-d)<0.5 then 1 else 0; end for;
        X[f,8]:=T[f,3];
        X[f,9]:=if T[f,4]>=1 then 1 else 0;
        X[f,10]:=if T[f,4]>=1 then log(1+T[f,4]) else 0;
        a:=p*T[f,6];
        X[f,11]:=cos(a); X[f,12]:=sin(a); X[f,13]:=cos(2*a); X[f,14]:=sin(2*a);
      end for;
    end calendario;

    function ajusta "Mínimos cuadrados con errores que respetan que los días de una semana se parecen"
      input Real X[:,:]; input Real y[size(X,1)]; input Boolean usa[size(X,1)];
      output Real b[size(X,2)]; output Real ee[size(X,2)]; output Real rss; output Integer n; output Real u[size(X,1)];
    protected
      Integer k=size(X,2); Integer S=div(size(X,1)-1,7)+1;
      Real A[size(X,2),size(X,2)]; Real I[size(X,2),size(X,2)]; Real c[size(X,2)]; Real G[div(size(X,1)-1,7)+1,size(X,2)]; Real V[size(X,2),size(X,2)]; Integer s; Integer g; Boolean hay[div(size(X,1)-1,7)+1];
    algorithm
      A:=zeros(k,k); c:=zeros(k); G:=zeros(S,k); n:=0; rss:=0; hay:=fill(false,S);
      for f in 1:size(X,1) loop
        if usa[f] then
          n:=n+1;
          for i in 1:k loop
            if X[f,i]<>0 then
              c[i]:=c[i]+X[f,i]*y[f];
              for j in 1:k loop A[i,j]:=A[i,j]+X[f,i]*X[f,j]; end for;
            end if;
          end for;
        end if;
      end for;
      // lo que no ocurre en los días elegidos no cuenta
      for i in 1:k loop if A[i,i]<=0 then A[i,i]:=1; end if; end for;
      I:=Modelica.Math.Matrices.inv(A); b:=I*c; u:=y-X*b;
      for f in 1:size(X,1) loop
        if usa[f] then
          rss:=rss+u[f]^2; s:=div(f-1,7)+1; hay[s]:=true;
          for i in 1:k loop G[s,i]:=G[s,i]+X[f,i]*u[f]; end for;
        end if;
      end for;
      g:=0; for i in 1:S loop if hay[i] then g:=g+1; end if; end for;
      V:=I*(transpose(G)*G)*I*(g/max(1,g-1));
      for i in 1:k loop ee[i]:=sqrt(max(0,V[i,i])); end for;
    end ajusta;

    function pct "cambio en % con dos errores estándar"
      input Real b; input Real e; output String s;
    protected
      Real a; Real h;
    algorithm
      a:=100*(exp(b)-1); h:=100*exp(b)*2*e;
      s:=(if a>=0 then "+" else "")+String(a,format=".1f")+" (±"+String(h,format=".1f")+")";
    end pct;

    function junta "pone las columnas de B a la derecha de A"
      input Real A[:,:]; input Real B[:,:]; output Real C[size(A,1),size(A,2)+size(B,2)];
    algorithm
      for f in 1:size(A,1) loop
        for j in 1:size(A,2) loop C[f,j]:=A[f,j]; end for;
        for j in 1:size(B,2) loop C[f,size(A,2)+j]:=B[f,j]; end for;
      end for;
    end junta;

    function una "una sola columna"
      input Real x[:]; output Real C[size(x,1),1];
    algorithm
      for f in 1:size(x,1) loop C[f,1]:=x[f]; end for;
    end una;

    function tramo "1 en los días desde a hasta b, contados desde 0"
      input Integer n; input Integer a; input Integer b; output Real x[n];
    algorithm
      for f in 1:n loop x[f]:=if f-1>=a and f-1<=b then 1 else 0; end for;
    end tramo;

    function pon
      input String t; input String f;
    algorithm
      Modelica.Utilities.Streams.print(t,f);
    end pon;

    function investigar
      input String datos; input String salida; input String semanas; input Integer N; output Boolean ok;
    protected
      Real T[N,30]; Real X[N,14]; Real y[N]; Real z[N]; Boolean todo[N]; Boolean antes[N]; Boolean lab[N]; Boolean sel[N]; Boolean lleva[N]; String m; Real eeEnero;
      Real P[N,3]; Real b17[17]; Real e17[17]; Real b18[18]; Real e18[18]; Real b14[14]; Real e14[14]; Real b15[15]; Real e15[15]; Real b16[16]; Real e16[16]; Real rss; Real r0; Real r1; Real rmin; Integer n; Real u[N]; Real x1[N]; Real x2[N];
      Integer mejor; Real perfil[N]; Real infla; Integer lo; Integer hi; Real mu; Real sd; Real a; Real c; Real W[57]; Integer nw[57]; Integer racha; Integer peor; Real minimo; Real maximo; Real B[57,2];
      constant String F[4]={"7 a 10 h","10 a 13 h","13 a 16 h","16 a 20 h"};
      constant Real tau[5]={15,30,60,120,240};
    algorithm
      Modelica.Utilities.Files.removeFile(salida); Modelica.Utilities.Files.removeFile(semanas);
      T:=leer(datos,N,30); X:=calendario(T); todo:=fill(true,N);
      for f in 1:N loop y[f]:=log(T[f,7]); antes[f]:=f-1<corte; lab[f]:=T[f,2]<5.5; end for;
      P:=junta(junta(una(tramo(N,corte,349)),una(tramo(N,350,371))),una(tramo(N,372,395)));
      pon("# Visitas\n\nTodo contra lo que se espera por día de la semana, festivo, lluvia y avance del mes. Entre paréntesis, dos errores estándar, agrupando por semana.\n\n| | 28 oct a 15 dic | 16 dic a 6 ene | 7 a 30 ene |\n| --- | --- | --- | --- |",salida);
      (b17,e17,r0,n,u):=ajusta(junta(X,P),y,todo);
      eeEnero:=e17[17];
      pon("| Entradas, sensor, % | "+pct(b17[15],e17[15])+" | "+pct(b17[16],e17[16])+" | "+pct(b17[17],e17[17])+" |",salida);
      for f in 1:N loop z[f]:=log(T[f,14]); x1[f]:=1-T[f,16]; end for;
      (b18,e18,rss,n,u):=ajusta(junta(junta(X,una(x1)),P),z,todo);
      pon("| Folios, caja, % (descontando la falta de leche) | "+pct(b18[16],e18[16])+" | "+pct(b18[17],e18[17])+" | "+pct(b18[18],e18[18])+" |",salida);
      for f in 1:N loop z[f]:=log(T[f,15]); end for;
      (b18,e18,rss,n,u):=ajusta(junta(junta(X,una(x1)),P),z,todo);
      pon("| Sentados, salón, % (descontando la falta de leche) | "+pct(b18[16],e18[16])+" | "+pct(b18[17],e18[17])+" | "+pct(b18[18],e18[18])+" |",salida);
      for h in 1:4 loop
        for f in 1:N loop z[f]:=log(T[f,7+h]+0.5); end for;
        for f in 1:N loop sel[f]:=lab[f]; end for;
        (b17,e17,rss,n,u):=ajusta(junta(X,P),z,sel);
        pon("| Entradas de "+F[h]+", lunes a sábado, % | "+pct(b17[15],e17[15])+" | "+pct(b17[16],e17[16])+" | "+pct(b17[17],e17[17])+" |",salida);
      end for;

      pon("\n## ¿Cuándo empieza y qué forma tiene?\n",salida);
      (b14,e14,r0,n,u):=ajusta(X,y,todo);
      rmin:=1e9; mejor:=0;
      for s in 60:380 loop
        (b15,e15,rss,n,u):=ajusta(junta(X,una(tramo(N,s,395))),y,todo); perfil[s]:=rss;
        if rss<rmin then rmin:=rss; mejor:=s; b18[1]:=b15[15]; e18[1]:=e15[15]; end if;
      end for;
      infla:=max(1,e18[1]^2/(rmin/(n-15)*1/(mejor*(396-mejor)/396)));
      lo:=mejor; hi:=mejor;
      for s in 60:380 loop if (perfil[s]/rmin-1)*(n-15)<3.84*infla then lo:=min(lo,s); hi:=max(hi,s); end if; end for;
      pon("Escalón: empieza el día "+String(mejor)+" (0 es el 1 de enero de 2024; 301, el 28 de octubre), entre "+String(lo)+" y "+String(hi)+". Tamaño "+pct(b18[1],e18[1])+" %. Las semanas inflan la varianza "+String(infla,format=".1f")+" veces.\n\n| Forma | Explica de lo que el calendario no explica, % |\n| --- | --- |\n| Escalón que dura hasta hoy | "+String(100*(1-rmin/r0),format=".1f")+" |",salida);
      r1:=1e9; for s in 60:300 loop for f in 1:N loop x1[f]:=max(0,f-1-s)/100; end for; (b15,e15,rss,n,u):=ajusta(junta(X,una(x1)),y,todo); if rss<r1 then r1:=rss; lo:=s; end if; end for;
      pon("| Rampa desde el día "+String(lo)+" | "+String(100*(1-r1/r0),format=".1f")+" |",salida);
      for f in 1:N loop x1[f]:=(f-1)/365; end for; (b15,e15,rss,n,u):=ajusta(junta(X,una(x1)),y,todo);
      pon("| Baja pareja todo el año | "+String(100*(1-rss/r0),format=".1f")+" |",salida);
      for i in 1:5 loop for f in 1:N loop x1[f]:=1-exp(-(f-1)/tau[i]); end for; (b15,e15,rss,n,u):=ajusta(junta(X,una(x1)),y,todo);
        pon("| Desgaste constante desde enero, con memoria de "+String(integer(tau[i]))+" días | "+String(100*(1-rss/r0),format=".1f")+" (cambio "+pct(b15[15],e15[15])+" %) |",salida); end for;
      for f in 1:N loop x1[f]:=(f-1)/365; end for; (b15,e15,rss,n,u):=ajusta(junta(X,una(x1)),y,antes);
      pon("\nDe enero a octubre, sin contar lo que sigue, la tendencia es "+pct(b15[15],e15[15])+" % por año.",salida);
      (b16,e16,rss,n,u):=ajusta(junta(junta(X,una(x1)),una(tramo(N,corte,395))),y,todo);
      pon("Las dos juntas en los 13 meses: baja pareja "+pct(b16[15],e16[15])+" % por año y, además, escalón el 28 de octubre "+pct(b16[16],e16[16])+" %. Explican "+String(100*(1-rss/r0),format=".1f")+" %.",salida);

      pon("\n## ¿Puede ser una racha?\n",salida);
      (b14,e14,rss,n,u):=ajusta(X,y,antes); W:=zeros(57); nw:=fill(0,57);
      for f in 1:N loop W[div(f-1,7)+1]:=W[div(f-1,7)+1]+u[f]; nw[div(f-1,7)+1]:=nw[div(f-1,7)+1]+1; end for;
      for s in 1:57 loop W[s]:=W[s]/nw[s]; end for;
      racha:=0; peor:=0; for s in 1:43 loop if W[s]<0 then racha:=racha+1; peor:=max(peor,racha); else racha:=0; end if; end for;
      minimo:=1e9; maximo:=-1e9; for s in 1:37 loop a:=sum(W[s:s+6])/7; minimo:=min(minimo,a); maximo:=max(maximo,a); end for;
      racha:=0; for s in 44:57 loop if W[s]<0 then racha:=racha+1; end if; end for;
      pon("Siete semanas seguidas, promedio contra lo esperado. De enero a octubre: de "+String(100*(exp(minimo)-1),format=".1f")+" a "+String(100*(exp(maximo)-1),format=".1f")+" %. Del 28 de octubre al 15 de diciembre: "+String(100*(exp(sum(W[44:50])/7)-1),format=".1f")+" %.\nRacha más larga por debajo de lo esperado antes: "+String(peor)+" semanas. Desde el 28 de octubre: "+String(racha)+" de 14 semanas por debajo.",salida);

      pon("\n## Explicaciones rivales\n",salida);
      for f in 1:N loop x1[f]:=(T[f,5]-24)/10; x2[f]:=x1[f]^2; end for;
      (b16,e16,rss,n,u):=ajusta(junta(junta(X,una(x1)),una(x2)),y,antes); a:=0; c:=0;
      for f in 302:350 loop a:=a+(b16[15]*x1[f]+b16[16]*x2[f])/49; end for; for f in 1:301 loop c:=c+(b16[15]*x1[f]+b16[16]*x2[f])/301; end for;
      pon("- Temperatura: por lo visto de enero a octubre, la de noviembre cambiaría las entradas "+String(100*(exp(a-c)-1),format=".1f")+" %.",salida);
      for f in 1:N loop sel[f]:=(f-1>=6 and f-1<=29) or f-1>=372; end for; x2:=tramo(N,372,395);
      (b15,e15,rss,n,u):=ajusta(junta(X,una(x2)),y,sel);
      pon("- Temporada: 7 a 30 de enero de 2025 contra 7 a 30 de enero de 2024, "+pct(b15[15],e15[15])+" %.",salida);
      for h in 1:4 loop
        for f in 1:N loop z[f]:=log(T[f,7+h]+0.5); x1[f]:=(f-1)/365; end for;
        for f in 1:N loop lleva[f]:=sel[f] and lab[f]; end for;
        (b15,e15,rss,n,u):=ajusta(junta(X,una(x2)),z,lleva); m:="  - "+F[h]+": enero contra enero "+pct(b15[15],e15[15])+" %";
        for f in 1:N loop lleva[f]:=antes[f] and lab[f]; end for;
        (b15,e15,rss,n,u):=ajusta(junta(X,una(x1)),z,lleva); m:=m+"; tendencia de enero a octubre "+pct(b15[15],e15[15])+" % por año";
        for f in 1:N loop lleva[f]:=lab[f] and f-1>=corte and (f-1<=349 or f-1>=372); end for;
        (b15,e15,rss,n,u):=ajusta(junta(X,una(x2)),z,lleva); m:=m+"; enero de 2025 contra noviembre "+pct(b15[15],e15[15])+" %";
        pon(m,salida);
      end for;
      for f in 1:N loop z[f]:=log(T[f,11]+0.5)-log(T[f,8]+0.5); lleva[f]:=sel[f] and lab[f]; end for;
      (b15,e15,rss,n,u):=ajusta(junta(X,una(x2)),z,lleva);
      pon("  - la tarde contra la mañana, enero contra enero: "+pct(b15[15],e15[15])+" %",salida);
      for f in 1:N loop x1[f]:=1-T[f,16]; end for; (b15,e15,rss,n,u):=ajusta(junta(X,una(x1)),y,antes);
      pon("- Ese mismo día sin leche: "+pct(b15[15],e15[15])+" % de entradas.",salida);
      pon("- ¿La leche pega distinto según la hora? Antes del 28 de octubre:",salida);
      for h in 1:4 loop
        a:=0; c:=0; mu:=0; sd:=0; r0:=0; r1:=0;
        for f in 1:N loop
          if antes[f] then
            if T[f,16]>0.5 then a:=a+T[f,26+h]; c:=c+T[f,22+h]; mu:=mu+T[f,18+h]; sd:=sd+T[f,7+h]; else r0:=r0+T[f,18+h]; r1:=r1+T[f,7+h]; end if;
          end if;
        end for;
        pon("  - "+F[h]+": "+String(100*a/c,format=".1f")+" % de las piezas lleva leche; folios por cada 100 que entran, "+String(100*mu/sd,format=".1f")+" con leche y "+String(100*r0/r1,format=".1f")+" sin leche",salida);
      end for;
      pon("- Operación de las cuatro semanas anteriores (fila por cada 100 que entran, mesas llenas, días sin leche):",salida);
      for h in 1:3 loop
        x1:=zeros(N); mu:=0; sd:=0;
        for f in 29:N loop a:=0; c:=0; for g in f-28:f-1 loop a:=a+(if h==1 then T[g,12] elseif h==2 then T[g,13] else 1-T[g,16]); c:=c+(if h==1 then T[g,7] else 1); end for; x1[f]:=a/c; end for;
        for f in 29:301 loop mu:=mu+x1[f]/273; end for; for f in 29:301 loop sd:=sd+(x1[f]-mu)^2/272; end for; sd:=sqrt(sd);
        for f in 1:N loop x1[f]:=if f>=29 then (x1[f]-mu)/sd else 0; sel[f]:=f>=29 and f<=301; end for;
        (b15,e15,rss,n,u):=ajusta(junta(X,una(x1)),y,sel); a:=0; for f in 302:350 loop a:=a+x1[f]/49; end for;
        pon("  - "+(if h==1 then "fila" elseif h==2 then "mesas llenas" else "días sin leche")+": una desviación más, "+pct(b15[15],e15[15])+" % de entradas; en noviembre estaba a "+String(a,format=".1f")+" desviaciones, explicaría "+String(100*(exp(a*b15[15])-1),format=".1f")+" %",salida);
      end for;
      a:=0; c:=0; mu:=0; sd:=0; r0:=0; n:=0;
      for f in 367:394 loop if lab[f] then n:=n+1; a:=a+log(T[f,17]); c:=c+y[f]; end if; end for; a:=a/n; c:=c/n;
      for f in 367:394 loop if lab[f] then mu:=mu+(log(T[f,17])-a)^2; sd:=sd+(y[f]-c)^2; r0:=r0+(log(T[f,17])-a)*(y[f]-c); end if; end for;
      pon("- Calle, 1 a 28 de enero de 2025, lunes a sábado: los peatones varían "+String(100*sqrt(mu/(n-1)),format=".1f")+" % de un día a otro y las entradas "+String(100*sqrt(sd/(n-1)),format=".1f")+" %; correlación "+String(r0/sqrt(mu*sd),format=".2f")+" en "+String(n)+" días. Antes de enero no hay conteo.",salida);

      pon("\n## ¿Qué haría falta ver?\n\nSi la falta de leche hubiera ido gastando la clientela, con leche debería regresar. Días con leche para que el regreso supere el error de comparar cuatro semanas con otras cuatro:\n",salida);
      for i in 3:5 loop
        for f in 1:N loop x1[f]:=1-exp(-(f-1)/tau[i]); end for; (b15,e15,rss,n,u):=ajusta(junta(X,una(x1)),y,todo);
        a:=-b15[15]*(1-exp(-369/tau[i])); c:=2*sqrt(2)*eeEnero; 
        pon("- Memoria de "+String(integer(tau[i]))+" días: del 5 al 30 de enero habría regresado "+String(100*(exp(a*(1-tau[i]/26*(1-exp(-26/tau[i]))))-1),format=".1f")+" %, y el error es "+String(100*(exp(c)-1),format=".1f")+" %. Se vería hacia el día "+(if a>c then String(integer(-tau[i]*log(1-c/a))+14) else "nunca")+".",salida);
      end for;

      // por semana, para graficar en OMPlot
      B:=zeros(57,2);
      for h in 1:2 loop
        for f in 1:N loop z[f]:=log(T[f,if h==1 then 8 else 11]+0.5); sel[f]:=antes[f] and lab[f]; end for;
        (b14,e14,rss,n,u):=ajusta(X,z,sel);
        for s in 1:57 loop c:=0; for f in 7*s-6:min(N,7*s) loop if lab[f] then B[s,h]:=B[s,h]+u[f]; c:=c+1; end if; end for; B[s,h]:=if c>0 then B[s,h]/c else B[s-1,h]; end for;
      end for;
      pon("#1\ndouble semanas(57,4)",semanas);
      for s in 1:57 loop pon(String(7*(s-1))+" "+String(100*exp(W[s]),format=".3f")+" "+String(100*exp(B[s,1]),format=".3f")+" "+String(100*exp(B[s,2]),format=".3f"),semanas); end for;
      ok:=true;
    end investigar;

    model Investigar "Corre investigar ya compilado: omc no compila las funciones que se llaman desde un guion"
      parameter String datos="visitas.txt" annotation(Evaluate=false);
      parameter Integer dias=396 annotation(Evaluate=false);
      Boolean listo(start=false,fixed=true);
    algorithm
      when terminal() then
        listo:=investigar(datos,"visitas.md","semanas.txt",dias);
      end when;
    end Investigar;

    model Semanas "Entradas de cada semana contra lo esperado, para graficar"
      Modelica.Blocks.Sources.CombiTimeTable t(tableOnFile=true,tableName="semanas",fileName="semanas.txt",columns=2:4,smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint);
      Real todo_el_dia=t.y[1] "%";
      Real manana=t.y[2] "%, 7 a 10 h";
      Real tarde=t.y[3] "%, 16 a 20 h";
      Real lo_esperado=100;
    end Semanas;
  end Visitas;
  annotation(uses(Modelica(version="4.0.0"),SystemDynamics(version="2.1.2")));
end Cafeteria;
