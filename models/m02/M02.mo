within ;
package M02
  import S=Modelica.Utilities.Streams;
  constant Real inf=1e12;
  impure function leer
    input String f;
    input Integer n;
    input Integer c;
    output Real x[n,c];
  protected
    String l[n];
    Integer p;
  algorithm
    assert(S.countLines(f)==n,"Filas inesperadas "+f);
    l:=S.readFile(f);
    for i in 1:n loop
      p:=1;
      for j in 1:c loop (x[i,j],p):=Modelica.Utilities.Strings.scanReal(l[i],p); end for;
    end for;
  end leer;
  function bin
    input Real t;
    output Integer k;
  algorithm
    k:=1+integer(floor(t/300));
  end bin;
  impure function preparar
    input String archivo;
    input Integer D;
    input Boolean ajuste;
    output Boolean ok;
  protected
    Integer n=S.countLines(archivo), N=D*288;
    Real r[n,5]=leer(archivo,n,5), sensor[N], foto[N], cap[N], primero[N], segundo[N], gaps[N], pars[1,4];
    Boolean presente[N], visto[max(1,integer(max({if r[i,1]==3 then r[i,3] else 1.0 for i in 1:n})))];
    Real sumaGrupo, personas, precola, gmedia, adm, tc, ac, ant, t, u, pago;
    Integer k, id, ns, ng, np, na, entero, viejo, estado, nro, idx;
    Real tiempos[100];
    String f;
  algorithm
    
    sensor:=fill(0.0,N); foto:=fill(-1.0,N); cap:=fill(0.0,N);
    primero:=fill(inf,N); segundo:=primero; gaps:=fill(0.0,N);
    presente:=fill(false,N); visto:=fill(false,size(visto,1));
    sumaGrupo:=0; ns:=0; precola:=0; pago:=0; na:=0;
    for i in 1:n loop
      k:=bin(r[i,2]);
      if k>=1 and k<=N then
        if r[i,1]==1 then
          assert(not presente[k],"Sensor duplicado"); presente[k]:=true; sensor[k]:=r[i,3];
        elseif r[i,1]==2 then
          assert(foto[k]<0,"Foto duplicada"); foto[k]:=r[i,3];
        elseif r[i,1]==3 then
          id:=integer(r[i,3]);
          if not visto[id] then
            visto[id]:=true; pago:=pago+1;
            if r[i,2]<primero[k] then segundo[k]:=primero[k]; primero[k]:=r[i,2];
            elseif r[i,2]<segundo[k] then segundo[k]:=r[i,2]; end if;
          end if;
        elseif r[i,1]==4 then
          for j in k:min(N,bin(r[i,3])) loop
            if (j-1)*300>=r[i,2] and (j-1)*300<r[i,3] then cap[j]:=cap[j]+1; end if;
          end for;
        elseif r[i,1]==5 then sumaGrupo:=sumaGrupo+r[i,3]; ns:=ns+1;
        elseif r[i,1]==6 then precola:=precola+r[i,3]+r[i,5]; na:=na+integer(r[i,4]);
        end if;
      end if;
    end for;
    personas:=sum(sensor);
    if ajuste then
      assert(ns>0 and personas>0,"No hay muestra de tamano de grupo");
      gmedia:=sumaGrupo/ns;
      adm:=min(1,max(0,1-precola/max(1,personas/gmedia)));
      ng:=0;
      for j in 1:N loop
        if foto[j]>=2 and cap[j]==1 and segundo[j]<inf and segundo[j]>primero[j] then
          ng:=ng+1; gaps[ng]:=segundo[j]-primero[j];
        end if;
      end for;
      // Mediana de gaps de cobro consecutivos con foto de fila >=2 y un cajero programado.
      // No es un cronometraje: condicionada a dos cobros dentro de los mismos 5 minutos.
      if ng>=10 then
        gaps[1:ng]:=Modelica.Math.Vectors.sort(gaps[1:ng]);
        tc:=(gaps[div(ng+1,2)]+gaps[div(ng+2,2)])/2;
      else tc:=45; end if;
      S.print(String(gmedia,significantDigits=12)+" "+String(adm,significantDigits=12)+" "+String(tc)+" "+String(ng),"parametros.dat");
      S.close("parametros.dat");
      S.print(String(pago/max(1,personas/gmedia*adm),significantDigits=12)+" "+String(na/max(1,personas/gmedia*adm),significantDigits=12),"conversion.dat"); S.close("conversion.dat");
      S.print("AJUSTE_M02 grupo="+String(gmedia)+" admitidos="+String(adm)+" gap="+String(tc)+" n="+String(ng));
    else
      pars:=leer("parametros.dat",1,4);
      gmedia:=pars[1,1]; adm:=pars[1,2]; tc:=pars[1,3];
      // No usar pagos ni perdidas del contraste como entradas.
      S.print("#1","flujo.txt"); S.print("double datos("+String(N+1)+",3)","flujo.txt");
      for j in 1:N loop
        if foto[j]>=0 then assert(presente[j],"Foto sin sensor"); end if;
        assert(cap[j]<=4,"Mas de cuatro cajeros: ampliar componente");
        S.print(String((j-1)*300)+" "+String(sensor[j]/gmedia*adm/300,significantDigits=12)+" "+String(cap[j]),"flujo.txt");
      end for;
      S.print(String(N*300)+" 0 0","flujo.txt"); S.close("flujo.txt");
      // Dos realizaciones de las posiciones intraintervalo. Misma masa entera, redondeo acumulado.
      nro:=integer(floor(personas/gmedia*adm+0.5));
      for semilla in 1:2 loop
        f:="eventos"+String(semilla)+".txt";
        S.print("#1",f); S.print("double datos("+String(nro+2)+",2)",f); S.print("0 0",f);
        ac:=0; viejo:=0; estado:=12345+semilla*11003; ant:=0;
        for j in 1:N loop
          ac:=ac+sensor[j]/gmedia*adm;
          entero:=integer(floor(ac+0.5))-viejo;
          assert(entero<=100,"Demasiadas llegadas en cinco minutos");
          for i in 1:entero loop
            estado:=integer(mod(16807.0*estado,2147483647.0));
            u:=(estado+0.5)/2147483647.0;
            tiempos[i]:=(j-1)*300+300*u;
          end for;
          if entero>0 then
            tiempos[1:entero]:=Modelica.Math.Vectors.sort(tiempos[1:entero]);
            for i in 1:entero loop
              t:=tiempos[i]; assert(t>ant,"Tiempos no crecientes");
              viejo:=viejo+1;
              S.print(String(t,significantDigits=17)+" "+String(viejo),f); ant:=t;
            end for;
          end if;
        end for;
        assert(viejo==nro,"Masa de llegadas discreta");
        S.print(String(N*300)+" "+String(viejo),f); S.close(f);
      end for;
      S.print("M02_ENTRADAS masa="+String(personas/gmedia*adm)+" entero="+String(nro)+" pagos_ref="+String(pago)+" abandonos_ref="+String(na));
    end if;
    ok:=true;
  end preparar;

  model Preparacion
    parameter String archivo="ajuste.dat";
    parameter Integer D=31;
    parameter Boolean ajuste=true;
    Boolean ok(fixed=true);
  algorithm
    when initial() then ok:=preparar(archivo,D,ajuste); end when;
  end Preparacion;

  model Fluida
    parameter Real tc=45;
    parameter Real paciencia=480;
    Modelica.Blocks.Interfaces.RealInput lambda;
    Modelica.Blocks.Interfaces.RealInput capacidad;
    Real x(start=0,fixed=true);
    Real entraron(start=0,fixed=true), pagos(start=0,fixed=true), abandonos(start=0,fixed=true);
    Real cola, tasa, fuga, espera;
  equation
    tasa=min(max(0,x),capacidad)/tc;
    espera=min(1800,tc*max(0,x)/max(0.25,capacidad));
    fuga=max(0,x)/paciencia*min(1,max(0,(espera-60)/paciencia));
    der(x)=lambda-tasa-fuga;
    der(entraron)=lambda; der(pagos)=tasa; der(abandonos)=fuga;
    cola=max(0,x-capacidad);
    assert(noEvent(abs(entraron-pagos-abandonos-x)<0.02 and x>=-0.01),"Balance fluido");
  end Fluida;

  model Entera
    parameter Real tc=45;
    parameter Real paciencia=480;
    parameter Integer M=128;
    parameter Integer C=4;
    input Integer llegadas;
    input Integer capacidad;
    discrete Integer n(start=0,fixed=true), pagos(start=0,fixed=true), abandonos(start=0,fixed=true);
    discrete Real fila[M](each start=inf,each fixed=true);
    discrete Real fin[C](each start=inf,each fixed=true);
    discrete Integer activos(start=0,fixed=true);
    discrete Real proximo(start=inf,fixed=true);
    Integer cola;
  equation
    cola=n;
    assert(n>=0 and activos>=0 and llegadas==n+activos+pagos+abandonos,"Balance discreto");
  algorithm
    // Eventos reales de llegada, final de servicio, abandono y cambio de turno.
    // Los bucles recorren solo clientes/servidores afectados POR EL EVENTO.
    when {initial(),change(llegadas),change(capacidad),time>=pre(proximo)} then
      n:=pre(n); fila:=pre(fila); fin:=pre(fin);
      pagos:=pre(pagos); abandonos:=pre(abandonos); activos:=pre(activos);
      for j in 1:C loop
        if fin[j]<=time+1e-6 then
          fin[j]:=inf; pagos:=pagos+1; activos:=activos-1;
        end if;
      end for;
      while n>0 and fila[1]+paciencia<=time+1e-6 loop
        fila[1:M-1]:=fila[2:M]; fila[M]:=inf;
        n:=n-1; abandonos:=abandonos+1;
      end while;
      for i in 1:(llegadas-pre(llegadas)) loop
        assert(n<M,"Fila excede memoria");
        n:=n+1; fila[n]:=time;
      end for;
      for j in 1:C loop
        if fin[j]>=inf and activos<capacidad and n>0 then
          fin[j]:=time+tc; activos:=activos+1;
          fila[1:M-1]:=fila[2:M]; fila[M]:=inf; n:=n-1;
        end if;
      end for;
      proximo:=min(min(fin),if n>0 then fila[1]+paciencia else inf);
    end when;
  end Entera;

  model Control
    Entera uno(tc=80), dos(tc=80);
    Integer llegan;
  equation
    llegan=if time>=10 then 3 else 0;
    uno.llegadas=llegan; dos.llegadas=llegan;
    uno.capacidad=1; dos.capacidad=2;
  algorithm
    when time>=11 then assert(uno.cola==2 and dos.cola==1,"Pulso no representado"); end when;
    when time>=91 then assert(uno.pagos==1 and dos.pagos==2,"Tiempo servicio"); end when;
    when terminal() then
      assert(uno.pagos==3 and dos.pagos==3 and uno.cola==0 and dos.cola==0,"Cierre pulso");
      S.print("CONTROL_M02_OK");
    end when;
  end Control;

  model Mes
    parameter Integer D=31;
    parameter Real tc=75;
    Modelica.Blocks.Sources.CombiTimeTable fuente(tableOnFile=true,tableName="datos",fileName="flujo.txt",columns={2,3},smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments);
    Modelica.Blocks.Sources.CombiTimeTable e[2](each tableOnFile=true,each tableName="datos",fileName={"eventos1.txt","eventos2.txt"},each columns={2},each smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments);
    Fluida f[2](tc={45,tc});
    Entera q[4](tc={45,45,tc,tc});
    discrete String linea;
    Real colas[6], pagos[6], abandonos[6];
  equation
    for i in 1:2 loop
      f[i].lambda=fuente.y[1]; f[i].capacidad=fuente.y[2];
    end for;
    for i in 1:4 loop
      q[i].llegadas=integer(e[1+mod(i-1,2)].y[1]);
      q[i].capacidad=integer(fuente.y[2]);
    end for;
    colas=cat(1,{f[i].cola for i in 1:2},{q[i].cola*1.0 for i in 1:4});
    pagos=cat(1,{f[i].pagos for i in 1:2},{q[i].pagos*1.0 for i in 1:4});
    abandonos=cat(1,{f[i].abandonos for i in 1:2},{q[i].abandonos*1.0 for i in 1:4});
  algorithm
    when sample(0,300) then
      linea:=String(time);
      for i in 1:6 loop linea:=linea+" "+String(colas[i],significantDigits=12)+" "+String(pagos[i],significantDigits=12)+" "+String(abandonos[i],significantDigits=12); end for;
      S.print(linea,"pred.dat");
    end when;
    when terminal() then
      S.close("pred.dat"); S.print("MES_M02_OK");
    end when;
  end Mes;

  impure function evaluar
    input String archivo;
    input Integer D;
    output Boolean ok;
  protected
    Integer n=S.countLines(archivo),N=D*288;
    Real r[n,5]=leer(archivo,n,5),p[N+1,19],ref[N],sp,so,mae,pago,ab,prev,actual, diaP[D],diaA[D], pars[1,4],conv[1,2], entrada;
    Integer k, nv, pos, tp,fp,alt;
    Boolean pasa;
    String nombre[7]={"flujo45","flujoMedido","entera45_s1","entera45_s2","enteraMedido_s1","enteraMedido_s2","cero"};
    String linea;
    Boolean visto[max(1,integer(max({if r[i,1]==3 then r[i,3] else 1.0 for i in 1:n})))];
  algorithm
     p:=leer("pred.dat",N+1,19); ref:=fill(-1.0,N);
    pars:=leer("parametros.dat",1,4); conv:=leer("conversion.dat",1,2); entrada:=0;
    diaP:=fill(0.0,D); diaA:=diaP; visto:=fill(false,size(visto,1));
    for i in 1:n loop
      k:=bin(r[i,2]);
      if k>=1 and k<=N then
        if r[i,1]==1 then entrada:=entrada+r[i,3]/pars[1,1]*pars[1,2];
        elseif r[i,1]==2 then ref[k]:=r[i,3];
        elseif r[i,1]==3 then
          if not visto[integer(r[i,3])] then
            visto[integer(r[i,3])]:=true; diaP[1+div(k-1,288)]:=diaP[1+div(k-1,288)]+1;
          end if;
        elseif r[i,1]==6 then diaA[1+div(k-1,288)]:=diaA[1+div(k-1,288)]+r[i,4]; end if;
      end if;
    end for;
    S.print("modo,n,media_obs,media_sim,mae,obs_ge2,sim_ge2,tp,fp,pagos_obs,pagos_sim,aband_obs,aband_sim,puerta_descriptiva","comparacion.csv");
    for m in 1:7 loop
      so:=0; sp:=0; mae:=0; nv:=0; pos:=0;tp:=0;fp:=0;alt:=0;
      for j in 1:N loop
        assert(abs(p[j,1]-(j-1)*300)<0.01,"Fotos no alineadas");
        if ref[j]>=0 then
          actual:=ref[j]; prev:=if m<=6 then p[j,2+3*(m-1)] else 0;
          so:=so+actual; sp:=sp+prev; mae:=mae+abs(prev-actual); nv:=nv+1;
          if actual>=2 then pos:=pos+1; end if;
          if prev>=2 then alt:=alt+1; if actual>=2 then tp:=tp+1; else fp:=fp+1; end if; end if;
        end if;
      end for;
      pago:=if m<=6 then p[N+1,3+3*(m-1)] else -1;
      ab:=if m<=6 then p[N+1,4+3*(m-1)] else -1;
      pasa:=m<=6 and (m==1 or m==3 or m==4 or pars[1,4]>=10) and abs(sp-so)<=max(5,0.30*so) and abs(alt-pos)<=max(5,0.30*pos) and abs(pago-sum(diaP))<=max(5,0.10*sum(diaP)) and abs(ab-sum(diaA))<=max(5,0.30*sum(diaA)) and abs(pago-sum(diaP))<=abs(entrada*conv[1,1]-sum(diaP))+1e-6 and abs(ab-sum(diaA))<=abs(entrada*conv[1,2]-sum(diaA))+1e-6;
      S.print(nombre[m]+","+String(nv)+","+String(so/max(1,nv))+","+String(sp/max(1,nv))+","+String(mae/max(1,nv))+","+String(pos)+","+String(alt)+","+String(tp)+","+String(fp)+","+String(sum(diaP))+","+String(pago)+","+String(sum(diaA))+","+String(ab)+","+String(pasa),"comparacion.csv");
    end for;
    S.close("comparacion.csv"); S.print("REGLA_M02 pagos="+String(entrada*conv[1,1])+" abandonos="+String(entrada*conv[1,2])); ok:=true; S.print("EVAL_M02_OK");
  end evaluar;
  model Evaluacion
    parameter String archivo="contraste.dat";
    parameter Integer D=31;
    Boolean ok(fixed=true);
  algorithm
    when initial() then ok:=evaluar(archivo,D); end when;
  end Evaluacion;
end M02;
