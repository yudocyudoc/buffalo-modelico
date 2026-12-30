within ;
package M01
  import S=Modelica.Utilities.Streams;
  constant Integer D=31;
  constant Integer N=D*288;
  impure function leer
    input String archivo;
    input Integer n;
    input Integer c;
    input Integer saltar=0;
    output Real a[n,c];
  protected
    String l[n+saltar];
    Integer p;
  algorithm
    assert(S.countLines(archivo)==n+saltar,"Cantidad de filas incorrecta "+archivo);
    l:=S.readFile(archivo);
    for i in 1:n loop
      p:=1;
      for j in 1:c loop (a[i,j],p):=Modelica.Utilities.Strings.scanReal(l[i+saltar],p); end for;
    end for;
  end leer;
  function indice
    input Real t;
    output Integer i;
  algorithm
    i:=1+integer(floor(t/300));
  end indice;
  impure function reponderar
    output Boolean ok;
  protected
    Real a[N+1,18], originales[N+1,18];
    Integer ns=S.countLines("sensor25.dat");
    Real s[ns,3], e[N];
    Boolean presente[N];
    Integer k,bloques,omitidos;
    Real total[4], den;
    String linea;
  algorithm
    a:=leer("entradas_300.txt",N+1,18,2);
    originales:=a;
    s:=leer("sensor25.dat",ns,3);
    e:=fill(0.0,N); presente:=fill(false,N);
    for j in 1:ns loop
      k:=indice(s[j,1]);
      assert(k>=1 and k<=N and s[j,1]==(k-1)*300 and not presente[k],"Sensor fuera de rejilla o repetido");
      presente[k]:=true;
      e[k]:=s[j,2];
      assert(e[k]>=0,"Entradas negativas");
    end for;
    bloques:=0; omitidos:=0;
    for b in 1:div(N,3) loop
      k:=1+(b-1)*3;
      for c in 1:4 loop total[c]:=sum(a[k:k+2,c+1]); end for;
      den:=sum(e[k:k+2]);
      if presente[k] and presente[k+1] and presente[k+2] and den>0 then
        for j in k:k+2 loop a[j,2:5]:=total*e[j]/den; end for;
        bloques:=bloques+1;
      elseif sum(total)>0 then
        omitidos:=omitidos+1;
      end if;
      for c in 1:4 loop
        assert(abs(sum(a[k:k+2,c+1])-sum(originales[k:k+2,c+1]))<1e-9,"Masa de cohorte alterada");
      end for;
    end for;
    // El canal delivery, turnos y todos los parametros permanecen byte-equivalentes al valor original.
    assert(max(abs(a[:,6:18]-originales[:,6:18]))==0,"Cambio no autorizado en entradas");
    S.print("#1","entradas_sensor.txt"); S.print("double entradas("+String(N+1)+",18)","entradas_sensor.txt");
    for j in 1:N+1 loop
      linea:=String(a[j,1],significantDigits=12);
      for c in 2:18 loop linea:=linea+" "+String(a[j,c],significantDigits=12); end for;
      S.print(linea,"entradas_sensor.txt");
    end for;
    S.close("entradas_sensor.txt");
    S.print("REPARTO_M01_OK bloques="+String(bloques)+" sin_sensor_o_cero="+String(omitidos));
    ok:=true;
  end reponderar;
  model Preparar
    Boolean ok(fixed=true);
  algorithm
    when initial() then ok:=reponderar(); end when;
  end Preparar;
  model FotoMes
    extends Transferencia64.Mes;
    parameter String fotos="fotos.dat";
    Real cajaTotal,cajaEspera,barraTotal,barraEspera;
  equation
    cajaTotal=negocio.servicio.totalCaja;
    cajaEspera=max(0,cajaTotal-negocio.cajeros);
    barraTotal=negocio.servicio.trabajoBarra;
    barraEspera=max(0,barraTotal-negocio.servicio.disponibleBarra);
  algorithm
    when sample(0,300) then
      if time<D*86400 then
        S.print(String(time,significantDigits=12)+" "+String(cajaTotal,significantDigits=12)+" "+String(cajaEspera,significantDigits=12)+" "+String(barraTotal,significantDigits=12)+" "+String(barraEspera,significantDigits=12)+" "+String(negocio.esperaProxy/60,significantDigits=12),fotos);
      end if;
    end when;
    when terminal() then
      S.close(fotos);
      S.print("FOTOS_M01_OK");
    end when;
  end FotoMes;
  impure function evaluar
    output Boolean ok;
  protected
    Integer n24=S.countLines("observacion2024.dat"),n25=S.countLines("observacion2025.dat"),ns=S.countLines("sensor25.dat"),nm=S.countLines("muestra25.dat");
    Real o24[n24,4],o25[n25,4],s[ns,3],m[nm,4],f[N,6],fpos[N,6],fsen[N,6];
    Real perfil[288,2], sensorFila[N];
    Integer nPerfil[288];
    Boolean presente[N];
    Integer k,h,c,verdadAlta,predAlta,tp,fp,nValid,nSensor;
    Real obs,pred,so,sp,err,sensorErr,waitO,waitP,waitS;
    Integer nw;
    String nombres[4]={"POS","sensor","perfil24","cero"};
    String indicadores[4]={"caja_acervo","caja_espera","barra_acervo","barra_espera"};
    String diario[8]={"compras","salon","sin_mesa","no_forma","abandona","ocupacion_mesa_min","limpieza_mesa_min","ventas"};
    Real od[D,9],pd[D,9];
  algorithm
    o24:=leer("observacion2024.dat",n24,4);
    o25:=leer("observacion2025.dat",n25,4);
    s:=leer("sensor25.dat",ns,3); m:=leer("muestra25.dat",nm,4);
    fpos:=leer("fotos_POS.dat",N,6); fsen:=leer("fotos_sensor.dat",N,6);
    perfil:=fill(0.0,288,2); nPerfil:=fill(0,288);
    for j in 1:n24 loop
      h:=1+mod(indice(o24[j,1])-1,288);
      perfil[h,:]:=perfil[h,:]+o24[j,2:3];
      nPerfil[h]:=nPerfil[h]+1;
    end for;
    for h in 1:288 loop
      if nPerfil[h]>0 then perfil[h,:]:=perfil[h,:]/nPerfil[h]; end if;
    end for;
    // Asegurar alineacion exacta, no comparar fotos desplazadas.
    for j in 1:N loop
      assert(fpos[j,1]==(j-1)*300 and fsen[j,1]==(j-1)*300,"Fotos desplazadas");
    end for;
    S.print("modo,indicador,n,media_obs,media_sim,mae,n_obs_ge2,n_sim_ge2,tp_ge2,fp_ge2","colas.csv");
    for modo in 1:4 loop
      f:=if modo==1 then fpos else fsen;
      for z in 1:4 loop
        c:=if z<=2 then 1 else 2;
        so:=0; sp:=0; err:=0; verdadAlta:=0; predAlta:=0; tp:=0; fp:=0; nValid:=0;
        for j in 1:n25 loop
          k:=indice(o25[j,1]); h:=1+mod(k-1,288);
          assert(k>=1 and k<=N and o25[j,1]==(k-1)*300,"Observacion no alineada");
          // Misma cobertura de evaluacion para las cuatro alternativas.
          if nPerfil[h]>0 then
            obs:=o25[j,c+1];
            pred:=if modo<=2 then f[k,z+1] elseif modo==3 then perfil[h,c] else 0;
            nValid:=nValid+1; so:=so+obs; sp:=sp+pred; err:=err+abs(pred-obs);
            if obs>=2 then verdadAlta:=verdadAlta+1; end if;
            if pred>=2 then
              predAlta:=predAlta+1;
              if obs>=2 then tp:=tp+1; else fp:=fp+1; end if;
            end if;
          end if;
        end for;
        assert(nValid>0,"Sin observaciones comparables");
        S.print(nombres[modo]+","+indicadores[z]+","+String(nValid)+","+String(so/nValid,significantDigits=12)+","+String(sp/nValid,significantDigits=12)+","+String(err/nValid,significantDigits=12)+","+String(verdadAlta)+","+String(predAlta)+","+String(tp)+","+String(fp),"colas.csv");
      end for;
    end for;
    S.close("colas.csv");
    // Sensor y observacion manual son dos registros, no una verdad perfecta.
    sensorFila:=fill(0.0,N); presente:=fill(false,N);
    for j in 1:ns loop k:=indice(s[j,1]); sensorFila[k]:=s[j,3]; presente[k]:=true; end for;
    sensorErr:=0; nSensor:=0;
    for j in 1:n25 loop
      k:=indice(o25[j,1]);
      if presente[k] then sensorErr:=sensorErr+abs(sensorFila[k]-o25[j,2]); nSensor:=nSensor+1; end if;
    end for;
    S.print("MEDICION_M01 sensor_vs_manual_n="+String(nSensor)+" mae="+String(sensorErr/max(1,nSensor)));
    // Espera solo descriptiva: proxy instantaneo aproximado a la hora de llegada del muestreo.
    waitO:=0; waitP:=0; waitS:=0; nw:=0;
    for j in 1:nm loop
      if m[j,3]==1 and m[j,4]>=0 then
        k:=indice(m[j,1]);
        waitO:=waitO+m[j,4]; waitP:=waitP+fpos[k,6]; waitS:=waitS+fsen[k,6]; nw:=nw+1;
      end if;
    end for;
    S.print("ESPERA_M01 n="+String(nw)+" observada="+String(waitO/max(1,nw))+" proxy_POS="+String(waitP/max(1,nw))+" proxy_sensor="+String(waitS/max(1,nw)));
    od:=Transferencia64.tabla("observado25.dat",D);
    S.print("modo,indicador,observado,simulado,mae_dia","diario.csv");
    for modo in 1:3 loop
      pd:=Transferencia64.tabla((if modo==1 then "POS" elseif modo==2 then "sensor" else "regla_conversion")+".dat",D);
      for j in 1:8 loop
        S.print((if modo==1 then "POS" elseif modo==2 then "sensor" else "regla_conversion")+","+diario[j]+","+String(sum(od[:,j+1]),significantDigits=12)+","+String(sum(pd[:,j+1]),significantDigits=12)+","+String(sum(abs(pd[k,j+1]-od[k,j+1]) for k in 1:D)/D,significantDigits=12),"diario.csv");
      end for;
    end for;
    S.close("diario.csv");
    ok:=true; S.print("EVAL_M01_OK");
  end evaluar;
  model Evaluacion
    Boolean ok(fixed=true);
  algorithm
    when initial() then ok:=evaluar(); end when;
  end Evaluacion;
end M01;
