within;
package BancoPermanencia
  constant Integer N=9;
  constant Real costos[3]={5,10,20};
  constant String nombres[7]={"Nada","C_fija","C_5min","C_20min","C_60min","C_8a10","A_fija"};
  constant Real recargos[5]={0,0.25,0.5,1,2};
  function simular
    input Integer E[:];
    input Real K[:];
    input Real media;
    input Real tasa;
    input Real f;
    input Real tau;
    input Integer modo;
    input Integer warm=3600;
    input Integer bloque=1800;
    input Integer intervalo=60;
    input Integer demoraActivacion=300;
    input Integer minimoActivo=300;
    output Real v[6] "Cola media, abandonos, completados, segundos A, segundos B, episodios";
  protected
    Real q;
    Real b;
    Real dq;
    Real db;
    Real s;
    Real acum;
    Real extra;
    Real t;
    Integer h;
    Integer n;
    Integer pendiente;
    Integer inicio;
    Integer tipo;
    Boolean activo;
  algorithm
    assert(size(E,1)==size(K,1)*bloque and f>0 and tau>=1 and modo>=0 and modo<=7 and intervalo>0 and demoraActivacion>0 and minimoActivo>0,"Dimensiones");
    q:=0;b:=0;acum:=0;n:=0;v:=fill(0.0,6);
    activo:=modo>=1 and modo<=3;
    inicio:=if activo then 1 else 0;
    pendiente:=0;
    tipo:=if modo==7 then 3 else if modo<=3 then modo else modo-3;
    if activo then v[6]:=1;end if;
    for i in 1:size(E,1) loop
      // Solo leemos el estado anterior a los eventos de este segundo.
      if modo==7 then
        activo:=i>3600 and i<=10800;
        if i==3601 then v[6]:=1;end if;
      elseif modo>=4 then
        if pendiente==i then
          activo:=true;inicio:=i;pendiente:=0;v[6]:=v[6]+1;
        end if;
        if mod(i-1,intervalo)==0 then
          if activo and i-inicio>=minimoActivo and q<=1 then
            activo:=false;
          elseif not activo and pendiente==0 and q>=3 then
            pendiente:=i+demoraActivacion;
          end if;
        end if;
      end if;
      extra:=if activo and (tipo==1 or tipo==3) then 1 else 0;
      t:=if activo and (tipo==2 or tipo==3) then max(1.0,tau/2) else tau;
      if activo and (tipo==1 or tipo==3) then v[4]:=v[4]+1;end if;
      if activo and (tipo==2 or tipo==3) then v[5]:=v[5]+1;end if;
      h:=div(i-1,bloque)+1;
      db:=min(b,b/max(1.0,media));dq:=min(q,max(0.0,tasa)*q);
      b:=b-db;q:=q-dq+E[i];
      s:=min(q,min(max(0.0,f*K[h]+extra-b),q/t));
      q:=q-s;b:=b+s;
      v[2]:=v[2]+dq;v[3]:=v[3]+db;acum:=acum+E[i];
      assert(q>=-1e-9 and b>=-1e-9 and abs(acum-q-b-v[2]-v[3])<1e-6*(1+acum),"Balance");
      if i>=warm+1 and mod(i-1-warm,intervalo)==0 then n:=n+1;v[1]:=v[1]+q;end if;
    end for;
    assert(n>0 and v[4]<=size(E,1) and v[5]<=size(E,1),"Muestras/activacion");
    v[1]:=v[1]/n;
  annotation(Inline=false);
  end simular;

  function prueba
    output Boolean ok;
  protected
    Real v[6];
  algorithm
    v:=simular({5,0,0,0},{0.0},60,0,1,1,4,0,4,1,2,1);
    assert(v[4]==1 and v[5]==0 and v[6]==1,"Activacion demorada sin anticipacion");
    v:=simular({0,0,0,0},{0.0},60,0,1,1,4,0,4,1,2,1);
    assert(v[4]==0 and v[6]==0,"Sin cola, sin activar");
    v:=simular(fill(0,18000),fill(1.0,10),60,0,1,1,7);
    assert(v[4]==7200 and v[5]==7200 and v[6]==1,"Control calendario");
    ok:=true;
  end prueba;

  impure function mes
    input String archivo;
    input Integer mm;
    input Integer filas;
    input Integer segundos;
    input Real ref[:,18];
    output Integer nd;
    output Real tot[3,5,7,4] "sumas min/max neto; dias positivos; dias negativos";
    output Real ops[7,3];
  protected
    BancoNativo.Registro r[filas];
    Integer proxy[filas];
    Integer destino[filas];
    Integer E[segundos];
    Integer Q[segundos];
    Integer B[segundos];
    Real cap[10];
    Integer ab;
    Integer expo;
    Integer serv;
    Real dur;
    Boolean inc[31];
    Boolean prev[31];
    Integer np;
    Real cap5[10];
    Integer ab5;
    Integer exp5;
    Integer serv5;
    Real dur5;
    Real tasa;
    Real media;
    Real V[N,7,6];
    Real gan[N,3];
    Real act[3];
    Real net[N];
    Integer ix;
    String linea;
  algorithm
    (r,proxy,destino):=BancoExploratorio.leer(archivo,mm,filas);
    inc:=BancoDuracion.seleccion(r,mm);
    nd:=0;tot:=fill(0.0,3,5,7,4);ops:=fill(0.0,7,3);
    for d in 1:31 loop
      if inc[d] then
        (prev,np):=BancoResiduos.previos(inc,d);
        if np==5 then
          cap5:=fill(0.0,10);ab5:=0;exp5:=0;serv5:=0;dur5:=0;
          for p in 1:31 loop
            if prev[p] then
              (E,Q,B,cap,ab,expo,serv,dur):=BancoExploratorio.dia(r,proxy,destino,p,segundos);
              cap5:=cap5+cap/5.0;ab5:=ab5+ab;exp5:=exp5+expo;serv5:=serv5+serv;dur5:=dur5+dur;
            end if;
          end for;
          assert(serv5>0,"Sin servicios previos");
          media:=max(1.0,dur5/serv5);tasa:=if exp5>0 then ab5/(1.0*exp5) else 0;
          (E,Q,B,cap,ab,expo,serv,dur):=BancoExploratorio.dia(r,proxy,destino,d,segundos);
          Modelica.Utilities.Streams.print("PERMANENCIA_DIA "+String(mm)+"/"+String(d));
          for k in 1:N loop
            for m in 1:7 loop
              V[k,m,:]:=simular(E,cap5,media,tasa,BancoExploratorio.factor(k),BancoExploratorio.demora(k),if m==1 then 0 else if m==2 then 3 else if m==6 then 7 else if m==7 then 1 else 6,3600,1800,60,300,if m==4 then 1200 else if m==5 then 3600 else 300);
            end for;
            ix:=0;
            for j in 1:size(ref,1) loop
              if ref[j,1]==mm and ref[j,2]==d and ref[j,3]==k then ix:=j;end if;
            end for;
            assert(ix>0,"Falta referencia 46");
            assert(abs(V[k,1,1]-V[k,2,1]-ref[ix,13])<1e-4 and abs(V[k,1,2]-V[k,2,2]-ref[ix,14])<1e-4 and abs(V[k,2,3]-V[k,1,3]-ref[ix,15])<1e-4,"Equivalencia C fija 46");
            assert(abs(V[k,1,1]-V[k,7,1]-ref[ix,7])<1e-4 and abs(V[k,1,2]-V[k,7,2]-ref[ix,8])<1e-4 and abs(V[k,7,3]-V[k,1,3]-ref[ix,9])<1e-4,"Equivalencia A fija 46");
            assert(V[k,6,4]==7200 and V[k,6,5]==7200 and V[k,6,6]==1,"Calendario");
          end for;
          for m in 1:7 loop
            for k in 1:N loop
              gan[k,:]:={V[k,1,1]-V[k,m,1],V[k,1,2]-V[k,m,2],V[k,m,3]-V[k,1,3]};
            end for;
            for j in 1:3 loop act[j]:=sum(V[k,m,j+3] for k in 1:N)/N;end for;
            ops[m,:]:=ops[m,:]+act;
            linea:=String(mm)+","+String(d)+","+nombres[m];
            for j in 1:3 loop linea:=linea+","+String(min(gan[:,j]),significantDigits=10)+","+String(max(gan[:,j]),significantDigits=10);end for;
            for j in 1:3 loop linea:=linea+","+String(act[j],significantDigits=10);end for;
            for c in 1:3 loop
              for o in 1:5 loop
                for k in 1:N loop
                  net[k]:=gan[k,3]-costos[c]*(V[k,m,4]+V[k,m,5])/segundos-recargos[o]*V[k,m,6]-(if m>=3 and m<=5 and o>1 then 1 else 0);
                end for;
                tot[c,o,m,1]:=tot[c,o,m,1]+min(net);
                tot[c,o,m,2]:=tot[c,o,m,2]+max(net);
                if min(net)>1e-7 then tot[c,o,m,3]:=tot[c,o,m,3]+1;end if;
                if min(net)< -1e-7 then tot[c,o,m,4]:=tot[c,o,m,4]+1;end if;
                if c==2 and o==4 then linea:=linea+","+String(min(net),significantDigits=10)+","+String(max(net),significantDigits=10);end if;
              end for;
            end for;
            Modelica.Utilities.Streams.print(linea,"permanencia_dias.csv");
          end for;
          nd:=nd+1;
        end if;
      end if;
    end for;
  annotation(Inline=false);
  end mes;

  impure function ejecutar
    output Boolean ok;
  protected
    constant Integer meses[4]={1,3,4,5};
    constant Integer filas[4]={31599,38801,32036,39553};
    constant String archivos[4]={"January.txt","March.txt","April.txt","May.txt"};
    Real ref[549,18];
    Real tot[3,5,7,4];
    Real parcial[3,5,7,4];
    Real ops[7,3];
    Real op[7,3];
    Integer nd;
    Integer n;
    String linea;
  algorithm
    assert(prueba(),"Control adaptativo");Modelica.Utilities.Streams.print("PERMANENCIA_CONTROL_OK");
    ref:=BancoIncertidumbre.leerCSV("banco_46_intervenciones.csv",549,18);
    tot:=fill(0.0,3,5,7,4);ops:=fill(0.0,7,3);nd:=0;
    Modelica.Utilities.Streams.print("mes,dia,politica,Qmin,Qmax,abmin,abmax,finmin,finmax,segA_medio,segB_medio,episodios_medios,net_min_c10_o1,net_max_c10_o1","permanencia_dias.csv");
    for j in 1:4 loop
      (n,parcial,op):=mes(archivos[j],meses[j],filas[j],18000,ref);
      nd:=nd+n;tot:=tot+parcial;ops:=ops+op;
    end for;
    assert(nd==61,"Cobertura");
    assert(abs(tot[2,1,3,1]/nd-3.58645585)<1e-6 and abs(tot[2,4,3,1]/nd+3.329244064)<1e-6 and abs(tot[2,4,2,1]/nd+3.371678647)<1e-6,"Equivalencia 50");
    Modelica.Utilities.Streams.print("costo_A_y_B_individual,recargo_por_episodio,politica,dias,neto_min_medio,neto_max_medio,dias_todos_positivos,dias_algun_negativo,minA_medios,minB_medios,episodios_medios","permanencia_resumen.csv");
    for c in 1:3 loop
      for o in 1:5 loop
        for m in 1:7 loop
          linea:=String(costos[c])+","+String(recargos[o])+","+nombres[m]+","+String(nd);
          for k in 1:4 loop linea:=linea+","+String(if k<=2 then tot[c,o,m,k]/nd else tot[c,o,m,k],significantDigits=10);end for;
          for k in 1:3 loop linea:=linea+","+String(ops[m,k]/nd/(if k<=2 then 60 else 1),significantDigits=10);end for;
          Modelica.Utilities.Streams.print(linea,"permanencia_resumen.csv");
        end for;
      end for;
    end for;
    Modelica.Utilities.Streams.close("permanencia_dias.csv");Modelica.Utilities.Streams.close("permanencia_resumen.csv");
    ok:=true;Modelica.Utilities.Streams.print("PERMANENCIA_NATIVO_OK");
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
end BancoPermanencia;
