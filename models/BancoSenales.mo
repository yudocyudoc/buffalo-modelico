within;
package BancoSenales
  constant Integer N=9;
  constant Integer D=61;
  constant Real costos[3]={5,10,20};
  constant String nombres[7]={"Ninguna","f_exacta","tau_exacta","tau_1_vs_resto","tau_90_vs_resto","tau_error_adyacente","Ambas_exactas"};
  function posibles
    input Integer modo;
    input Integer k;
    input Integer s;
    output Boolean p;
  protected
    Integer f;
    Integer t;
  algorithm
    f:=div(k-1,3)+1;t:=mod(k-1,3)+1;
    p:=if modo==1 then s==1 else if modo==2 then s==f else if modo==3 then s==t else if modo==4 then s==(if t==1 then 1 else 2) else if modo==5 then s==(if t==3 then 2 else 1) else if modo==6 then abs(s-t)<=1 else s==k;
  end posibles;

  function resolver
    input Real net[N,4];
    input Integer modo;
    output Real v[3] "garantia, arrepentimiento, mejor garantia condicional";
  protected
    Integer ns;
    Real g;
    Real r;
    Real menor;
    Real mayor;
    Real mejor[N];
  algorithm
    ns:=if modo==1 then 1 else if modo==4 or modo==5 then 2 else if modo==7 then 9 else 3;
    for k in 1:N loop
      mejor[k]:=max(net[k,:]);
      assert(sum(if posibles(modo,k,s) then 1 else 0 for s in 1:ns)>0,"Escenario sin senal");
    end for;
    v:={1e99,0.0,0.0};
    for s in 1:ns loop
      g:=-1e99;r:=1e99;
      assert(sum(if posibles(modo,k,s) then 1 else 0 for k in 1:N)>0,"Senal vacia");
      for a in 1:4 loop
        menor:=1e99;mayor:=0;
        for k in 1:N loop
          if posibles(modo,k,s) then
            menor:=min(menor,net[k,a]);mayor:=max(mayor,mejor[k]-net[k,a]);
          end if;
        end for;
        g:=max(g,menor);r:=min(r,mayor);
      end for;
      v[1]:=min(v[1],g);v[2]:=max(v[2],r);v[3]:=max(v[3],g);
    end for;
  end resolver;

  function prueba
    output Boolean ok;
  protected
    Real net[N,4];
    Real a[3];
    Real b[3];
    Real c[3];
  algorithm
    for k in 1:N loop
      net[k,:]:=if mod(k-1,3)==0 then {0.0,10,-10,-10} else {0.0,-10,10,-10};
    end for;
    a:=resolver(net,3);b:=resolver(net,4);c:=resolver(net,6);
    assert(a[1]==10 and b[1]==10 and c[1]==0 and c[2]==10,"Control senal imperfecta");
    ok:=true;
  end prueba;

  impure function ejecutar
    output Boolean ok;
  protected
    Real x[549,18];
    Real net[N,4];
    Real G[N,3];
    Real v[7,3];
    Real anterior[4,3];
    Real sumas[3,7,3];
    Integer dias[3,7];
    Integer ix;
    String linea;
  algorithm
    assert(prueba(),"Control");
    x:=BancoIncertidumbre.leerCSV("banco_46_intervenciones.csv",549,18);
    sumas:=fill(0.0,3,7,3);dias:=fill(0,3,7);
    Modelica.Utilities.Streams.print("mes,dia,costo,senal,garantia,arrep,mejor_condicional,valor_garantia","senales_dias.csv");
    for d in 1:D loop
      for k in 1:N loop
        ix:=(d-1)*N+k;
        assert(x[ix,1]==x[(d-1)*N+1,1] and x[ix,2]==x[(d-1)*N+1,2] and x[ix,3]==k,"Orden");
        G[k,:]:={x[ix,9],x[ix,12],x[ix,15]};
      end for;
      for c in 1:3 loop
        for k in 1:N loop net[k,:]:={0.0,G[k,1]-costos[c],G[k,2]-costos[c],G[k,3]-2*costos[c]};end for;
        for s in 1:7 loop v[s,:]:=resolver(net,s);end for;
        anterior:=BancoInformacion.medidas(G,costos[c],costos[c]);
        assert(max(abs(v[1,:]-anterior[1,:]))<1e-7 and max(abs(v[2,:]-anterior[2,:]))<1e-7 and max(abs(v[3,:]-anterior[3,:]))<1e-7 and max(abs(v[7,:]-anterior[4,:]))<1e-7,"Equivalencia 49");
        for s in 1:7 loop
          assert(v[s,1]>=v[1,1]-1e-7 and v[s,2]<=v[1,2]+1e-7,"Ignorar senal");
          if s>=4 and s<=6 then assert(v[s,1]<=v[3,1]+1e-7 and v[s,2]>=v[3,2]-1e-7,"Informacion parcial");end if;
          sumas[c,s,:]:=sumas[c,s,:]+v[s,:];
          if v[s,1]>v[1,1]+1e-7 then dias[c,s]:=dias[c,s]+1;end if;
          linea:=String(integer(x[ix,1]))+","+String(integer(x[ix,2]))+","+String(costos[c])+","+nombres[s];
          for j in 1:3 loop linea:=linea+","+String(v[s,j],significantDigits=10);end for;
          linea:=linea+","+String(v[s,1]-v[1,1],significantDigits=10);
          Modelica.Utilities.Streams.print(linea,"senales_dias.csv");
        end for;
      end for;
    end for;
    Modelica.Utilities.Streams.print("costo,senal,dias,garantia_media,arrep_medio,mejor_condicional_medio,precio_max_garantia_medio,dias_mejora","senales_resumen.csv");
    for c in 1:3 loop
      for s in 1:7 loop
        linea:=String(costos[c])+","+nombres[s]+","+String(D);
        for j in 1:3 loop linea:=linea+","+String(sumas[c,s,j]/D,significantDigits=10);end for;
        linea:=linea+","+String((sumas[c,s,1]-sumas[c,1,1])/D,significantDigits=10)+","+String(dias[c,s]);
        Modelica.Utilities.Streams.print(linea,"senales_resumen.csv");
      end for;
    end for;
    Modelica.Utilities.Streams.close("senales_dias.csv");Modelica.Utilities.Streams.close("senales_resumen.csv");
    ok:=true;Modelica.Utilities.Streams.print("SENALES_NATIVO_OK");
  annotation(Inline=false);
  end ejecutar;

  model Principal
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ejecutar();assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end Principal;
  annotation(uses(Modelica(version="4.0.0")));
end BancoSenales;
