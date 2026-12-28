within;
package CohortesEspera
  model Cohorte
    parameter Real tabla[:,3]=[0,0.01,0.005;300,0.01,0.005]
      "Edad en segundos; tasas de servicio y abandono por segundo";
    Modelica.Blocks.Sources.CombiTimeTable tasas(table=tabla,columns={2,3},
      smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,
      extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint);
    SystemDynamics.Levels.Level espera(x0=1);
    SystemDynamics.Rates.Rate_1 salen;
    SystemDynamics.Rates.Rate_1 entran;
    Modelica.Blocks.Continuous.Integrator porServicio(y_start=0,initType=Modelica.Blocks.Types.Init.InitialState);
    Modelica.Blocks.Continuous.Integrator porAbandono(y_start=0,initType=Modelica.Blocks.Types.Init.InitialState);
    Real pendientes,servicio,abandono,fServicio,fAbandono;
  equation
    pendientes=espera.level;
    servicio=tasas.y[1]*pendientes;
    abandono=tasas.y[2]*pendientes;
    salen.u=servicio+abandono;
    connect(salen.y1,espera.u2);
    entran.u=0;
    connect(entran.y,espera.u1);
    porServicio.u=servicio;
    porAbandono.u=abandono;
    fServicio=porServicio.y;
    fAbandono=porAbandono.y;
  end Cohorte;
  annotation(uses(Modelica(version="4.0.0"),SystemDynamics(version="2.1.2")));
end CohortesEspera;
