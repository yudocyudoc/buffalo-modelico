within ;
model BalancePan "Reconstruccion de balance registrado; NO estima inventario fisico"
  parameter String archivo="salida/pan_modelica.txt";
  Modelica.Blocks.Sources.CombiTimeTable datos(
    tableOnFile=true, tableName="pan", fileName=archivo,
    columns=2:4,
    smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,
    extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint);
  Real recepcion  "Piezas recibidas registradas por dia";
  Real venta  "Piezas vendidas registradas por dia";
  Real merma  "Piezas de merma registrada por dia";
  Real recibido(start=0, fixed=true);
  Real vendido(start=0, fixed=true);
  Real perdidoRegistrado(start=0, fixed=true);
  Real saldoNoExplicado(start=0, fixed=true)
    "Acumulacion contable firmada: no es stock util, faltan conteos/canales";
  Real errorBalance;
equation
  recepcion=datos.y[1];
  venta=datos.y[2];
  merma=datos.y[3];
  der(recibido)=recepcion;
  der(vendido)=venta;
  der(perdidoRegistrado)=merma;
  der(saldoNoExplicado)=recepcion-venta-merma;
  errorBalance=recibido-vendido-perdidoRegistrado-saldoNoExplicado;
  assert(min({recepcion,venta,merma}) >= 0, "Flujo observado negativo");
  annotation(experiment(StartTime=0,StopTime=396,Interval=1,Tolerance=1e-9));
end BalancePan;
