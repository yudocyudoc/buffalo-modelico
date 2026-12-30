within ;
package Transferencia64
  import S=Modelica.Utilities.Streams;
  model Mes
    parameter Real N2=3;
    parameter Real N4=1;
    parameter String fuente="ajuste.txt";
    parameter String salida="ajuste.dat";
    Modelica.Blocks.Sources.CombiTimeTable datos(tableOnFile=true,tableName="entradas",fileName=fuente,columns=2:18,smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint);
    Salon63DS.Nucleo negocio(N2=N2,N4=N4,k=0,esc=2);
    Real z[11](each start=0,each fixed=true);
    discrete Real anterior[11](each start=0,each fixed=true);
    discrete Real delta[11](each start=0,each fixed=true);
    discrete Integer d(start=0,fixed=true);
    discrete String linea(start="",fixed=true);
    Boolean abierto;
  equation
    negocio.base=datos.y[1:5];
    negocio.cajeros=datos.y[6];
    negocio.baristas=datos.y[7];
    negocio.estancia=datos.y[8];
    negocio.limpiar=datos.y[9];
    negocio.bebidas=datos.y[10:13];
    negocio.precio=datos.y[14:17];
    abierto=mod(time,86400)>=25200 and mod(time,86400)<72000;
    der(z[1])=negocio.gruposEntregados;
    der(z[2])=sum(negocio.servicio.entregan[1:3]);
    der(z[3])=negocio.perdidaMesa;
    der(z[4])=negocio.asignacion.noForma;
    der(z[5])=sum(negocio.servicio.abandonan);
    der(z[6])=if abierto then sum(negocio.salon.ocupadas)/60 else 0;
    der(z[7])=negocio.salon.trabajoLimpieza/60;
    der(z[8])=negocio.ventasRate;
    der(z[9])=negocio.esperaProxy*negocio.gruposEntregados/60;
    der(z[10])=sum(negocio.servicio.caja[i].x for i in 1:5)/60;
    der(z[11])=sum(negocio.servicio.barra[i].x for i in 1:5)/60;
  algorithm
    when sample(86400,86400) then
      d:=pre(d)+1;
      delta:=z-pre(anterior);
      anterior:=z;
      linea:=String(d);
      for i in 1:8 loop
        linea:=linea+" "+String(delta[i],significantDigits=12);
      end for;
      linea:=linea+" "+String(delta[9]/max(1e-8,delta[1]),significantDigits=12)+" "+String(delta[10],significantDigits=12)+" "+String(delta[11],significantDigits=12);
      S.print(linea,salida);
    end when;
    when terminal() then
      assert(abs(negocio.balanceGrupos)<0.05,"Balance final");
      S.close(salida);
      S.print("MES64_OK balance="+String(negocio.balanceGrupos));
    end when;
  end Mes;
  impure function tabla
    input String archivo;
    input Integer D;
    output Real x[D,9] "dia y ocho indicadores comparables";
  protected
    String l[D];
    Integer pos;
  algorithm
    assert(S.countLines(archivo)==D,"Filas diarias incorrectas: "+archivo);
    l:=S.readFile(archivo);
    for i in 1:D loop
      pos:=1;
      for j in 1:9 loop
        (x[i,j],pos):=Modelica.Utilities.Strings.scanReal(l[i],pos);
      end for;
      assert(x[i,1]==i,"Dia incorrecto");
    end for;
  end tabla;
  impure function comparar
    input Integer D;
    output Boolean ok;
  protected
    Real real24[D,9],real25[D,9],pred[D,9];
    String nombres[4]={"ajuste","A","B","regla"};
    String indicadores[8]={"compras","salon","sin_mesa","no_forma","abandona","ocupacion_mesa_min","limpieza_mesa_min","ventas"};
    Real obs[D,9];
    Real totalO,totalP,mae,err;
  algorithm
    real24:=tabla("observado24.dat",D);
    real25:=tabla("observado25.dat",D);
    S.print("modo,indicador,observado,simulado,mae_dia,sesgo_total","evaluacion.csv");
    for i in 1:4 loop
      obs:=if i==1 then real24 else real25;
      pred:=tabla(if i==4 then "regla25.dat" else nombres[i]+".dat",D);
      for j in 1:8 loop
        totalO:=sum(obs[:,j+1]); totalP:=sum(pred[:,j+1]);
        mae:=sum(abs(pred[k,j+1]-obs[k,j+1]) for k in 1:D)/D;
        err:=totalP-totalO;
        S.print(nombres[i]+","+indicadores[j]+","+String(totalO,significantDigits=12)+","+String(totalP,significantDigits=12)+","+String(mae,significantDigits=12)+","+String(err,significantDigits=12),"evaluacion.csv");
      end for;
    end for;
    S.close("evaluacion.csv");
    ok:=true;
    S.print("EVAL64_OK");
  end comparar;
  model Evaluacion
    parameter Integer D=31;
    Boolean ok(fixed=true);
  algorithm
    when initial() then
      ok:=comparar(D);
    end when;
  end Evaluacion;
end Transferencia64;
