within;
package ColasObservadas
  model Cola
    parameter Real qinit=0;
    parameter Real alpha=0.5 "Tasa de servicio proporcional por minuto";
    parameter Real cap=10 "Techo de salida por minuto, no número de agentes";
    parameter Real k=0.1 "Tasa de abandono por minuto";
    parameter Boolean saturado=false;
    parameter Real tabla[:,2]=[0,0;14400,0] "Tiempo en segundos; llamadas/min";
    Modelica.Blocks.Sources.CombiTimeTable llegada(table=tabla,columns={2},
       smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,
       extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint);
    SystemDynamics.Levels.Level cola(x0=qinit);
    SystemDynamics.Rates.Rate_1 entra;
    SystemDynamics.Rates.Rate_1 sale;
    Modelica.Blocks.Continuous.Integrator entraron(y_start=0,initType=Modelica.Blocks.Types.Init.InitialState);
    Modelica.Blocks.Continuous.Integrator atendieron(y_start=0,initType=Modelica.Blocks.Types.Init.InitialState);
    Modelica.Blocks.Continuous.Integrator abandonaron(y_start=0,initType=Modelica.Blocks.Types.Init.InitialState);
    Real pendientes,servicio,abandono,totalEntrada,totalServicio,totalAbandono;
  equation
    pendientes=cola.level;
    servicio=if saturado then min(cap,alpha*max(0,pendientes)) else alpha*max(0,pendientes);
    abandono=k*max(0,pendientes);
    entra.u=llegada.y[1]/60;
    sale.u=(servicio+abandono)/60;
    connect(entra.y,cola.u1);
    connect(sale.y1,cola.u2);
    entraron.u=entra.rate;
    atendieron.u=servicio/60;
    abandonaron.u=abandono/60;
    totalEntrada=entraron.y;
    totalServicio=atendieron.y;
    totalAbandono=abandonaron.y;
  end Cola;
  annotation(uses(Modelica(version="4.0.0"),SystemDynamics(version="2.1.2")));
end ColasObservadas;
