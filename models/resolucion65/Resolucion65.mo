within ;
package Resolucion65
  import S=Modelica.Utilities.Streams;
  impure function diagnostico
    input String archivo;
    input Integer D;
    output Real x[3] "espera ponderada diaria media (proxy), caja grupo-min, barra grupo-min";
  protected
    String l[D];
    Integer p;
    Real v[12], espera;
  algorithm
    assert(S.countLines(archivo)==D,"Filas incorrectas");
    l:=S.readFile(archivo);
    x:=fill(0.0,3); espera:=0;
    for i in 1:D loop
      p:=1;
      for j in 1:12 loop (v[j],p):=Modelica.Utilities.Strings.scanReal(l[i],p); end for;
      x[1]:=x[1]+v[10]*v[2];
      espera:=espera+v[2];
      x[2]:=x[2]+v[11];
      x[3]:=x[3]+v[12];
    end for;
    x[1]:=x[1]/max(1e-8,espera);
  end diagnostico;
  impure function comparar
    input Integer D;
    output Boolean ok;
  protected
    Real obs[D,9], pred[D,9], p60[D,9],p30[D,9], aux[3];
    String nombres[5]={"900","300","60","30","regla_conversion"};
    String indicadores[8]={"compras","salon","sin_mesa","no_forma","abandona","ocupacion_mesa_min","limpieza_mesa_min","ventas"};
    Real totalO,totalP,mae;
  algorithm
    obs:=Transferencia64.tabla("observado25.dat",D);
    S.print("modo,indicador,observado,simulado,mae_dia,sesgo_total","evaluacion.csv");
    S.print("modo,espera_proxy_min,caja_grupo_min,barra_grupo_min","diagnostico.csv");
    for i in 1:5 loop
      pred:=Transferencia64.tabla(nombres[i]+".dat",D);
      for j in 1:8 loop
        totalO:=sum(obs[:,j+1]); totalP:=sum(pred[:,j+1]);
        mae:=sum(abs(pred[k,j+1]-obs[k,j+1]) for k in 1:D)/D;
        S.print(nombres[i]+","+indicadores[j]+","+String(totalO,significantDigits=12)+","+String(totalP,significantDigits=12)+","+String(mae,significantDigits=12)+","+String(totalP-totalO,significantDigits=12),"evaluacion.csv");
      end for;
      if i<5 then
        aux:=diagnostico(nombres[i]+".dat",D);
        S.print(nombres[i]+","+String(aux[1],significantDigits=12)+","+String(aux[2],significantDigits=12)+","+String(aux[3],significantDigits=12),"diagnostico.csv");
      end if;
    end for;
    p60:=Transferencia64.tabla("60.dat",D); p30:=Transferencia64.tabla("30.dat",D);
    S.print("CONTROL65_60_30 max_diff_compras="+String(max(abs(p60[:,2]-p30[:,2])),significantDigits=12));
    S.close("evaluacion.csv"); S.close("diagnostico.csv");
    ok:=true; S.print("EVAL65_OK");
  end comparar;
  model Evaluacion
    parameter Integer D=31;
    Boolean ok(fixed=true);
  algorithm
    when initial() then
      ok:=comparar(D);
    end when;
  end Evaluacion;
end Resolucion65;
