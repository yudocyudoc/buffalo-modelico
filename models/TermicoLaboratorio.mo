within;
package TermicoLaboratorio
  constant Integer N=601;
  constant Integer corte=301 "ultimo dato de ajuste: t=300";
  constant Real ganancias[4]={0.3,0.5,0.7,0.9};
  constant Real perdidas[4]={0.002,0.004,0.006,0.008};
  constant Real acoples[3]={0.0005,0.0015,0.003};
  constant Real retardos[3]={5,12,20};

  impure function leer
    output Real x[N,5];
  protected
    String lineas[:]=Modelica.Utilities.Streams.readFile("tclab.csv");
    Integer p;
    Integer q;
    Integer l;
  algorithm
    assert(size(lineas,1)==N+1 and lineas[1]=="Time,Q1,Q2,T1,T2","Esquema");
    for i in 1:N loop
      p:=1;l:=Modelica.Utilities.Strings.length(lineas[i+1]);
      for j in 1:5 loop
        (x[i,j],q):=Modelica.Utilities.Strings.scanReal(lineas[i+1],p);
        assert(q>p,"Celda");
        if j<5 then assert(q<=l and Modelica.Utilities.Strings.substring(lineas[i+1],q,q)==",","Separador");
        else assert(q>l,"Columnas extra");end if;
        p:=q+1;
      end for;
      assert(x[i,1]==i-1 and min(x[i,2:3])>=0 and max(x[i,2:3])<=100,"Reloj o entrada");
      assert(min(x[i,4:5])>0 and max(x[i,4:5])<150,"Temperatura fuera de control");
    end for;
  annotation(Inline=false);
  end leer;

  impure function diagnostico
    output Boolean ok;
  protected
    Real x[N,5];
    Integer a;
    Integer cambios;
    String linea;
  algorithm
    x:=leer();a:=1;cambios:=0;
    Modelica.Utilities.Streams.print("inicio_s,fin_s,Q1_pct,Q2_pct,T1_inicio_C,T1_fin_C,T2_inicio_C,T2_fin_C","termico_tramos.csv");
    for i in 2:N loop
      if x[i,2]<>x[a,2] or x[i,3]<>x[a,3] then
        linea:=String(x[a,1])+","+String(x[i,1])+","+String(x[a,2])+","+String(x[a,3])+","+String(x[a,4])+","+String(x[i,4])+","+String(x[a,5])+","+String(x[i,5]);
        Modelica.Utilities.Streams.print(linea,"termico_tramos.csv");
        a:=i;cambios:=cambios+1;
      end if;
    end for;
    linea:=String(x[a,1])+","+String(x[N,1])+","+String(x[a,2])+","+String(x[a,3])+","+String(x[a,4])+","+String(x[N,4])+","+String(x[a,5])+","+String(x[N,5]);
    Modelica.Utilities.Streams.print(linea,"termico_tramos.csv");
    Modelica.Utilities.Streams.close("termico_tramos.csv");
    Modelica.Utilities.Streams.print("Cambios de consigna: "+String(cambios));
    ok:=true;Modelica.Utilities.Streams.print("TERMICO_DATOS_OK");
  end diagnostico;

  function trayectoria
    input Real x[:,5];
    input Real p[6] "ganancia1/2, perdida1/2, acople, demora sensor";
    input Real ambiente;
    output Real T[size(x,1),2];
  protected
    Real H[2];
    Real S[2];
    Real F[2];
    Real intercambio;
    Real dt=0.2;
  algorithm
    H:=x[1,4:5];S:=H;T[1,:]:=S;
    for i in 2:size(x,1) loop
      for sub in 1:5 loop
        intercambio:=p[5]*(H[1]-H[2]);
        F:={p[1]*x[i-1,2]/100-p[3]*(H[1]-ambiente)-intercambio,
            p[2]*x[i-1,3]/100-p[4]*(H[2]-ambiente)+intercambio};
        if p[6]>0 then S:=S+dt*(H-S)/p[6];end if;
        H:=H+dt*F;
        if p[6]==0 then S:=H;end if;
      end for;
      T[i,:]:=S;
    end for;
  annotation(Inline=false);
  end trayectoria;

  function ajustar
    input Real x[corte,5];
    input Integer familia;
    input Real ambiente;
    output Real mejorP[6];
    output Real mejor;
    output Integer n;
  protected
    Real p[6];
    Real T[corte,2];
    Real e;
    Integer nc;
    Integer nd;
  algorithm
    assert(familia>=1 and familia<=3,"Familia");
    nc:=if familia==1 then 1 else 3;
    nd:=if familia==3 then 3 else 1;
    mejor:=1e99;n:=0;mejorP:=fill(0.0,6);
    for a in 1:4 loop
      for b in 1:4 loop
        for c in 1:4 loop
          for d in 1:4 loop
            for k in 1:nc loop
              for h in 1:nd loop
                p:={ganancias[a],ganancias[b],perdidas[c],perdidas[d],if familia==1 then 0 else acoples[k],if familia==3 then retardos[h] else 0};
                T:=trayectoria(x,p,ambiente);
                e:=sum((T[i,j]-x[i,j+3])^2 for i in 1:corte,j in 1:2)/(2*corte);
                n:=n+1;
                if e<mejor then mejor:=e;mejorP:=p;end if;
              end for;
            end for;
          end for;
        end for;
      end for;
    end for;
  annotation(Inline=false);
  end ajustar;

  impure function experimentar
    output Boolean ok;
  protected
    Real x[N,5];
    Real T[N,2];
    Real p[6];
    Real ambiente;
    Real mse;
    Real error[2];
    Real persistencia[2];
    Integer n;
    String linea;
  algorithm
    x:=leer();
    ambiente:=sum(x[i,j] for i in 1:10,j in 4:5)/20;
    Modelica.Utilities.Streams.print("#1","entradas.txt");
    Modelica.Utilities.Streams.print("double mandos(601,3)","entradas.txt");
    for i in 1:N loop
      Modelica.Utilities.Streams.print(String(x[i,1])+" "+String(x[i,2]/100,significantDigits=12)+" "+String(x[i,3]/100,significantDigits=12),"entradas.txt");
    end for;
    Modelica.Utilities.Streams.close("entradas.txt");
    Modelica.Utilities.Streams.print("familia,candidatos,RMSE_ajuste,RMSE_examen_T1,RMSE_examen_T2,g1,g2,k1,k2,k12,tau","termico_resumen.csv");
    Modelica.Utilities.Streams.print("familia,t,Q1,Q2,T1_obs,T2_obs,T1_sim,T2_sim","termico_curvas.csv");
    for f in 1:3 loop
      (p,mse,n):=ajustar(x[1:corte,:],f,ambiente);
      T:=trayectoria(x,p,ambiente);
      for j in 1:2 loop error[j]:=sqrt(sum((T[i,j]-x[i,j+3])^2 for i in corte+1:N)/(N-corte));end for;
      linea:=String(f)+","+String(n)+","+String(sqrt(mse),significantDigits=10)+","+String(error[1],significantDigits=10)+","+String(error[2],significantDigits=10);
      for j in 1:6 loop linea:=linea+","+String(p[j],significantDigits=10);end for;
      Modelica.Utilities.Streams.print(linea,"termico_resumen.csv");
      // Parametros y extremos para reproduccion con la red fisica MSL.
      linea:=String(f)+","+String(ambiente,significantDigits=12)+","+String(x[1,4],significantDigits=12)+","+String(x[1,5],significantDigits=12);
      for j in 1:6 loop linea:=linea+","+String(p[j],significantDigits=12);end for;
      linea:=linea+","+String(T[N,1],significantDigits=12)+","+String(T[N,2],significantDigits=12);
      Modelica.Utilities.Streams.print(linea,"termico_parametros.csv");
      for i in 1:N loop
        linea:=String(f);
        for j in 1:5 loop linea:=linea+","+String(x[i,j],significantDigits=10);end for;
        for j in 1:2 loop linea:=linea+","+String(T[i,j],significantDigits=10);end for;
        Modelica.Utilities.Streams.print(linea,"termico_curvas.csv");
      end for;
    end for;
    for j in 1:2 loop persistencia[j]:=sqrt(sum((x[corte,j+3]-x[i,j+3])^2 for i in corte+1:N)/(N-corte));end for;
    Modelica.Utilities.Streams.print("RMSE persistencia condicionada al ultimo dato: "+String(persistencia[1])+", "+String(persistencia[2]));
    Modelica.Utilities.Streams.close("termico_resumen.csv");Modelica.Utilities.Streams.close("termico_curvas.csv");Modelica.Utilities.Streams.close("termico_parametros.csv");
    ok:=true;Modelica.Utilities.Streams.print("TERMICO_AJUSTE_OK");
  annotation(Inline=false);
  end experimentar;

  model RedTermica "Dos niveles termicos, transferencia, perdidas, sensor"
    parameter Real ambiente=19.6 annotation(Evaluate=false);
    parameter Real t10=19.93 annotation(Evaluate=false);
    parameter Real t20=19.25 annotation(Evaluate=false);
    parameter Real g1=0.5 annotation(Evaluate=false);
    parameter Real g2=0.5 annotation(Evaluate=false);
    parameter Real k1=0.004 annotation(Evaluate=false);
    parameter Real k2=0.004 annotation(Evaluate=false);
    parameter Real k12=0.0015 annotation(Evaluate=false);
    parameter Real tau=5 annotation(Evaluate=false);
    Modelica.Blocks.Sources.CombiTimeTable mandos(tableOnFile=true,tableName="mandos",fileName="entradas.txt",columns={2,3},smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments);
    Modelica.Thermal.HeatTransfer.Components.HeatCapacitor h1(C=1,T(start=t10+273.15,fixed=true));
    Modelica.Thermal.HeatTransfer.Components.HeatCapacitor h2(C=1,T(start=t20+273.15,fixed=true));
    Modelica.Thermal.HeatTransfer.Components.ThermalConductor salida1(G=k1);
    Modelica.Thermal.HeatTransfer.Components.ThermalConductor salida2(G=k2);
    Modelica.Thermal.HeatTransfer.Components.ThermalConductor intercambio(G=k12);
    Modelica.Thermal.HeatTransfer.Sources.FixedTemperature exterior(T=ambiente+273.15);
    Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow calor1;
    Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow calor2;
    Real s1(start=t10,fixed=true);
    Real s2(start=t20,fixed=true);
    output Real T1;
    output Real T2;
  equation
    calor1.Q_flow=g1*mandos.y[1];calor2.Q_flow=g2*mandos.y[2];
    connect(calor1.port,h1.port);connect(calor2.port,h2.port);
    connect(h1.port,salida1.port_a);connect(h2.port,salida2.port_a);
    connect(salida1.port_b,exterior.port);connect(salida2.port_b,exterior.port);
    connect(h1.port,intercambio.port_a);connect(h2.port,intercambio.port_b);
    der(s1)=if tau>0 then (h1.T-273.15-s1)/max(tau,0.1) else 0;
    der(s2)=if tau>0 then (h2.T-273.15-s2)/max(tau,0.1) else 0;
    T1=if tau>0 then s1 else h1.T-273.15;
    T2=if tau>0 then s2 else h2.T-273.15;
  end RedTermica;

  model Diagnostico
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=diagnostico();assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end Diagnostico;
  model Ajuste
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=experimentar();assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end Ajuste;
  annotation(uses(Modelica(version="4.0.0")));
end TermicoLaboratorio;
