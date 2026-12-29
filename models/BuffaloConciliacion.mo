within;
package BuffaloConciliacion
  model Caja "Balance estatico de un unico corte en pesos"
    Real total(uncertain=Uncertainty.refine,start=240) "Medicion independiente de cobros";
    Real pos(uncertain=Uncertainty.refine,start=130) "Cobros POS";
    Real manual(uncertain=Uncertainty.refine,start=110) "Cobros fuera de POS";
    // Valores nominales para la estructura de simulacion, no mediciones
    // fiables ni restricciones del problema de reconciliacion.
    parameter Real referenciaTotal=240 annotation(__OpenModelica_BoundaryCondition=true);
    parameter Real referenciaPOS=130 annotation(__OpenModelica_BoundaryCondition=true);
  equation
    total=referenciaTotal;
    pos=referenciaPOS;
    total=pos+manual;
    annotation(experiment(StartTime=0,StopTime=1));
  end Caja;
end BuffaloConciliacion;
