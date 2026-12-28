within;
package BancoDuracion
  constant Integer H=3600 "Horizonte de edad en segundos";
  constant Integer P=240 "Muestras de ocupacion cada minuto de 8 a 12";
  constant Integer edades[9]={0,30,60,120,180,300,600,1200,1800};

  function seleccion
    input BancoNativo.Registro r[:];
    input Integer mes;
    input Integer minimo=100;
    output Boolean incluir[31];
  protected
    Integer n[31];
  algorithm
    n:=fill(0,31);
    for j in 1:size(r,1) loop
      if r[j].resultado==1 and r[j].si>=BancoNativo.inicio and r[j].si<BancoNativo.fin then
        n[r[j].dia]:=n[r[j].dia]+1;
      end if;
    end for;
    for d in 1:31 loop
      incluir[d]:=BancoNativo.diaLaboral(mes,d) and n[d]>=minimo;
    end for;
  end seleccion;

  function curva
    input BancoNativo.Registro r[:];
    input Boolean incluir[31];
    output Real S[H] "P(duracion > edad), edad=indice-1";
    output Real resumen[4] "n, media completa s, P(d>=H), media restringida";
  protected
    Integer hist[H+1];
    Integer n;
    Integer d;
    Integer acumulado;
    Real total;
  algorithm
    hist:=fill(0,H+1); n:=0; total:=0;
    for j in 1:size(r,1) loop
      if incluir[r[j].dia] and r[j].resultado==1 and r[j].si>=BancoNativo.inicio and r[j].si<BancoNativo.fin then
        d:=r[j].sf-r[j].si;
        assert(d>=0,"Duracion negativa");
        n:=n+1; total:=total+d;
        hist[min(d,H)+1]:=hist[min(d,H)+1]+1;
      end if;
    end for;
    assert(n>0 and total>0,"Sin servicios validos");
    acumulado:=hist[H+1];
    for i in H:-1:1 loop
      S[i]:=acumulado/(1.0*n);
      acumulado:=acumulado+hist[i];
    end for;
    assert(acumulado==n,"Balance del histograma");
    resumen:={n,total/n,hist[H+1]/(1.0*n),sum(S)};
    for i in 2:H loop
      assert(S[i]<=S[i-1],"Supervivencia no monotona");
    end for;
  end curva;

  function brier
    input Real q "Fraccion observada";
    input Real p "Probabilidad predicha";
    output Real b;
  algorithm
    b:=q*(1-p)^2+(1-q)*p^2;
  end brier;

  function diaOcupacion
    input BancoNativo.Registro r[:];
    input Integer dia;
    input Real S[H];
    input Real media;
    output Integer obs[P] "Ocupacion observada truncada a H";
    output Integer completa[P] "Ocupacion observada sin truncar";
    output Real empirica[P];
    output Real exponencial[P];
  protected
    Integer a;
    Integer b;
    Integer primero;
    Integer ultimo;
    Integer edad;
  algorithm
    obs:=fill(0,P); completa:=fill(0,P);
    empirica:=fill(0.0,P); exponencial:=fill(0.0,P);
    for j in 1:size(r,1) loop
      if r[j].dia==dia and r[j].resultado==1 and r[j].si>=0 and r[j].si<BancoNativo.fin then
        a:=r[j].si; b:=r[j].sf;
        primero:=max(0,div(a-BancoNativo.inicio+59,60));
        // Los pronosticos nunca consultan b, solo a y distribuciones de enero.
        if a+H>BancoNativo.inicio then
          ultimo:=min(P-1,div(a+H-1-BancoNativo.inicio,60));
          for k in primero:ultimo loop
            edad:=BancoNativo.inicio+60*k-a;
            assert(edad>=0 and edad<H,"Edad fuera de soporte");
            empirica[k+1]:=empirica[k+1]+S[edad+1];
            exponencial[k+1]:=exponencial[k+1]+exp(-edad/media);
          end for;
        end if;
        // La verdad usa el fin de servicio solo para puntuar.
        if b>a and b>BancoNativo.inicio then
          ultimo:=min(P-1,div(b-1-BancoNativo.inicio,60));
          for k in primero:ultimo loop
            completa[k+1]:=completa[k+1]+1;
            if BancoNativo.inicio+60*k-a<H then obs[k+1]:=obs[k+1]+1; end if;
          end for;
        end if;
      end if;
    end for;
    assert(sum(obs)<=sum(completa),"Balance ocupacion truncada");
  end diaOcupacion;

  function prueba
    output Boolean ok;
  protected
    BancoNativo.Registro r[2];
    Boolean incluir[31];
    Real S[H];
    Real res[4];
    Integer o[P];
    Integer c[P];
    Real e[P];
    Real x[P];
    Real e2[P];
    Real x2[P];
  algorithm
    r:={BancoNativo.Registro(3,1,-1,-1,28800,28860,1,0),
        BancoNativo.Registro(3,1,-1,-1,28830,28950,2,0)};
    incluir:=seleccion(r,1,1);
    (S,res):=curva(r,incluir);
    assert(res[1]==2 and abs(res[2]-90)<1e-10 and abs(res[4]-90)<1e-10,"Control de duraciones");
    assert(S[1]==1 and S[61]==0.5 and S[121]==0,"Control supervivencia");
    (o,c,e,x):=diaOcupacion(r,3,S,res[2]);
    assert(o[1]==1 and o[2]==1 and o[3]==1 and o[4]==0,"Control ocupacion");
    assert(abs(e[1]-1)<1e-10 and abs(e[2]-1.5)<1e-10 and abs(e[3]-0.5)<1e-10,"Control convolucion");
    r[1]:=BancoNativo.Registro(3,1,-1,-1,28800,29100,1,0);
    (o,c,e2,x2):=diaOcupacion(r,3,S,res[2]);
    assert(sum(abs(e2[k]-e[k]) for k in 1:P)<1e-10 and sum(abs(x2[k]-x[k]) for k in 1:P)<1e-10,"Anticipacion de fin");
    assert(o[4]==1,"Control de verdad modificada");
    ok:=true;
  end prueba;

  impure function mesCurva
    input String archivo;
    input Integer mes;
    input Integer filas;
    output Real S[H];
    output Real res[4];
  protected
    BancoNativo.Registro r[filas];
    Integer n;
    Integer qMal;
    Integer sMal;
    Integer agentes;
    Integer phantom;
    Boolean incluir[31];
  algorithm
    (r,n,qMal,sMal,agentes,phantom):=BancoNativo.leer(archivo,mes,filas);
    incluir:=seleccion(r,mes);
    (S,res):=curva(r,incluir);
  end mesCurva;

  impure function mesOcupacion
    input String archivo;
    input Integer mes;
    input Integer filas;
    input Real S[H];
    input Real media;
    output Real agregado[9];
  protected
    BancoNativo.Registro r[filas];
    Integer n;
    Integer qMal;
    Integer sMal;
    Integer agentes;
    Integer phantom;
    Boolean incluir[31];
    Integer o[P];
    Integer c[P];
    Real e[P];
    Real x[P];
    Real v[9];
    Real tot[9];
    String linea;
    Integer dias;
  algorithm
    (r,n,qMal,sMal,agentes,phantom):=BancoNativo.leer(archivo,mes,filas);
    incluir:=seleccion(r,mes);
    tot:=fill(0.0,9);dias:=0;
    for d in 1:31 loop
      if incluir[d] then
        (o,c,e,x):=diaOcupacion(r,d,S,media);
        // Escala: llamadas simultaneas, una muestra por minuto.
        v:={sum(o)/P,sum(c)/P,sum(e)/P,sum(x)/P,
              sum(abs(e[k]-o[k]) for k in 1:P)/P,
              sum(abs(x[k]-o[k]) for k in 1:P)/P,
              sum((e[k]-o[k])^2 for k in 1:P)/P,
              sum((x[k]-o[k])^2 for k in 1:P)/P,
              sum(c-o)/(1.0*P)};
        linea:=String(mes)+","+String(d);
        for k in 1:9 loop linea:=linea+","+String(v[k],significantDigits=10); end for;
        Modelica.Utilities.Streams.print(linea,"ocupacion_diaria.csv");
        tot:=tot+v;dias:=dias+1;
      end if;
    end for;
    assert(dias>0,"Sin dias");
    agregado:=tot/dias;
    Modelica.Utilities.Streams.print("mes="+String(mes)+" dias="+String(dias));
  end mesOcupacion;

  impure function ejecutar
    input Boolean ocupacion;
    output Boolean ok;
  protected
    constant Integer meses[4]={1,3,4,5};
    constant Integer filas[4]={31599,38801,32036,39553};
    constant String archivos[4]={"January.txt","March.txt","April.txt","May.txt"};
    Real S0[H];
    Real S[H];
    Real res0[4];
    Real res[4];
    Real p;
    Real be;
    Real bx;
    Real ag[9];
    String linea;
    constant String cab="obsTrunc,obsCompleta,empirica,exponencial,MAEemp,MAEexp,MSEemp,MSEexp,ocupacionExcluida";
  algorithm
    assert(prueba(),"Control fallido");
    Modelica.Utilities.Streams.print("DURACION_CONTROL_OK");
    (S0,res0):=mesCurva(archivos[1],meses[1],filas[1]);
    if ocupacion then
      Modelica.Utilities.Streams.print("mes,dia,"+cab,"ocupacion_diaria.csv");
      Modelica.Utilities.Streams.print("mes,"+cab,"ocupacion_resumen.csv");
      for j in 1:4 loop
        ag:=mesOcupacion(archivos[j],meses[j],filas[j],S0,res0[2]);
        linea:=String(meses[j]);
        for k in 1:9 loop linea:=linea+","+String(ag[k],significantDigits=10); end for;
        Modelica.Utilities.Streams.print(linea,"ocupacion_resumen.csv");
      end for;
    else
      Modelica.Utilities.Streams.print("mes,edad_s,S_observada,S_enero_empirica,S_enero_exponencial","curvas.csv");
      Modelica.Utilities.Streams.print("mes,n,media_s,fraccion_ge_3600,media_restringida_s,Brier_empirica,Brier_exponencial","resumen_duracion.csv");
      for j in 1:4 loop
        (S,res):=mesCurva(archivos[j],meses[j],filas[j]);
        be:=0;bx:=0;
        for k in 1:size(edades,1) loop
          p:=exp(-edades[k]/res0[2]);
          be:=be+brier(S[edades[k]+1],S0[edades[k]+1]);
          bx:=bx+brier(S[edades[k]+1],p);
          Modelica.Utilities.Streams.print(String(meses[j])+","+String(edades[k])+","+String(S[edades[k]+1],significantDigits=10)+","+String(S0[edades[k]+1],significantDigits=10)+","+String(p,significantDigits=10),"curvas.csv");
        end for;
        linea:=String(meses[j]);
        for k in 1:4 loop linea:=linea+","+String(res[k],significantDigits=10); end for;
        Modelica.Utilities.Streams.print(linea+","+String(be/size(edades,1),significantDigits=10)+","+String(bx/size(edades,1),significantDigits=10),"resumen_duracion.csv");
      end for;
    end if;
    if ocupacion then
      Modelica.Utilities.Streams.close("ocupacion_diaria.csv");
      Modelica.Utilities.Streams.close("ocupacion_resumen.csv");
    else
      Modelica.Utilities.Streams.close("curvas.csv");
      Modelica.Utilities.Streams.close("resumen_duracion.csv");
    end if;
    ok:=true;
    Modelica.Utilities.Streams.print("DURACION_NATIVA_OK");
  end ejecutar;

  model Curvas
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then
      ok:=ejecutar(false);
      assert(ok,"Curvas incompletas");
    end when;
  equation
    der(reloj)=1;
  end Curvas;

  model Ocupacion
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then
      ok:=ejecutar(true);
      assert(ok,"Ocupacion incompleta");
    end when;
  equation
    der(reloj)=1;
  end Ocupacion;
  annotation(uses(Modelica(version="4.0.0")));
end BancoDuracion;
