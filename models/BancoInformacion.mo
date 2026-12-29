within;
package BancoInformacion
  constant Integer N=9;
  constant Integer D=61;
  constant Real costos[5]={0,5,10,20,40};
  constant Real eps=1e-7;

  function resolver
    input Real net[N,4] "Nada, A, B, C por escenario";
    input Integer grupos[N];
    input Integer ng;
    output Real r[3] "Ganancia garantizada, arrepentimiento minimax, mayor garantia condicional";
  protected
    Real mejor[N];
    Real minimo;
    Real arrep;
    Real garantia;
    Real mr;
    Integer n;
  algorithm
    for k in 1:N loop mejor[k]:=max(net[k,:]);end for;
    r:={1e99,0.0,0.0};
    for g in 1:ng loop
      garantia:=-1e99;mr:=1e99;
      for a in 1:4 loop
        minimo:=1e99;arrep:=0;n:=0;
        for k in 1:N loop
          if grupos[k]==g then
            n:=n+1;
            minimo:=min(minimo,net[k,a]);
            arrep:=max(arrep,mejor[k]-net[k,a]);
          end if;
        end for;
        assert(n>0,"Grupo vacio");
        garantia:=max(garantia,minimo);mr:=min(mr,arrep);
      end for;
      r[1]:=min(r[1],garantia);r[2]:=max(r[2],mr);r[3]:=max(r[3],garantia);
    end for;
  end resolver;

  function medidas
    input Real G[N,3];
    input Real costoA;
    input Real costoB;
    output Real v[4,3] "sin info, conocer f, conocer tau, conocer ambos";
  protected
    Real net[N,4];
    Integer f[N];
    Integer tau[N];
  algorithm
    assert(costoA>=0 and costoB>=0,"Costos negativos");
    for k in 1:N loop
      net[k,:]:={0.0,G[k,1]-costoA,G[k,2]-costoB,G[k,3]-costoA-costoB};
      f[k]:=div(k-1,3)+1;tau[k]:=mod(k-1,3)+1;
    end for;
    v[1,:]:=resolver(net,fill(1,N),1);
    v[2,:]:=resolver(net,f,3);
    v[3,:]:=resolver(net,tau,3);
    v[4,:]:=resolver(net,1:N,N);
    assert(v[4,2]<eps,"Informacion perfecta");
    for k in 2:4 loop
      assert(v[k,1]>=v[1,1]-eps and v[k,2]<=v[1,2]+eps,"La informacion se puede ignorar");
      assert(v[4,1]>=v[k,1]-eps,"Particion refinada");
    end for;
  end medidas;

  function prueba
    output Boolean ok;
  protected
    Real G[N,3];
    Real v[4,3];
  algorithm
    for k in 1:N loop
      G[k,:]:=if div(k-1,3)==0 then {10.0,-10.0,-10.0} else {-10.0,10.0,-10.0};
    end for;
    v:=medidas(G,0,0);
    assert(v[1,1]==0 and v[2,1]==10 and v[3,1]==0 and v[4,1]==10,"Control: saber f tiene valor");
    assert(v[1,2]==10 and v[2,2]==0 and v[3,2]==10,"Control arrepentimiento");
    ok:=true;
  end prueba;

  impure function ejecutar
    input Integer filas;
    output Boolean ok;
  protected
    Real x[filas,18];
    Real G[N,3];
    Real v[4,3];
    Real sumas[5,5,4,3];
    Integer positivos[5,5,4];
    Integer reduce[5,5,4];
    Integer ix;
    Integer mm;
    Integer dd;
    String linea;
    constant String nombres[4]={"Sin_info","Conocer_f","Conocer_tau","Conocer_ambos"};
  algorithm
    assert(filas==D*N and prueba(),"Control informacion");
    x:=BancoIncertidumbre.leerCSV("banco_46_intervenciones.csv",filas,18);
    sumas:=fill(0.0,5,5,4,3);positivos:=fill(0,5,5,4);reduce:=fill(0,5,5,4);
    Modelica.Utilities.Streams.print("mes,dia,costoA,costoB,senal,garantia,arrepentimiento,mayor_garantia_condicional,valor_garantia,reduccion_arrep","informacion_dias.csv");
    for d in 1:D loop
      ix:=(d-1)*N+1;mm:=integer(x[ix,1]);dd:=integer(x[ix,2]);
      if d>1 then assert(32*mm+dd>32*x[ix-N,1]+x[ix-N,2],"Orden");end if;
      for k in 1:N loop
        ix:=(d-1)*N+k;
        assert(x[ix,1]==mm and x[ix,2]==dd and x[ix,3]==k,"Fecha y candidato");
        G[k,:]:={x[ix,9],x[ix,12],x[ix,15]};
      end for;
      for a in 1:5 loop
        for b in 1:5 loop
          v:=medidas(G,costos[a],costos[b]);
          for k in 1:4 loop
            for j in 1:3 loop sumas[a,b,k,j]:=sumas[a,b,k,j]+v[k,j];end for;
            if v[k,1]>v[1,1]+eps then positivos[a,b,k]:=positivos[a,b,k]+1;end if;
            if v[k,2]<v[1,2]-eps then reduce[a,b,k]:=reduce[a,b,k]+1;end if;
            if a==3 and b==3 then
              linea:=String(mm)+","+String(dd)+",10,10,"+nombres[k];
              for j in 1:3 loop linea:=linea+","+String(v[k,j],significantDigits=10);end for;
              linea:=linea+","+String(v[k,1]-v[1,1],significantDigits=10)+","+String(v[1,2]-v[k,2],significantDigits=10);
              Modelica.Utilities.Streams.print(linea,"informacion_dias.csv");
            end if;
          end for;
        end for;
      end for;
    end for;
    Modelica.Utilities.Streams.print("costoA,costoB,senal,dias,garantia_media,arrep_medio,mayor_garantia_condicional_media,valor_garantia_medio,reduccion_arrep_media,dias_mas_garantia,dias_menos_arrep","informacion_resumen.csv");
    for a in 1:5 loop
      for b in 1:5 loop
        for k in 1:4 loop
          linea:=String(costos[a])+","+String(costos[b])+","+nombres[k]+","+String(D);
          for j in 1:3 loop linea:=linea+","+String(sumas[a,b,k,j]/D,significantDigits=10);end for;
          linea:=linea+","+String((sumas[a,b,k,1]-sumas[a,b,1,1])/D,significantDigits=10)+","+String((sumas[a,b,1,2]-sumas[a,b,k,2])/D,significantDigits=10)+","+String(positivos[a,b,k])+","+String(reduce[a,b,k]);
          Modelica.Utilities.Streams.print(linea,"informacion_resumen.csv");
        end for;
      end for;
    end for;
    Modelica.Utilities.Streams.close("informacion_dias.csv");Modelica.Utilities.Streams.close("informacion_resumen.csv");
    ok:=true;Modelica.Utilities.Streams.print("INFORMACION_NATIVO_OK");
  annotation(Inline=false);
  end ejecutar;

  model Principal
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ejecutar(549);assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end Principal;
  annotation(uses(Modelica(version="4.0.0")));
end BancoInformacion;
