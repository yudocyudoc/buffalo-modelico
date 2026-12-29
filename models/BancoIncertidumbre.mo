within;
package BancoIncertidumbre
  constant Integer D=61;
  constant Integer N=9;
  constant Integer C=14 "Ventana de residuos pasados";
  constant Real costos[5]={0,5,10,20,40} "Equivalentes de llamadas completadas por mañana";
  constant Real eps=1e-7;

  impure function leerCSV
    input String ruta;
    input Integer filas;
    input Integer cols;
    output Real x[filas,cols];
  protected
    String lineas[:]=Modelica.Utilities.Streams.readFile(ruta);
    Integer p;
    Integer q;
    Integer l;
  algorithm
    assert(size(lineas,1)==filas+1,"Numero de filas");
    for i in 1:filas loop
      p:=1;l:=Modelica.Utilities.Strings.length(lineas[i+1]);
      for j in 1:cols loop
        (x[i,j],q):=Modelica.Utilities.Strings.scanReal(lineas[i+1],p);
        assert(q>p,"Celda numerica");
        if j<cols then
          assert(q<=l,"Faltan columnas");
          assert(Modelica.Utilities.Strings.substring(lineas[i+1],q,q)==",","Separador CSV");
        else
          assert(q>l,"Columnas extra");
        end if;
        p:=q+1;
      end for;
    end for;
  annotation(Inline=false);
  end leerCSV;

  function grupo
    input Integer m;
    output Integer g;
  algorithm
    g:=if m==1 then 1 else if m==3 then 2 else if m==4 then 3 else if m==5 then 4 else 0;
    assert(g>0,"Mes no esperado");
  end grupo;

  function score
    input Real y;
    input Real l;
    input Real u;
    output Real s;
  algorithm
    assert(u>=l,"Intervalo");
    s:=max(0.0,max(l-y,y-u));
  end score;

  function prueba
    output Boolean ok;
  algorithm
    assert(score(3,2,4)==0 and score(1,2,4)==1 and score(7,2,4)==3,"Control residual");
    ok:=true;
  end prueba;

  impure function cobertura
    input Integer filas;
    output Boolean ok;
  protected
    Real x[filas,23];
    constant Integer pc[4]={10,11,14,15};
    constant Integer oc[4]={18,19,20,21};
    constant String nombres[4]={"Qmedia","Bmedia","abandonos","inicios"};
    constant String metodos[4]={"Pareto","Nueve","Nueve_calibrado","CincoPrevios_calibrado"};
    constant Integer meses[5]={1,3,4,5,0};
    Real y[D,4];
    Real pl[D,4];
    Real pu[D,4];
    Real al[D,4];
    Real au[D,4];
    Real hist[D,4];
    Real bhist[D,4];
    Real centro[D,4];
    Integer m[D];
    Integer dia[D];
    Integer nr[D];
    Integer ix;
    Real v;
    Real a;
    Real b;
    Integer hit0[2,4];
    Integer count[5];
    Integer hit[5,4,4];
    Real ancho[5,4,4];
    Integer conjunto[5,4];
    Real l[4,4];
    Real u[4,4];
    Boolean joint[4];
    Integer g;
    Integer h;
    Real radio;
    Real bradio;
    String linea;
  algorithm
    assert(filas==D*N and prueba(),"Control");
    x:=leerCSV("banco_45_trayectorias.csv",filas,23);
    hit0:=fill(0,2,4);count:=fill(0,5);hit:=fill(0,5,4,4);ancho:=fill(0.0,5,4,4);conjunto:=fill(0,5,4);
    hist:=fill(0.0,D,4);bhist:=fill(0.0,D,4);centro:=fill(0.0,D,4);
    for d in 1:D loop
      ix:=(d-1)*N+1;
      m[d]:=integer(x[ix,1]);dia[d]:=integer(x[ix,2]);nr[d]:=0;
      if d>1 then assert(32*m[d]+dia[d]>32*m[d-1]+dia[d-1],"Orden calendario");end if;
      for j in 1:4 loop
        y[d,j]:=x[ix,oc[j]];
        al[d,j]:=x[ix,pc[j]];au[d,j]:=al[d,j];
        pl[d,j]:=0;pu[d,j]:=0;
      end for;
      for k in 1:N loop
        ix:=(d-1)*N+k;
        assert(x[ix,1]==m[d] and x[ix,2]==dia[d] and x[ix,3]==k,"Fecha y candidato unicos");
        for j in 1:4 loop
          assert(x[ix,oc[j]]==y[d,j],"Observacion compartida");
          v:=x[ix,pc[j]];al[d,j]:=min(al[d,j],v);au[d,j]:=max(au[d,j],v);
          if x[ix,6]==1 then
            if nr[d]==0 then pl[d,j]:=v;pu[d,j]:=v;
            else pl[d,j]:=min(pl[d,j],v);pu[d,j]:=max(pu[d,j],v);end if;
          end if;
        end for;
        assert(x[ix,6]==0 or x[ix,6]==1,"Marca Pareto");
        if x[ix,6]==1 then nr[d]:=nr[d]+1;end if;
      end for;
      assert(nr[d]>=1,"Frontera vacia");
      for j in 1:4 loop
        assert(al[d,j]<=pl[d,j] and au[d,j]>=pu[d,j],"Subconjunto");
        if score(y[d,j],pl[d,j],pu[d,j])<=eps then hit0[1,j]:=hit0[1,j]+1;end if;
        hist[d,j]:=score(y[d,j],al[d,j],au[d,j]);
        if hist[d,j]<=eps then hit0[2,j]:=hit0[2,j]+1;end if;
        if d>5 then
          centro[d,j]:=sum(y[p,j] for p in d-5:d-1)/5.0;
          bhist[d,j]:=abs(y[d,j]-centro[d,j]);
        end if;
      end for;
    end for;
    Modelica.Utilities.Streams.print("metodo,dias,Q,B,aband,inicios","cobertura_bruta.csv");
    for k in 1:2 loop
      linea:=metodos[k]+","+String(D);
      for j in 1:4 loop linea:=linea+","+String(hit0[k,j]);end for;
      Modelica.Utilities.Streams.print(linea,"cobertura_bruta.csv");
    end for;
    Modelica.Utilities.Streams.print("mes,dia,variable,observado,pareto_min,pareto_max,nueve_min,nueve_max,cal_min,cal_max,regla_min,regla_max,radio_ensamble,radio_regla","cobertura_dias.csv");
    // Primer dia comun: 5 dias para centro simple y luego 14 residuos anteriores.
    for d in 6+C:D loop
      g:=grupo(m[d]);joint:=fill(true,4);
      for j in 1:4 loop
        radio:=max(hist[d-C:d-1,j]);bradio:=max(bhist[d-C:d-1,j]);
        l[1,j]:=pl[d,j];u[1,j]:=pu[d,j];
        l[2,j]:=al[d,j];u[2,j]:=au[d,j];
        l[3,j]:=max(0.0,al[d,j]-radio);u[3,j]:=au[d,j]+radio;
        l[4,j]:=max(0.0,centro[d,j]-bradio);u[4,j]:=centro[d,j]+bradio;
        linea:=String(m[d])+","+String(dia[d])+","+nombres[j]+","+String(y[d,j],significantDigits=10);
        for k in 1:4 loop
          linea:=linea+","+String(l[k,j],significantDigits=10)+","+String(u[k,j],significantDigits=10);
          if score(y[d,j],l[k,j],u[k,j])>eps then joint[k]:=false;end if;
        end for;
        linea:=linea+","+String(radio,significantDigits=10)+","+String(bradio,significantDigits=10);
        Modelica.Utilities.Streams.print(linea,"cobertura_dias.csv");
      end for;
      for z in 1:2 loop
        h:=if z==1 then g else 5;
        count[h]:=count[h]+1;
        for k in 1:4 loop
          if joint[k] then conjunto[h,k]:=conjunto[h,k]+1;end if;
          for j in 1:4 loop
            if score(y[d,j],l[k,j],u[k,j])<=eps then hit[h,k,j]:=hit[h,k,j]+1;end if;
            ancho[h,k,j]:=ancho[h,k,j]+u[k,j]-l[k,j];
          end for;
        end for;
      end for;
    end for;
    assert(count[5]==42,"Cobertura comparable");
    Modelica.Utilities.Streams.print("mes,metodo,dias,cubre_Q,cubre_B,cubre_ab,cubre_inicios,cubre_conjunto,ancho_Q,ancho_B,ancho_ab,ancho_inicios","cobertura_resumen.csv");
    for h in 1:5 loop
      if count[h]>0 then
        for k in 1:4 loop
          linea:=String(meses[h])+","+metodos[k]+","+String(count[h]);
          for j in 1:4 loop linea:=linea+","+String(hit[h,k,j]);end for;
          linea:=linea+","+String(conjunto[h,k]);
          for j in 1:4 loop linea:=linea+","+String(ancho[h,k,j]/count[h],significantDigits=10);end for;
          Modelica.Utilities.Streams.print(linea,"cobertura_resumen.csv");
        end for;
      end if;
    end for;
    Modelica.Utilities.Streams.close("cobertura_bruta.csv");
    Modelica.Utilities.Streams.close("cobertura_dias.csv");
    Modelica.Utilities.Streams.close("cobertura_resumen.csv");
    ok:=true;
    Modelica.Utilities.Streams.print("INCERTIDUMBRE_NATIVO_OK");
  annotation(Inline=false);
  end cobertura;

  function opciones
    input Real ganancias[N,3];
    input Real ca;
    input Real cb;
    output Boolean v[7] "no-op comun, accion rentable comun, desacuerdo total, hay accion robustamente positiva, unos si otros no, tau cambia optimo, f cambia optimo";
  protected
    Real net[N,4];
    Real mejor;
    Boolean win[N,4];
    Boolean comun[4];
    Boolean alguna;
    Boolean pos;
    Boolean noop;
    Boolean localComun;
    Boolean coincide;
  algorithm
    for k in 1:N loop
      net[k,:]:={0.0,ganancias[k,1]-ca,ganancias[k,2]-cb,ganancias[k,3]-ca-cb};
      mejor:=max(net[k,:]);
      for a in 1:4 loop win[k,a]:=net[k,a]>=mejor-eps;end for;
    end for;
    for a in 1:4 loop
      comun[a]:=true;
      for k in 1:N loop comun[a]:=comun[a] and win[k,a];end for;
    end for;
    v:=fill(false,7);
    v[1]:=comun[1];
    for a in 2:4 loop
      if min(net[:,a])>eps then
        v[4]:=true;
        if comun[a] then v[2]:=true;end if;
      end if;
    end for;
    alguna:=false;
    for a in 1:4 loop alguna:=alguna or comun[a];end for;
    v[3]:=not alguna;
    pos:=false;noop:=false;
    for k in 1:N loop
      if max(net[k,:])>eps then pos:=true;end if;
      if win[k,1] then noop:=true;end if;
    end for;
    v[5]:=pos and noop;
    // Interseccion vacia de optimos al variar solo tau o solo f.
    for f in 1:3 loop
      localComun:=false;
      for a in 1:4 loop
        coincide:=true;
        for t in 1:3 loop coincide:=coincide and win[(f-1)*3+t,a];end for;
        localComun:=localComun or coincide;
      end for;
      if not localComun then v[6]:=true;end if;
    end for;
    for t in 1:3 loop
      localComun:=false;
      for a in 1:4 loop
        coincide:=true;
        for f in 1:3 loop coincide:=coincide and win[(f-1)*3+t,a];end for;
        localComun:=localComun or coincide;
      end for;
      if not localComun then v[7]:=true;end if;
    end for;
  end opciones;

  function controlDecision
    output Boolean ok;
  protected
    Real g[N,3];
    Boolean r[7];
  algorithm
    g:=fill(0.0,N,3);r:=opciones(g,5,5);
    assert(r[1] and not r[3] and not r[4],"Control sin beneficio");
    for k in 1:N loop g[k,:]:={10.0,0.0,10.0};end for;
    r:=opciones(g,5,5);
    assert(not r[1] and r[2] and r[4] and not r[3] and not r[6] and not r[7],"Control A");
    g[1,:]:={0.0,12.0,12.0};
    r:=opciones(g,5,5);
    assert(r[3] and r[6] and r[7],"Control desacuerdo");
    ok:=true;
  end controlDecision;

  impure function decision
    input Integer filas;
    output Boolean ok;
  protected
    Real x[filas,18];
    Integer m;
    Integer d;
    Integer ix;
    Real G[N,3];
    Real inter[N];
    Real diferencia[N];
    Boolean v[7];
    Integer n[5,5,7];
    String linea;
  algorithm
    assert(filas==D*N and controlDecision(),"Control decision");
    x:=leerCSV("banco_46_intervenciones.csv",filas,18);n:=fill(0,5,5,7);
    Modelica.Utilities.Streams.print("mes,dia,A_min,A_max,B_min,B_max,C_min,C_max,BmenosA_min,BmenosA_max,inter_min,inter_max","decision_umbrales.csv");
    for i in 1:D loop
      ix:=(i-1)*N+1;m:=integer(x[ix,1]);d:=integer(x[ix,2]);
      if i>1 then assert(32*m+d>32*x[ix-N,1]+x[ix-N,2],"Orden calendario");end if;
      for k in 1:N loop
        ix:=(i-1)*N+k;
        assert(x[ix,1]==m and x[ix,2]==d and x[ix,3]==k,"Fecha y candidato unicos");
        G[k,:]:={x[ix,9],x[ix,12],x[ix,15]};
        inter[k]:=x[ix,18];
        assert(abs(inter[k]-(G[k,3]-G[k,1]-G[k,2]))<1e-5,"Interaccion");
        diferencia[k]:=G[k,2]-G[k,1];
      end for;
      linea:=String(m)+","+String(d);
      for a in 1:3 loop linea:=linea+","+String(min(G[:,a]),significantDigits=10)+","+String(max(G[:,a]),significantDigits=10);end for;
      linea:=linea+","+String(min(diferencia),significantDigits=10)+","+String(max(diferencia),significantDigits=10)+","+String(min(inter),significantDigits=10)+","+String(max(inter),significantDigits=10);
      Modelica.Utilities.Streams.print(linea,"decision_umbrales.csv");
      for a in 1:5 loop
        for b in 1:5 loop
          v:=opciones(G,costos[a],costos[b]);
          for k in 1:7 loop if v[k] then n[a,b,k]:=n[a,b,k]+1;end if;end for;
        end for;
      end for;
    end for;
    Modelica.Utilities.Streams.print("costoA,costoB,dias,no_accion_optima_comun,accion_rentable_optima_comun,sin_optimo_comun,alguna_accion_estrictamente_positiva_en_todos,unos_si_otros_no,tau_cambia_optimo,f_cambia_optimo","decision_grid.csv");
    for a in 1:5 loop
      for b in 1:5 loop
        linea:=String(costos[a])+","+String(costos[b])+","+String(D);
        for k in 1:7 loop linea:=linea+","+String(n[a,b,k]);end for;
        Modelica.Utilities.Streams.print(linea,"decision_grid.csv");
      end for;
    end for;
    Modelica.Utilities.Streams.close("decision_umbrales.csv");Modelica.Utilities.Streams.close("decision_grid.csv");
    ok:=true;Modelica.Utilities.Streams.print("INCERTIDUMBRE_NATIVO_OK");
  annotation(Inline=false);
  end decision;

  model Prediccion
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=cobertura(549);assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end Prediccion;
  model Costos
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=decision(549);assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end Costos;
  annotation(uses(Modelica(version="4.0.0")));
end BancoIncertidumbre;
