within;
package Buffalo
  // Extraídos de 15 y 14; sin cambios en ecuaciones.
  model ColaPolitica
    parameter Integer politica=2 annotation(Evaluate=false);
    parameter Real umbralBajo=1 annotation(Evaluate=false);
    parameter Real umbralAlto=3 annotation(Evaluate=false);
    parameter Real tabla[:,2]=[0,0.4;2,3.8;6,0.4;10,3.8;14,0.4;18,3.8;22,0.4;30,0.4];
    Modelica.Blocks.Sources.CombiTimeTable entrada(table=tabla,columns={2},
      smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,
      extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint);
    Modelica.Blocks.Sources.BooleanTable agenda(table={2,6,10,14,18,22},startValue=false);
    Modelica.Blocks.Logical.Hysteresis control(uLow=umbralBajo,uHigh=umbralAlto,pre_y_start=false);
    SystemDynamics.Levels.Level stock(x0=0);
    SystemDynamics.Rates.Rate_1 altas;
    SystemDynamics.Rates.Rate_1 bajas;
    Modelica.Blocks.Math.Gain deseado(k=2);
    Modelica.Blocks.Math.Min limitar;
    Modelica.Blocks.Continuous.Integrator totalEntrada(y_start=0,initType=Modelica.Blocks.Types.Init.InitialState);
    Modelica.Blocks.Continuous.Integrator totalSalida(y_start=0,initType=Modelica.Blocks.Types.Init.InitialState);
    Modelica.Blocks.Continuous.Integrator areaQ(y_start=0,initType=Modelica.Blocks.Types.Init.InitialState);
    Modelica.Blocks.Continuous.Integrator tiempoOn(y_start=0,initType=Modelica.Blocks.Types.Init.InitialState);
    Boolean activo; Real refuerzo; Real capacidad;
    Real pendientes; Real aceptados; Real completados; Real area; Real tiempoExtra;
  equation
    control.u=stock.level;
    activo=if politica==0 then false else if politica==1 then agenda.y else control.y;
    refuerzo=if activo then 1 else 0;
    capacidad=2+2*refuerzo;
    connect(entrada.y[1],altas.u);
    connect(altas.y,stock.u1);
    deseado.u=stock.level;
    connect(deseado.y,limitar.u1);
    limitar.u2=capacidad;
    connect(limitar.y,bajas.u);
    connect(bajas.y1,stock.u2);
    totalEntrada.u=altas.rate;
    totalSalida.u=bajas.rate;
    areaQ.u=stock.level;
    tiempoOn.u=refuerzo;
    pendientes=stock.level;
    aceptados=totalEntrada.y;
    completados=totalSalida.y;
    area=areaQ.y;
    tiempoExtra=tiempoOn.y;
  end ColaPolitica;
  model RespuestaClientes
    parameter Real dia=86400;
    parameter Real beta=0.28;
    parameter Real tm=7;
    parameter Real tc=35;
    parameter Real shock=0;
    parameter Real fin=21;
    parameter Real espera0=1+6*(100.0/120.0)^2;
    SystemDynamics.Levels.Level poblacion(x0=100);
    SystemDynamics.Rates.Rate_1 altas;
    SystemDynamics.Rates.Rate_1 bajas;
    Modelica.Blocks.Continuous.FirstOrder recuerdo(T=tm*dia,
      initType=Modelica.Blocks.Types.Init.InitialOutput,y_start=espera0);
    Modelica.Blocks.Continuous.Integrator caja(y_start=0,
      initType=Modelica.Blocks.Types.Init.InitialState);
    Boolean activo;
    Real activos; Real memoria; Real espera; Real objetivo; Real capacidad; Real demanda; Real ventas; Real neto;
  equation
    activo=time>=7*dia and time<fin*dia;
    capacidad=120+(if activo then 40 else 0);
    activos=poblacion.level;
    demanda=40+0.6*activos+(if time>=12*dia then shock else 0);
    espera=1+6*(demanda/capacidad)^2;
    recuerdo.u=espera;
    memoria=recuerdo.y;
    objetivo=100*exp(-beta*(memoria-espera0));
    altas.u=objetivo/(tc*dia);
    bajas.u=activos/(tc*dia);
    connect(altas.y,poblacion.u1);
    connect(bajas.y1,poblacion.u2);
    ventas=min(demanda,capacidad);
    caja.u=(25*(ventas-100)-(if activo then 160 else 0))/dia;
    neto=caja.y;
  end RespuestaClientes;
  annotation(uses(Modelica(version="4.0.0"),SystemDynamics(version="2.1.2")));
end Buffalo;
