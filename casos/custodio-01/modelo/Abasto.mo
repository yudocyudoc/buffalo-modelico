within;
package Abasto "Existencias por edad, pedidos en camino y venta que no se atiende"
  constant Real nada=1e-6 "por debajo de esto, no hay";
  model Insumo "Una línea de abasto. Cantidades en la unidad del insumo (L, kg o pieza); tiempo en días"
    parameter Real tope=-1 "nivel hasta el que se repone" annotation(Evaluate=false);
    parameter Real punto=-1 "nivel de cierre que dispara el pedido" annotation(Evaluate=false);
    parameter Integer demora=1 "días entre el cierre en que se pide y la apertura en que llega: 1 o 2" annotation(Evaluate=false);
    parameter Integer perdida=0 "0 no se pierde, 1 caduca por edad, 2 merma proporcional" annotation(Evaluate=false);
    parameter Real merma=0 "1/día, solo si la pérdida es proporcional" annotation(Evaluate=false);
    parameter Integer regla=1 "1 nivel al cerrar, 2 nivel al abrir, 3 calendario" annotation(Evaluate=false);
    parameter Integer cada=3 "días, solo si el pedido es por calendario" annotation(Evaluate=false);
    parameter Integer desfase=0 "días, solo si el pedido es por calendario" annotation(Evaluate=false);
    parameter Integer util=0 "1: al decidir cuenta solo lo que todavía servirá cuando llegue el pedido" annotation(Evaluate=false);
    parameter Real hoy0=0 annotation(Evaluate=false);
    parameter Real ayer0=0 annotation(Evaluate=false);
    parameter Real manana0=0 "llega en la próxima apertura" annotation(Evaluate=false);
    parameter Real pasado0=0 "llega en la siguiente" annotation(Evaluate=false);
    input Real uso "unidad/día que pide la venta";
    input Real factorTope "1";
    input Real factorPunto "1";
    input Boolean abre;
    input Boolean cierra;
    output Boolean hay;
    // NIVELES
    Real hoy(start=hoy0,fixed=true) "llegó esta mañana, o no caduca";
    Real ayer(start=ayer0,fixed=true) "llegó ayer: último día útil";
    Real usado(start=0,fixed=true) "acumulado";
    Real mermado(start=0,fixed=true) "acumulado";
    discrete Real manana(start=manana0,fixed=true) "en camino, llega en la próxima apertura";
    discrete Real pasado(start=pasado0,fixed=true) "en camino, llega en la siguiente";
    discrete Real comprado(start=0,fixed=true) "acumulado";
    discrete Real caducado(start=0,fixed=true) "acumulado";
    discrete Real pedidoTotal(start=0,fixed=true) "acumulado";
    discrete Real pedidos(start=0,fixed=true) "cuántos";
    discrete Real pedido(start=0,fixed=true);
    discrete Real alCierre(start=0,fixed=true);
    discrete Integer dia(start=0,fixed=true);
    // FLUJOS
    Real usoDeAyer "unidad/día";
    Real usoDeHoy "unidad/día";
    Real cuenta "lo que la regla cree tener: existencias más lo que está en camino";
    Real cuadre "lo que entró menos lo que salió menos lo que hay: siempre cero";
  equation
    hay=hoy+ayer>nada;
    usoDeAyer=if ayer>nada then uso else 0;
    usoDeHoy=if ayer>nada then 0 elseif hoy>nada then uso else 0;
    der(ayer)=-usoDeAyer-(if perdida==2 then merma*ayer else 0);
    der(hoy)=-usoDeHoy-(if perdida==2 then merma*hoy else 0);
    der(usado)=usoDeAyer+usoDeHoy;
    der(mermado)=if perdida==2 then merma*(hoy+ayer) else 0;
    cuenta=(if util==1 and perdida==1 then (if demora==1 then hoy else 0) else hoy+ayer)+pre(manana)+pre(pasado);
    cuadre=hoy0+ayer0+comprado-usado-mermado-caducado-hoy-ayer;
    when abre then
      reinit(ayer,if perdida==1 then pre(hoy) else 0);
      reinit(hoy,pre(manana)+(if perdida==1 then 0 else pre(hoy)+pre(ayer)));
    end when;
    when {abre,cierra} then
      dia=pre(dia)+(if abre then 1 else 0);
      comprado=pre(comprado)+(if abre then pre(manana) else 0);
      caducado=pre(caducado)+(if abre and perdida==1 then pre(ayer) else 0);
      pedido=if regla==1 then (if cierra and cuenta<=punto*factorPunto+10*nada then max(0.0,tope*factorTope-cuenta) else 0)
        elseif regla==2 then (if abre and pre(hoy)+(if perdida==1 then 0 else pre(ayer))+pre(manana)+pre(pasado)<=punto*factorPunto+10*nada then max(0.0,tope*factorTope-pre(hoy)-(if perdida==1 then 0 else pre(ayer))-pre(manana)-pre(pasado)) else 0)
        else (if cierra and mod(pre(dia)+cada-desfase,cada)==0 then tope*factorTope else 0);
      pedidoTotal=pre(pedidoTotal)+pedido;
      pedidos=pre(pedidos)+(if pedido>0 then 1 else 0);
      manana=(if abre then pre(pasado) else pre(manana))+(if demora==1 then pedido else 0);
      pasado=(if abre then 0 else pre(pasado))+(if demora==2 then pedido else 0);
      alCierre=if cierra then hoy+ayer else pre(alCierre);
    end when;
  end Insumo;

  model Cafeteria "Cuatro insumos con la misma política, y la venta que depende de ellos"
    parameter Real horario=13/24 "día: de la apertura al cierre";
    parameter Real quiereLeche=-1 "bebidas con leche por persona que entra" annotation(Evaluate=false);
    parameter Real quiereAvena=-1 annotation(Evaluate=false);
    parameter Real quiereSolas=-1 annotation(Evaluate=false);
    parameter Real quiereComida=-1 annotation(Evaluate=false);
    parameter Real lechePorBebida=-1 "L" annotation(Evaluate=false);
    parameter Real avenaPorBebida=-1 "L" annotation(Evaluate=false);
    parameter Real cafePorBebida=-1 "kg" annotation(Evaluate=false);
    parameter Real vasosPorBebida=-1 "piezas" annotation(Evaluate=false);
    parameter Real precioLeche=-1 "MXN por bebida" annotation(Evaluate=false);
    parameter Real precioAvena=-1 annotation(Evaluate=false);
    parameter Real precioSolas=-1 annotation(Evaluate=false);
    parameter Real precioComida=-1 annotation(Evaluate=false);
    parameter Integer aparte=0 "1: el café y los vasos conservan su política original" annotation(Evaluate=false);
    Modelica.Blocks.Sources.CombiTimeTable entorno(tableOnFile=true,tableName="entorno",fileName="entorno.txt",columns={2,3,4},
      smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint) "personas que entran por día, factor del tope y factor del punto";
    Boolean abre=sample(1,1);
    Boolean cierra=sample(horario,1);
    discrete Boolean abierto(start=true,fixed=true);
    Real llegan "personas/día, mientras está abierto";
    Insumo leche(abre=abre,cierra=cierra,factorTope=entorno.y[2],factorPunto=entorno.y[3],uso=lechePorBebida*vendeLeche);
    Insumo avena(abre=abre,cierra=cierra,factorTope=entorno.y[2],factorPunto=entorno.y[3],uso=avenaPorBebida*vendeAvena);
    Insumo cafe(abre=abre,cierra=cierra,factorTope=if aparte==1 then 1 else entorno.y[2],factorPunto=if aparte==1 then 1 else entorno.y[3],uso=cafePorBebida*(vendeLeche+vendeAvena+vendeSolas));
    Insumo vasos(abre=abre,cierra=cierra,factorTope=if aparte==1 then 1 else entorno.y[2],factorPunto=if aparte==1 then 1 else entorno.y[3],uso=vasosPorBebida*(vendeLeche+vendeAvena+vendeSolas));
    Real vendeLeche "bebidas/día";
    Real vendeAvena "bebidas/día";
    Real vendeSolas "bebidas/día";
    Real bebLeche(start=0,fixed=true) "acumulado";
    Real bebAvena(start=0,fixed=true) "acumulado";
    Real bebSolas(start=0,fixed=true) "acumulado";
    Real venta(start=0,fixed=true) "MXN, acumulado";
    Real noAtendida(start=0,fixed=true) "MXN, acumulado";
    Real sinLeche(start=0,fixed=true) "días abiertos sin leche, acumulado";
    Real sinAvena(start=0,fixed=true) "días abiertos sin avena, acumulado";
    Real sinCafe(start=0,fixed=true) "días abiertos sin café, acumulado";
  equation
    when {abre,cierra} then
      abierto=not cierra;
    end when;
    llegan=if abierto then entorno.y[1]/horario else 0;
    vendeLeche=if leche.hay and cafe.hay then quiereLeche*llegan else 0;
    vendeAvena=if avena.hay and cafe.hay then quiereAvena*llegan else 0;
    vendeSolas=if cafe.hay then quiereSolas*llegan else 0;
    der(bebLeche)=vendeLeche;
    der(bebAvena)=vendeAvena;
    der(bebSolas)=vendeSolas;
    der(venta)=precioLeche*vendeLeche+precioAvena*vendeAvena+precioSolas*vendeSolas+precioComida*quiereComida*llegan;
    der(noAtendida)=precioLeche*(quiereLeche*llegan-vendeLeche)+precioAvena*(quiereAvena*llegan-vendeAvena)+precioSolas*(quiereSolas*llegan-vendeSolas);
    der(sinLeche)=if abierto and not leche.hay then 1/horario else 0;
    der(sinAvena)=if abierto and not avena.hay then 1/horario else 0;
    der(sinCafe)=if abierto and not cafe.hay then 1/horario else 0;
  end Cafeteria;
  annotation(uses(Modelica(version="4.0.0")));
end Abasto;
