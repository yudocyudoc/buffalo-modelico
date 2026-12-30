within ;
package Salon63DS
  import Modelica.Blocks.Interfaces.RealInput;
  import Modelica.Blocks.Interfaces.RealOutput;
  constant Real eps=1e-8;
  constant Real dia=86400;
  constant Real inicioContraste=28*dia;
  constant Real finEstudio=84*dia;

  model Nivel
    parameter Real inicial=0;
    RealInput entra annotation(Placement(transformation(extent={{-120,-20},{-80,20}})));
    RealInput sale annotation(Placement(transformation(extent={{80,-20},{120,20}},rotation=180)));
    RealOutput x(start=inicial,fixed=true) annotation(Placement(transformation(extent={{-10,90},{10,110}},rotation=90)));
  equation
    der(x)=entra-sale;
    assert(noEvent(x>=-0.01),"Nivel negativo");
  annotation(Icon(graphics={Rectangle(extent={{-80,80},{80,-80}},lineColor={0,0,127},fillColor={220,235,250},fillPattern=FillPattern.Solid),Text(extent={{-80,20},{80,-20}},textString="%name")}));
  end Nivel;

  model Demanda
    parameter Real beta=0 annotation(Evaluate=false);
    parameter Real esperaObjetivo=240;
    RealInput base[5] annotation(Placement(transformation(extent={{-120,50},{-80,90}})));
    RealInput espera annotation(Placement(transformation(extent={{-120,-90},{-80,-50}})));
    RealOutput oportunidades[5] annotation(Placement(transformation(extent={{90,-10},{110,10}})));
    RealInput rechazo annotation(Placement(transformation(extent={{-120,-20},{-80,20}})));
    Real rechazoRecordado(start=0,fixed=true);
    Real clientes(start=1,fixed=true) "Acervo relativo de demanda habitual";
    Real esperaRecordada(start=240,fixed=true) "s";
    Real altas "fraccion/s";
    Real bajas "fraccion/s";
    Real objetivo;
  equation
    objetivo=min(1.2,max(0.8,1+beta*(1-esperaRecordada/esperaObjetivo-rechazoRecordado)));
    altas=max(0,objetivo-clientes)/(3*dia);
    bajas=max(0,clientes-objetivo)/(3*dia);
    der(clientes)=altas-bajas;
    der(esperaRecordada)=if sum(base)>eps then (espera-esperaRecordada)/21600 else 0;
    der(rechazoRecordado)=if sum(base)>eps then (rechazo-rechazoRecordado)/21600 else 0;
    oportunidades=base*clientes;
  annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},fillColor={230,242,224},fillPattern=FillPattern.Solid,lineColor={78,117,65}),Text(extent={{-90,25},{90,-25}},textString="Demanda / memoria")}));
  end Demanda;

  model Asignacion
    parameter Real umbral=120 "Espera visible antes de desistir, s";
    parameter Real escala=360;
    parameter Real tauAsignacion=60 "Aproximacion fluida de oportunidad de asignacion, s";
    RealInput demanda[5] "salon 1-2, salon 3-4, salon >4, llevar, envio" annotation(Placement(transformation(extent={{-120,40},{-80,80}})));
    RealInput libres[2] annotation(Placement(transformation(extent={{-120,-20},{-80,20}})));
    RealInput esperaVisible annotation(Placement(transformation(extent={{-120,-80},{-80,-40}})));
    RealOutput admitidos[5] "mesa2, mesa4 pequena, mesa4 grande, llevar, envio" annotation(Placement(transformation(extent={{90,-10},{110,10}})));
    RealOutput sinMesa[2] "grupos pequenos, grandes" annotation(Placement(transformation(extent={{90,-60},{110,-40}})));
    RealOutput noForma annotation(Placement(transformation(extent={{90,40},{110,60}})));
    Real pNoForma;
    Real pasan[5];
  equation
    pNoForma=min(0.95,max(0,(esperaVisible-umbral)/escala));
    for i in 1:4 loop
      pasan[i]=demanda[i]*(1-pNoForma);
    end for;
    pasan[5]=demanda[5];
    noForma=sum(demanda)-sum(pasan);
    admitidos[3]=min(pasan[2],max(0,libres[2])/tauAsignacion);
    admitidos[1]=min(pasan[1],max(0,libres[1])/tauAsignacion);
    admitidos[2]=min(pasan[1]-admitidos[1],max(0,libres[2]/tauAsignacion-admitidos[3]));
    sinMesa[1]=pasan[1]-admitidos[1]-admitidos[2];
    sinMesa[2]=pasan[2]-admitidos[3]+pasan[3];
    admitidos[4]=pasan[4];
    admitidos[5]=pasan[5];
    // No convertir a llevar a quienes ya se contabilizaron como perdidos.
  annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},fillColor={240,235,220},fillPattern=FillPattern.Solid,lineColor={127,95,40}),Text(extent={{-90,25},{90,-25}},textString="Asignacion")}));
  end Asignacion;

  model Servicio
    parameter Real tCaja=45 "s/grupo" annotation(Evaluate=false);
    parameter Real tBarra=90 "s/bebida" annotation(Evaluate=false);
    parameter Real paciencia=480;
    RealInput llegan[5] annotation(Placement(transformation(extent={{-120,50},{-80,90}})));
    RealInput cajeros annotation(Placement(transformation(extent={{-120,10},{-80,50}})));
    RealInput baristas annotation(Placement(transformation(extent={{-120,-30},{-80,10}})));
    RealInput limpiezaActiva annotation(Placement(transformation(extent={{-120,-70},{-80,-30}})));
    RealInput bebidas[5] annotation(Placement(transformation(extent={{-120,-110},{-80,-70}})));
    RealOutput cobran[5] annotation(Placement(transformation(extent={{90,60},{110,80}})));
    RealOutput abandonan[5] annotation(Placement(transformation(extent={{90,30},{110,50}})));
    RealOutput entregan[5] annotation(Placement(transformation(extent={{90,0},{110,20}})));
    RealOutput esperaCaja annotation(Placement(transformation(extent={{90,-30},{110,-10}})));
    RealOutput esperaBarra annotation(Placement(transformation(extent={{90,-60},{110,-40}})));
    RealOutput ocioBarra annotation(Placement(transformation(extent={{90,-90},{110,-70}})));
    Nivel caja[5] annotation(Placement(transformation(extent={{-65,0},{-25,40}})));
    Nivel barra[5] annotation(Placement(transformation(extent={{20,0},{60,40}})));
    Real totalCaja, trabajoBarra, rateCaja, rateBebidas, disponibleBarra;
  equation
    totalCaja=sum(max(0,caja[i].x) for i in 1:5);
    trabajoBarra=sum(max(0,barra[i].x)*bebidas[i] for i in 1:5);
    disponibleBarra=max(0,baristas-min(baristas,max(0,limpiezaActiva)));
    rateCaja=min(totalCaja,max(0,cajeros))/tCaja;
    rateBebidas=min(trabajoBarra,disponibleBarra)/tBarra;
    esperaCaja=min(1800,tCaja*totalCaja/max(0.25,cajeros));
    esperaBarra=min(3600,tBarra*trabajoBarra/max(0.25,disponibleBarra));
    ocioBarra=max(0,disponibleBarra-trabajoBarra);
    for i in 1:5 loop
      caja[i].entra=if i<5 then llegan[i] else 0;
      cobran[i]=rateCaja*max(0,caja[i].x)/max(eps,totalCaja);
      abandonan[i]=if i<5 then max(0,caja[i].x)/paciencia*min(1,max(0,(esperaCaja-60)/paciencia)) else 0;
      caja[i].sale=cobran[i]+abandonan[i];
      barra[i].entra=if i==5 then llegan[i] else cobran[i];
      entregan[i]=rateBebidas*max(0,barra[i].x)/max(eps,trabajoBarra);
      barra[i].sale=entregan[i];
    end for;
  annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},fillColor={224,237,252},fillPattern=FillPattern.Solid,lineColor={50,88,132}),Text(extent={{-90,25},{90,-25}},textString="Caja / barra")}));
  end Servicio;

  model CicloMesa
    parameter Real N=1;
    RealInput reserva annotation(Placement(transformation(extent={{-120,50},{-80,90}})));
    RealInput cancela annotation(Placement(transformation(extent={{-120,-10},{-80,30}})));
    RealInput entrega annotation(Placement(transformation(extent={{-120,-70},{-80,-30}})));
    RealInput saleSalon annotation(Placement(transformation(extent={{80,50},{120,90}},rotation=180)));
    RealInput empiezaLimpieza annotation(Placement(transformation(extent={{80,-10},{120,30}},rotation=180)));
    RealInput terminaLimpieza annotation(Placement(transformation(extent={{80,-70},{120,-30}},rotation=180)));
    Nivel libre(inicial=N) annotation(Placement(transformation(extent={{-85,20},{-55,50}})));
    Nivel reservada annotation(Placement(transformation(extent={{-40,20},{-10,50}})));
    Nivel ocupada annotation(Placement(transformation(extent={{5,20},{35,50}})));
    Nivel sucia annotation(Placement(transformation(extent={{50,20},{80,50}})));
    Nivel limpiando annotation(Placement(transformation(extent={{50,-60},{80,-30}})));
    Modelica.Blocks.Math.Add sumaLibres annotation(Placement(transformation(extent={{-83,-55},{-63,-35}})));
    Modelica.Blocks.Math.Add sumaReservas annotation(Placement(transformation(extent={{-38,-55},{-18,-35}})));
  equation
    connect(reserva,libre.sale) annotation(Line(points={{-100,70},{-48,70},{-48,35},{-55,35}},color={0,0,127}));
    connect(reserva,reservada.entra) annotation(Line(points={{-100,70},{-45,70},{-45,35},{-40,35}},color={0,0,127}));
    connect(cancela,sumaLibres.u1) annotation(Line(points={{-100,10},{-93,10},{-93,-39},{-85,-39}},color={0,0,127}));
    connect(terminaLimpieza,sumaLibres.u2) annotation(Line(points={{100,-50},{90,-75},{-95,-75},{-95,-51},{-85,-51}},color={0,0,127}));
    connect(sumaLibres.y,libre.entra) annotation(Line(points={{-62,-45},{-51,-45},{-51,-4},{-91,-4},{-91,35},{-85,35}},color={0,0,127}));
    connect(cancela,sumaReservas.u1) annotation(Line(points={{-100,10},{-47,10},{-47,-39},{-40,-39}},color={0,0,127}));
    connect(entrega,sumaReservas.u2) annotation(Line(points={{-100,-50},{-40,-50}},color={0,0,127}));
    connect(sumaReservas.y,reservada.sale) annotation(Line(points={{-17,-45},{-8,-45},{-8,35},{-10,35}},color={0,0,127}));
    connect(entrega,ocupada.entra) annotation(Line(points={{-100,-50},{0,-65},{0,35},{5,35}},color={0,0,127}));
    connect(saleSalon,ocupada.sale) annotation(Line(points={{100,70},{40,70},{40,35},{35,35}},color={0,0,127}));
    connect(saleSalon,sucia.entra) annotation(Line(points={{100,70},{44,70},{44,35},{50,35}},color={0,0,127}));
    connect(empiezaLimpieza,sucia.sale) annotation(Line(points={{100,10},{90,10},{90,35},{80,35}},color={0,0,127}));
    connect(empiezaLimpieza,limpiando.entra) annotation(Line(points={{100,10},{44,10},{44,-45},{50,-45}},color={0,0,127}));
    connect(terminaLimpieza,limpiando.sale) annotation(Line(points={{100,-50},{87,-50},{87,-45},{80,-45}},color={0,0,127}));
    assert(noEvent(abs(libre.x+reservada.x+ocupada.x+sucia.x+limpiando.x-N)<0.02),"Conservacion mesas");
  annotation(Diagram(coordinateSystem(extent={{-100,-100},{100,100}})),Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},fillColor={232,225,242},fillPattern=FillPattern.Solid,lineColor={119,68,142}),Text(extent={{-90,20},{90,-20}},textString="%name")}));
  end CicloMesa;

  model Salon
    parameter Real mesas[2]={3,1} annotation(Evaluate=false);
    parameter Boolean compartida=true annotation(Evaluate=false);
    parameter Real multiplicadorLimpieza=1 annotation(Evaluate=false);
    parameter Real factorMesa4=1 annotation(Evaluate=false);
    RealInput reservas[2] annotation(Placement(transformation(extent={{-120,80},{-80,120}})));
    RealInput cancelaciones[2] annotation(Placement(transformation(extent={{-120,40},{-80,80}})));
    RealInput entregas[2] annotation(Placement(transformation(extent={{-120,0},{-80,40}})));
    RealInput estancia annotation(Placement(transformation(extent={{-120,-40},{-80,0}})));
    RealInput tLimpieza annotation(Placement(transformation(extent={{-120,-80},{-80,-40}})));
    RealInput baristas annotation(Placement(transformation(extent={{-120,-120},{-80,-80}})));
    RealInput ocio annotation(Placement(transformation(extent={{-20,-120},{20,-80}},rotation=90)));
    RealOutput libres[2] annotation(Placement(transformation(extent={{90,60},{110,80}})));
    RealOutput ocupadas[2] annotation(Placement(transformation(extent={{90,30},{110,50}})));
    RealOutput sucias[2] annotation(Placement(transformation(extent={{90,0},{110,20}})));
    RealOutput activas annotation(Placement(transformation(extent={{90,-30},{110,-10}})));
    RealOutput trabajoLimpieza annotation(Placement(transformation(extent={{90,-60},{110,-40}})));
    RealOutput recambios[2] annotation(Placement(transformation(extent={{90,-90},{110,-70}})));
    CicloMesa ciclo[2](N=mesas) annotation(Placement(transformation(extent={{-40,-40},{40,40}})));
    Real salen[2], empiezan[2], acaban[2], tiempos[2], totalSucias, personal, espacio, rateInicio, factorFin;
  equation
    tiempos={tLimpieza*multiplicadorLimpieza,tLimpieza*multiplicadorLimpieza*factorMesa4};
    activas=sum(max(0,ciclo[i].limpiando.x) for i in 1:2);
    totalSucias=sum(max(0,ciclo[i].sucia.x) for i in 1:2);
    personal=if compartida then min(max(0,baristas),activas+max(0,ocio)) else 1;
    espacio=max(0,personal-activas);
    rateInicio=min(totalSucias,espacio)/60;
    factorFin=min(1,personal/max(eps,activas));
    trabajoLimpieza=min(personal,activas);
    for i in 1:2 loop
      salen[i]=max(0,ciclo[i].ocupada.x)/max(60,estancia);
      empiezan[i]=rateInicio*max(0,ciclo[i].sucia.x)/max(eps,totalSucias);
      acaban[i]=max(0,ciclo[i].limpiando.x)/max(30,tiempos[i])*factorFin;
      ciclo[i].reserva=reservas[i];
      ciclo[i].cancela=cancelaciones[i];
      ciclo[i].entrega=entregas[i];
      ciclo[i].saleSalon=salen[i];
      ciclo[i].empiezaLimpieza=empiezan[i];
      ciclo[i].terminaLimpieza=acaban[i];
      libres[i]=ciclo[i].libre.x;
      ocupadas[i]=ciclo[i].reservada.x+ciclo[i].ocupada.x;
      sucias[i]=ciclo[i].sucia.x+ciclo[i].limpiando.x;
      recambios[i]=acaban[i];
      assert(noEvent(abs(ciclo[i].libre.x+ciclo[i].reservada.x+ciclo[i].ocupada.x+ciclo[i].sucia.x+ciclo[i].limpiando.x-mesas[i])<0.02),"Conservacion mesas");
    end for;
  annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},fillColor={238,227,244},fillPattern=FillPattern.Solid,lineColor={119,68,142}),Text(extent={{-90,25},{90,-25}},textString="Salon / recambio")}));
  end Salon;

  model Nucleo
    parameter Real N2=3 annotation(Evaluate=false);
    parameter Real N4=1 annotation(Evaluate=false);
    parameter Real k=0 annotation(Evaluate=false);
    parameter Integer esc=2 annotation(Evaluate=false);
    parameter Real tCaja=45 annotation(Evaluate=false);
    parameter Real beta=if esc==4 then 0.5 else 0 annotation(Evaluate=false);
    RealInput base[5];
    RealInput cajeros;
    RealInput baristas;
    RealInput estancia;
    RealInput limpiar;
    RealInput bebidas[4] "small, large, llevar, envio";
    RealInput precio[4];
    RealOutput ventasRate;
    RealOutput esperaProxy;
    RealOutput perdidaMesa;
    RealOutput gruposEntregados;
    Demanda demanda(beta=beta) annotation(Placement(transformation(extent={{-90,40},{-50,80}})));
    Asignacion asignacion annotation(Placement(transformation(extent={{-30,40},{10,80}})));
    Servicio servicio(tCaja=tCaja,tBarra=if esc==5 then 135 else 90) annotation(Placement(transformation(extent={{35,35},{75,75}})));
    Salon salon(mesas={N2+2*k,N4-k},compartida=esc<>1,multiplicadorLimpieza=if esc==3 then 2 else 1,factorMesa4=if esc==6 then 1.5 else 1) annotation(Placement(transformation(extent={{20,-55},{60,-15}})));
    Real precioCohortes[5];
    Real totalPendientes;
    Real totalLlegadas(start=0,fixed=true);
    Real totalEntregas(start=0,fixed=true);
    Real totalSinMesa(start=0,fixed=true);
    Real totalNoForma(start=0,fixed=true);
    Real totalAbandona(start=0,fixed=true);
    Real balanceGrupos;
  equation
    assert(N2>=0 and N4>=0 and k>=0 and k<=N4,"Layout invalido");
    connect(base,demanda.base);
    connect(demanda.oportunidades,asignacion.demanda) annotation(Line(points={{-48,60},{-32,60}},color={0,0,127}));
    connect(asignacion.admitidos,servicio.llegan) annotation(Line(points={{12,60},{33,60}},color={0,0,127}));
    connect(salon.libres,asignacion.libres) annotation(Line(points={{62,-21},{85,-21},{85,20},{-40,20},{-40,60},{-32,60}},color={0,0,127}));
    connect(cajeros,servicio.cajeros);
    connect(baristas,servicio.baristas);
    connect(baristas,salon.baristas);
    connect(estancia,salon.estancia);
    connect(limpiar,salon.tLimpieza);
    connect(servicio.ocioBarra,salon.ocio) annotation(Line(points={{77,39},{90,39},{90,-65},{40,-65},{40,-57}},color={0,0,127}));
    servicio.limpiezaActiva=if esc==1 then 0 else salon.activas;
    servicio.bebidas={bebidas[1],bebidas[1],bebidas[2],bebidas[3],bebidas[4]};
    salon.reservas={asignacion.admitidos[1],asignacion.admitidos[2]+asignacion.admitidos[3]};
    salon.cancelaciones={servicio.abandonan[1],servicio.abandonan[2]+servicio.abandonan[3]};
    salon.entregas={servicio.entregan[1],servicio.entregan[2]+servicio.entregan[3]};
    precioCohortes={precio[1],precio[1],precio[2],precio[3],precio[4]};
    esperaProxy=servicio.esperaCaja+servicio.esperaBarra+tCaja+servicio.tBarra;
    // Cola de caja y trabajo pendiente de barra son señales visibles, no el tiempo de permanencia total.
    asignacion.esperaVisible=servicio.esperaCaja+0.5*servicio.esperaBarra;
    demanda.espera=esperaProxy;
    demanda.rechazo=min(1,(perdidaMesa+asignacion.noForma+sum(servicio.abandonan))/max(eps,sum(demanda.oportunidades)));
    perdidaMesa=sum(asignacion.sinMesa);
    gruposEntregados=sum(servicio.entregan);
    ventasRate=sum(servicio.entregan[i]*precioCohortes[i] for i in 1:5);
    totalPendientes=sum(servicio.caja[i].x+servicio.barra[i].x for i in 1:5);
    der(totalLlegadas)=sum(demanda.oportunidades);
    der(totalEntregas)=gruposEntregados;
    der(totalSinMesa)=perdidaMesa;
    der(totalNoForma)=asignacion.noForma;
    der(totalAbandona)=sum(servicio.abandonan);
    balanceGrupos=totalLlegadas-totalEntregas-totalSinMesa-totalNoForma-totalAbandona-totalPendientes;
    assert(noEvent(abs(balanceGrupos)<0.05),"Balance grupos");
    assert(noEvent(abs(salon.ciclo[1].reservada.x-servicio.caja[1].x-servicio.barra[1].x)<0.02 and abs(salon.ciclo[2].reservada.x-sum(servicio.caja[i].x+servicio.barra[i].x for i in 2:3))<0.02),"Balance reservas");
  annotation(Diagram(coordinateSystem(extent={{-100,-100},{100,100}})));
  end Nucleo;

  model Experimento
    parameter Boolean ajuste=false annotation(Evaluate=false);
    parameter Real N2=3 annotation(Evaluate=false);
    parameter Real N4=1 annotation(Evaluate=false);
    parameter Real k=0 annotation(Evaluate=false);
    parameter Integer esc=2 annotation(Evaluate=false);
    Modelica.Blocks.Sources.CombiTimeTable datos(tableOnFile=true,tableName="entradas",fileName="demanda.txt",columns=2:18,smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint) annotation(Placement(transformation(extent={{-90,-20},{-50,20}})));
    Nucleo negocio(N2=N2,N4=N4,k=k,esc=esc) annotation(Placement(transformation(extent={{-20,-40},{60,40}})));
    Real ventas[2](each start=0,each fixed=true);
    Real entregas[2](each start=0,each fixed=true);
    Real oportunidades[2](each start=0,each fixed=true);
    Real sinMesa[2](each start=0,each fixed=true);
    Real sinMesaGrande[2](each start=0,each fixed=true);
    Real noForma[2](each start=0,each fixed=true);
    Real abandona[2](each start=0,each fixed=true);
    Real salonGrupos[2](each start=0,each fixed=true);
    Real recambios[2](each start=0,each fixed=true);
    Real limpiezaMin[2](each start=0,each fixed=true);
    Real ocupadasMin[2](each start=0,each fixed=true);
    Real suciasMin[2](each start=0,each fixed=true);
    Real colaCajaMin[2](each start=0,each fixed=true);
    Real colaBarraMin[2](each start=0,each fixed=true);
    Real demoraPonderada[2](each start=0,each fixed=true);
    Real espera[2];
    Boolean periodo[2];
    Boolean abierto;
  equation
    negocio.base=if (ajuste and time<inicioContraste) or (not ajuste and time>=inicioContraste) then datos.y[1:5] else fill(0.0,5);
    negocio.cajeros=datos.y[6];
    negocio.baristas=datos.y[7];
    negocio.estancia=datos.y[8];
    negocio.limpiar=datos.y[9];
    negocio.bebidas=datos.y[10:13];
    negocio.precio=datos.y[14:17];
    periodo={time<inicioContraste,time>=inicioContraste};
    abierto=mod(time,dia)>=25200 and mod(time,dia)<72000;
    for p in 1:2 loop
      der(ventas[p])=if periodo[p] then negocio.ventasRate else 0;
      der(entregas[p])=if periodo[p] then negocio.gruposEntregados else 0;
      der(oportunidades[p])=if periodo[p] then sum(negocio.demanda.oportunidades) else 0;
      der(sinMesa[p])=if periodo[p] then negocio.perdidaMesa else 0;
      der(sinMesaGrande[p])=if periodo[p] then negocio.asignacion.sinMesa[2] else 0;
      der(noForma[p])=if periodo[p] then negocio.asignacion.noForma else 0;
      der(abandona[p])=if periodo[p] then sum(negocio.servicio.abandonan) else 0;
      der(salonGrupos[p])=if periodo[p] then sum(negocio.servicio.entregan[1:3]) else 0;
      der(recambios[p])=if periodo[p] then sum(negocio.salon.recambios) else 0;
      der(limpiezaMin[p])=if periodo[p] then negocio.salon.trabajoLimpieza/60 else 0;
      der(ocupadasMin[p])=if periodo[p] and abierto then sum(negocio.salon.ocupadas)/60 else 0;
      der(suciasMin[p])=if periodo[p] and abierto then sum(negocio.salon.sucias)/60 else 0;
      der(colaCajaMin[p])=if periodo[p] then sum(negocio.servicio.caja[i].x for i in 1:5)/60 else 0;
      der(colaBarraMin[p])=if periodo[p] then sum(negocio.servicio.barra[i].x for i in 1:5)/60 else 0;
      der(demoraPonderada[p])=if periodo[p] then negocio.esperaProxy*negocio.gruposEntregados/60 else 0;
      espera[p]=demoraPonderada[p]/max(eps,entregas[p]);
    end for;
  algorithm
    when terminal() then
      Modelica.Utilities.Streams.print("SALON_DS_OK balance="+String(negocio.balanceGrupos));
      for p in 1:2 loop
        Modelica.Utilities.Streams.print(String(p)+","+String(esc)+","+String(k)+","+String(oportunidades[p])+","+String(entregas[p])+","+String(sinMesa[p])+","+String(sinMesaGrande[p])+","+String(noForma[p])+","+String(abandona[p])+","+String(salonGrupos[p])+","+String(recambios[p])+","+String(limpiezaMin[p])+","+String(ocupadasMin[p])+","+String(suciasMin[p])+","+String(colaCajaMin[p])+","+String(colaBarraMin[p])+","+String(espera[p])+","+String(ventas[p]),"resumen.csv");
      end for;
      Modelica.Utilities.Streams.close("resumen.csv");
    end when;
  annotation(experiment(StartTime=0,StopTime=7257600,Tolerance=1e-6,Interval=900),Diagram(coordinateSystem(extent={{-100,-100},{100,100}})));
  end Experimento;

  model Control
    Nucleo negocio(N2=2,N4=1,k=0,esc=2);
  equation
    negocio.base=if time<3600 then {0.04,0.01,0.002,0.015,0.003} else fill(0.0,5);
    negocio.cajeros=1;
    negocio.baristas=2;
    negocio.estancia=1200;
    negocio.limpiar=180;
    negocio.bebidas={1.5,3,1,1};
    negocio.precio={100,200,70,80};
  algorithm
    when terminal() then
      assert(negocio.totalLlegadas>100 and negocio.totalEntregas>0 and negocio.totalSinMesa>0,"Flujos deben activarse");
      assert(abs(negocio.balanceGrupos)<0.05,"Balance final");
      Modelica.Utilities.Streams.print("CONTROL_DS_OK");
    end when;
  annotation(experiment(StopTime=14400,Tolerance=1e-7,Interval=60));
  end Control;
end Salon63DS;
