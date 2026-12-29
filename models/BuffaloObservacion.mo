within;
package BuffaloObservacion
  import Modelica.Blocks;
  import Modelica.Blocks.Types.Smoothness;
  import Modelica.Blocks.Types.Extrapolation;

  block BalanceAcumulados "Diferencia entre dos contadores acumulados"
    Blocks.Interfaces.RealInput entradas annotation(Placement(transformation(extent={{-140,40},{-100,80}})));
    Blocks.Interfaces.RealInput salidas annotation(Placement(transformation(extent={{-140,-80},{-100,-40}})));
    Blocks.Interfaces.RealOutput pendientes annotation(Placement(transformation(extent={{100,-10},{120,10}})));
    Blocks.Math.Add diferencia(k1=1,k2=-1) annotation(Placement(transformation(extent={{-20,-20},{20,20}})));
  equation
    connect(entradas,diferencia.u1) annotation(Line(points={{-120,60},{-60,60},{-60,12},{-24,12}},color={0,0,127}));
    connect(salidas,diferencia.u2) annotation(Line(points={{-120,-60},{-60,-60},{-60,-12},{-24,-12}},color={0,0,127}));
    connect(diferencia.y,pendientes) annotation(Line(points={{22,0},{110,0}},color={0,0,127}));
    annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127}),Text(extent={{-88,40},{88,-40}},textString="E - S")}));
  end BalanceAcumulados;

  block RegistroPorEvento "Contador acumulado observado solo con disparo y canal habilitado"
    Blocks.Interfaces.RealInput realidad annotation(Placement(transformation(extent={{-140,40},{-100,80}})));
    Blocks.Interfaces.BooleanInput disparo annotation(Placement(transformation(extent={{-140,-20},{-100,20}})));
    Blocks.Interfaces.BooleanInput habilitado annotation(Placement(transformation(extent={{-140,-80},{-100,-40}})));
    Blocks.Interfaces.RealOutput registro annotation(Placement(transformation(extent={{100,-10},{120,10}})));
    Blocks.Logical.And permiso annotation(Placement(transformation(extent={{-62,-54},{-42,-34}})));
    Blocks.Discrete.TriggeredSampler muestreo annotation(Placement(transformation(extent={{14,-10},{34,10}})));
  equation
    connect(disparo,permiso.u1) annotation(Line(points={{-120,0},{-76,0},{-76,-44},{-64,-44}},color={255,0,255}));
    connect(habilitado,permiso.u2) annotation(Line(points={{-120,-60},{-76,-60},{-76,-52},{-64,-52}},color={255,0,255}));
    connect(permiso.y,muestreo.trigger) annotation(Line(points={{-41,-44},{24,-44},{24,-12}},color={255,0,255}));
    connect(realidad,muestreo.u) annotation(Line(points={{-120,60},{-4,60},{-4,0},{12,0}},color={0,0,127}));
    connect(muestreo.y,registro) annotation(Line(points={{35,0},{110,0}},color={0,0,127}));
    annotation(Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},lineColor={0,0,127}),Text(extent={{-90,60},{90,0}},textString="Registro"),Text(extent={{-90,-5},{90,-60}},textString="por evento")}));
  end RegistroPorEvento;

  model Laboratorio "Mismos registros, distintos estados operativos"
    // Estas tablas son fixtures de laboratorio, no observaciones de SDSC.
    // Tiempo en segundos. Comandas (contadores acumulados).
    Blocks.Sources.CombiTimeTable emisiones(table=[0,0;60,1;120,2;180,3;240,4;720,4],
      columns={2},smoothness=Smoothness.ConstantSegments,extrapolation=Extrapolation.HoldLastPoint);
    Blocks.Sources.CombiTimeTable terminacionesRapidas(table=[0,0;120,1;180,2;240,3;300,4;720,4],
      columns={2},smoothness=Smoothness.ConstantSegments,extrapolation=Extrapolation.HoldLastPoint);
    Blocks.Sources.CombiTimeTable terminacionesLentas(table=[0,0;600,4;720,4],
      columns={2},smoothness=Smoothness.ConstantSegments,extrapolation=Extrapolation.HoldLastPoint);

    Blocks.Sources.BooleanConstant siempre(k=true);
    Blocks.Sources.BooleanTable cierreBloque(table={600,601},startValue=false);
    Blocks.Sources.BooleanTable canal(table={150,450},startValue=true);
    // Pulso de sincronizacion sin conflicto con las terminaciones.
    // El pulso de 451 sucede un segundo despues del restablecimiento.
    Blocks.Sources.BooleanTable cierreIntento(table={125,126,185,186,245,246,305,306,451,452},startValue=false);
    RegistroPorEvento registroBloque;
    RegistroPorEvento registroRecuperable;
    BalanceAcumulados fisicoRapido, fisicoLento, administrativoBloque, administrativoRecuperable, administrativoSinRecuperar;
    Blocks.Discrete.ZeroOrderHold fotoPendientes(samplePeriod=180,startTime=30);

    // Pagos verdaderos de otra fuente: no se deducen de las comandas cerradas.
    Blocks.Sources.CombiTimeTable pagos(table=[0,0;65,50;140,130;205,170;260,240;720,240],
      columns={2},smoothness=Smoothness.ConstantSegments,extrapolation=Extrapolation.HoldLastPoint);
    Integer finRapido;
    Integer cobradoReal;
    discrete Integer cierresSinRecuperar(start=0,fixed=true);
    discrete Integer cobradoPOS(start=0,fixed=true);
    discrete Integer cobradoManual(start=0,fixed=true);
    Real porRegistrarBloque;
    Real porRegistrarRecuperable;
    Real sinRegistro;
    Real pendienteFisicoRapido;
    Real pendienteFisicoLento;
    Real pendienteAdminBloque;
    Real pendienteAdminRecuperable;
    Real pendienteAdminSinRecuperar;
    Real cierreLentoInmediato;
    Real cierreRapidoBloque;
    Real cierreRapidoRecuperable;
    Real fotoOperativa;
    Real areaRapida(start=0,fixed=true) "Comanda-segundos";
    Real areaLenta(start=0,fixed=true);
    Real areaAdministrativa(start=0,fixed=true);
    Real areaRecuperable(start=0,fixed=true);

  equation
    connect(terminacionesRapidas.y[1],registroBloque.realidad);
    connect(cierreBloque.y,registroBloque.disparo);
    connect(siempre.y,registroBloque.habilitado);
    connect(terminacionesRapidas.y[1],registroRecuperable.realidad);
    connect(cierreIntento.y,registroRecuperable.disparo);
    connect(canal.y,registroRecuperable.habilitado);
    connect(emisiones.y[1],fisicoRapido.entradas);
    connect(terminacionesRapidas.y[1],fisicoRapido.salidas);
    connect(emisiones.y[1],fisicoLento.entradas);
    connect(terminacionesLentas.y[1],fisicoLento.salidas);
    connect(emisiones.y[1],administrativoBloque.entradas);
    connect(registroBloque.registro,administrativoBloque.salidas);
    connect(emisiones.y[1],administrativoRecuperable.entradas);
    connect(registroRecuperable.registro,administrativoRecuperable.salidas);
    connect(emisiones.y[1],administrativoSinRecuperar.entradas);
    administrativoSinRecuperar.salidas=cierresSinRecuperar;
    connect(fisicoRapido.pendientes,fotoPendientes.u);

    pendienteFisicoRapido=fisicoRapido.pendientes;
    pendienteFisicoLento=fisicoLento.pendientes;
    pendienteAdminBloque=administrativoBloque.pendientes;
    pendienteAdminRecuperable=administrativoRecuperable.pendientes;
    pendienteAdminSinRecuperar=administrativoSinRecuperar.pendientes;
    cierreLentoInmediato=terminacionesLentas.y[1];
    cierreRapidoBloque=registroBloque.registro;
    cierreRapidoRecuperable=registroRecuperable.registro;
    fotoOperativa=fotoPendientes.y;
    finRapido=integer(terminacionesRapidas.y[1]+0.5);
    cobradoReal=integer(pagos.y[1]+0.5);
    porRegistrarBloque=finRapido-cierreRapidoBloque;
    porRegistrarRecuperable=finRapido-cierreRapidoRecuperable;
    sinRegistro=finRapido-cierresSinRecuperar;
    der(areaRapida)=pendienteFisicoRapido;
    der(areaLenta)=pendienteFisicoLento;
    der(areaAdministrativa)=pendienteAdminBloque;
    der(areaRecuperable)=pendienteAdminRecuperable;

    when change(finRapido) then
      cierresSinRecuperar=pre(cierresSinRecuperar)+(if canal.y then finRapido-pre(finRapido) else 0);
    end when;
    when change(cobradoReal) then
      cobradoPOS=pre(cobradoPOS)+(if canal.y then cobradoReal-pre(cobradoReal) else 0);
      cobradoManual=pre(cobradoManual)+(if not canal.y then cobradoReal-pre(cobradoReal) else 0);
    end when;

  algorithm
    // Son pruebas de identidades y observabilidad, no un ajuste a datos.
    // La igualdad de las dos trazas se comprueba fuera de los instantes de conmutacion,
    // para no confundir iteraciones intermedias de evento con estados observables.
    when sample(0.5,5) then
      assert(pendienteFisicoRapido>=0 and pendienteFisicoLento>=0,"Balance fisico negativo");
      assert(porRegistrarBloque>=0 and porRegistrarRecuperable>=0 and sinRegistro>=0,"Registro anticipado");
      assert(abs(pendienteAdminBloque-pendienteFisicoRapido-porRegistrarBloque)<1e-8,"Balance bloque");
      assert(abs(pendienteAdminRecuperable-pendienteFisicoRapido-porRegistrarRecuperable)<1e-8,"Balance recuperable");
      assert(abs(pendienteAdminSinRecuperar-pendienteFisicoRapido-sinRegistro)<1e-8,"Balance ausencias");
      assert(abs(cierreLentoInmediato-cierreRapidoBloque)<1e-8,"Trazas ya no son gemelas");
      assert(cobradoReal==cobradoPOS+cobradoManual,"Balance de cobros");
      Modelica.Utilities.Streams.print(
        String(time)+","+String(emisiones.y[1])+","+String(pendienteFisicoRapido)+","+String(pendienteFisicoLento)+","+String(pendienteAdminBloque)+","+String(pendienteAdminRecuperable)+","+String(pendienteAdminSinRecuperar)+","+String(cierreLentoInmediato)+","+String(cierreRapidoBloque)+","+String(cierreRapidoRecuperable)+","+String(cierresSinRecuperar)+","+String(fotoOperativa)+","+String(if canal.y then 1 else 0)+","+String(cobradoReal)+","+String(cobradoPOS)+","+String(cobradoManual),
        "observacion.csv");
    end when;
    when initial() then
      Modelica.Utilities.Streams.print("segundos,emitidas,pendienteFisicoRapido,pendienteFisicoLento,pendienteAdminBloque,pendienteAdminRecuperable,pendienteAdminSinRecuperar,cierreLentoInmediato,cierreRapidoBloque,cierreRapidoRecuperable,cierresSinRecuperar,fotoOperativa,enLinea,cobradoReal,cobradoPOS,cobradoManual","observacion.csv");
    end when;
    when terminal() then
      assert(abs(areaRapida-240)<1 and abs(areaLenta-1800)<1,"Areas fisicas incorrectas");
      assert(abs(areaAdministrativa-areaLenta)<1,"Areas observadas gemelas");
      assert(abs(areaRecuperable-878)<1,"Area de registro recuperable incorrecta");
      assert(abs(cierreRapidoRecuperable-4.0)<1e-8 and cierresSinRecuperar==1,"Recuperacion y perdida incorrectas");
      assert(cobradoReal==240 and cobradoPOS==130 and cobradoManual==110,"Contabilidad de cobros incorrecta");
      Modelica.Utilities.Streams.print("area_fisica_rapida_comanda_min="+String(areaRapida/60));
      Modelica.Utilities.Streams.print("area_fisica_lenta_comanda_min="+String(areaLenta/60));
      Modelica.Utilities.Streams.print("area_administrativa_bloque_comanda_min="+String(areaAdministrativa/60));
      Modelica.Utilities.Streams.print("area_administrativa_recuperable_comanda_min="+String(areaRecuperable/60));
      Modelica.Utilities.Streams.print("cierres_recuperados="+String(cierreRapidoRecuperable)+"; sin_recuperacion="+String(cierresSinRecuperar)+"; faltantes="+String(sinRegistro));
      Modelica.Utilities.Streams.print("cobrado_real="+String(cobradoReal)+"; POS="+String(cobradoPOS)+"; manual="+String(cobradoManual));
      Modelica.Utilities.Streams.close("observacion.csv");
      Modelica.Utilities.Streams.print("BUFFALO_OBSERVACION_OK");
    end when;
    annotation(experiment(StartTime=0,StopTime=720,Interval=5,Tolerance=1e-8));
  end Laboratorio;
  annotation(uses(Modelica(version="4.0.0")));
end BuffaloObservacion;
