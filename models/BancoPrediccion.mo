within;
package BancoPrediccion
  constant Integer T=BancoTipos.T;
  constant Integer A=BancoTipos.A;
  constant Integer H=BancoDuracion.H;
  constant Integer P=BancoDuracion.P;
  constant Integer inicio=BancoNativo.inicio;
  constant Integer fin=BancoNativo.fin;

  function curvas
    input BancoNativo.Registro r[:];
    input Integer tipo[size(r,1)];
    input Boolean incluir[31];
    output Real S[T+1,H];
    output Integer n[T+1];
  protected
    Integer hist[T+1,H+1];
    Integer d;
    Integer k;
    Integer vivos;
  algorithm
    hist:=fill(0,T+1,H+1);n:=fill(0,T+1);
    for j in 1:size(r,1) loop
      if incluir[r[j].dia] and r[j].resultado==1 and r[j].si>=inicio and r[j].si<fin then
        k:=tipo[j];d:=min(H,r[j].sf-r[j].si);
        assert(d>=0,"Duracion negativa");
        hist[k,d+1]:=hist[k,d+1]+1;hist[T+1,d+1]:=hist[T+1,d+1]+1;
        n[k]:=n[k]+1;n[T+1]:=n[T+1]+1;
      end if;
    end for;
    assert(n[T+1]>0 and sum(n[1:T])==n[T+1],"Balance de calibracion");
    S:=fill(0.0,T+1,H);
    for k in 1:T+1 loop
      if n[k]>0 then
        vivos:=hist[k,H+1];
        for a in H:-1:1 loop
          S[k,a]:=vivos/(1.0*n[k]);vivos:=vivos+hist[k,a];
        end for;
        assert(vivos==n[k],"Balance supervivencia");
      end if;
    end for;
  end curvas;

  function diasPrevios
    input Boolean incluir[31];
    input Integer dia;
    output Boolean previo[31];
    output Integer n;
  algorithm
    previo:=fill(false,31);n:=0;
    for d in dia-1:-1:1 loop
      if incluir[d] and n<5 then previo[d]:=true;n:=n+1;end if;
    end for;
  end diasPrevios;

  function ocupacion
    input BancoNativo.Registro r[:];
    input Integer tipo[size(r,1)];
    input Integer dia;
    input Real S0[T+1,H];
    input Integer n0[T+1];
    input Real S5[T+1,H];
    input Integer n5[T+1];
    output Real v[13] "observada, cuatro medias predichas, cuatro MAE, cuatro MSE";
  protected
    Real pred[4,P];
    Integer obs[P];
    Integer a;
    Integer b;
    Integer primero;
    Integer ultimo;
    Integer edad;
    Integer k0;
    Integer k5;
  algorithm
    pred:=fill(0.0,4,P);obs:=fill(0,P);
    for j in 1:size(r,1) loop
      if r[j].dia==dia and r[j].resultado==1 and r[j].si>=0 and r[j].si<fin then
        a:=r[j].si;b:=r[j].sf;
        primero:=max(0,div(a-inicio+59,60));
        if a+H>inicio then
          ultimo:=min(P-1,div(a+H-1-inicio,60));
          k0:=if n0[tipo[j]]>=30 then tipo[j] else T+1;
          k5:=if n5[tipo[j]]>=30 then tipo[j] else T+1;
          for k in primero:ultimo loop
            edad:=inicio+60*k-a+1;
            assert(edad>=1 and edad<=H,"Edad");
            pred[1,k+1]:=pred[1,k+1]+S0[T+1,edad];pred[2,k+1]:=pred[2,k+1]+S0[k0,edad];
            pred[3,k+1]:=pred[3,k+1]+S5[T+1,edad];pred[4,k+1]:=pred[4,k+1]+S5[k5,edad];
          end for;
        end if;
        if b>a and min(b,a+H)>inicio then
          ultimo:=min(P-1,div(min(b,a+H)-1-inicio,60));
          for k in primero:ultimo loop obs[k+1]:=obs[k+1]+1;end for;
        end if;
      end if;
    end for;
    v[1]:=sum(obs)/(1.0*P);
    for m in 1:4 loop
      v[1+m]:=sum(pred[m,:])/P;
      v[5+m]:=sum(abs(pred[m,k]-obs[k]) for k in 1:P)/P;
      v[9+m]:=sum((pred[m,k]-obs[k])^2 for k in 1:P)/P;
    end for;
  end ocupacion;

  impure function enero
    output String cat[T];
    output Real S[T+1,H];
    output Integer n[T+1];
  protected
    BancoNativo.Registro r[31599];
    Integer tipo[31599];
    Boolean incluir[31];
  algorithm
    (r,tipo,cat):=BancoTipos.leerTipos("January.txt",1,31599,fill("",T));
    incluir:=BancoDuracion.seleccion(r,1);
    (S,n):=curvas(r,tipo,incluir);
  end enero;

  impure function mesOcupacion
    input String archivo;
    input Integer mes;
    input Integer filas;
    input String cat[T];
    input Real S0[T+1,H];
    input Integer n0[T+1];
    output String nueva[T];
  protected
    BancoNativo.Registro r[filas];
    Integer tipo[filas];
    Boolean incluir[31];
    Boolean previo[31];
    Integer np;
    Real S5[T+1,H];
    Integer n5[T+1];
    Real v[13];
    Real tot[13];
    Integer dias;
    String linea;
  algorithm
    (r,tipo,nueva):=BancoTipos.leerTipos(archivo,mes,filas,cat);
    incluir:=BancoDuracion.seleccion(r,mes);
    tot:=fill(0.0,13);dias:=0;
    for d in 1:31 loop
      if incluir[d] then
        (previo,np):=diasPrevios(incluir,d);
        if np==5 then
          (S5,n5):=curvas(r,tipo,previo);
          v:=ocupacion(r,tipo,d,S0,n0,S5,n5);
          linea:=String(mes)+","+String(d);
          for k in 1:13 loop linea:=linea+","+String(v[k],significantDigits=10);end for;
          Modelica.Utilities.Streams.print(linea,"ocupacion_tipos_dias.csv");
          tot:=tot+v;dias:=dias+1;
        end if;
      end if;
    end for;
    assert(dias>0,"Sin dias de examen");
    linea:=String(mes)+","+String(dias);
    for k in 1:13 loop linea:=linea+","+String(tot[k]/dias,significantDigits=10);end for;
    Modelica.Utilities.Streams.print(linea,"ocupacion_tipos.csv");
  end mesOcupacion;

  function perdidas
    input Integer e[A,4,4,2,2];
    input Integer v[A,4,4,2,2];
    input Integer et[A,4,4,2,2];
    input Integer vt[A,4,4,2,2];
    output Real res[14] "exposicion,eventos, cuatro predicciones, cuatro logloss total, cuatro Brier total";
  protected
    Integer ne;
    Integer nv;
    Integer q;
    Integer y;
    Real p0;
    Real p;
  algorithm
    res:=fill(0.0,14);
    res[1]:=sum(et);res[2]:=sum(vt);
    for w in 1:4 loop
      p0:=(sum(v[:,:,w,:,:])+1.0)/(sum(e[:,:,w,:,:])+2.0);
      for a in 1:A loop
        for h in 1:4 loop
          for g in 1:2 loop
            for c in 1:2 loop
              q:=et[a,h,w,g,c];y:=vt[a,h,w,g,c];
              assert(y>=0 and y<=q,"Eventos fuera de exposicion");
              if q>0 then
                for m in 1:4 loop
                  if m==1 then
                    ne:=sum(e[a,h,w,:,:]);nv:=sum(v[a,h,w,:,:]);
                  elseif m==2 then
                    ne:=sum(e[a,h,w,g,:]);nv:=sum(v[a,h,w,g,:]);
                  elseif m==3 then
                    ne:=sum(e[a,h,w,:,c]);nv:=sum(v[a,h,w,:,c]);
                  else
                    ne:=e[a,h,w,g,c];nv:=v[a,h,w,g,c];
                  end if;
                  // Suavizado comun: 120 segundos equivalentes por celda.
                  p:=(nv+120*p0)/(ne+120.0);
                  assert(p>0 and p<1,"Probabilidad fuera de rango");
                  res[2+m]:=res[2+m]+q*p;
                  res[6+m]:=res[6+m]-y*log(p)-(q-y)*log(1-p);
                  res[10+m]:=res[10+m]+y*(1-p)^2+(q-y)*p^2;
                end for;
              end if;
            end for;
          end for;
        end for;
      end for;
    end for;
  end perdidas;

  impure function mesRiesgo
    input String archivo;
    input Integer mes;
    input Integer filas;
    input String cat[T];
    output String nueva[T];
  protected
    BancoNativo.Registro r[filas];
    Integer tipo[filas];
    Boolean incluir[31];
    Boolean examen[31];
    Integer cuenta[A,T];
    Integer e[A,4,4,2,2];
    Integer v[A,4,4,2,2];
    Integer et[A,4,4,2,2];
    Integer vt[A,4,4,2,2];
    Real res[14];
    Real tot[14];
    Integer dias;
    Integer orden;
    String linea;
  algorithm
    (r,tipo,nueva):=BancoTipos.leerTipos(archivo,mes,filas,cat);
    incluir:=BancoDuracion.seleccion(r,mes);
    (cuenta,examen):=BancoTipos.entrenar(r,tipo,incluir);
    e:=fill(0,A,4,4,2,2);v:=fill(0,A,4,4,2,2);
    dias:=0;orden:=0;tot:=fill(0.0,14);
    for d in 1:31 loop
      if examen[d] then
        orden:=orden+1;
        (et,vt):=BancoTipos.medirDia(r,tipo,d,cuenta);
        if orden<=5 then
          e:=e+et;v:=v+vt;
        else
          res:=perdidas(e,v,et,vt);tot:=tot+res;dias:=dias+1;
          linea:=String(mes)+","+String(d);
          for k in 1:14 loop linea:=linea+","+String(res[k],significantDigits=10);end for;
          Modelica.Utilities.Streams.print(linea,"riesgo_dias.csv");
        end if;
      end if;
    end for;
    assert(dias>0 and tot[1]>0 and sum(e)>0,"Sin examen o calibracion");
    linea:=String(mes)+","+String(dias);
    for k in 1:14 loop
      linea:=linea+","+String(if k<=6 then tot[k] else 1000*tot[k]/tot[1],significantDigits=10);
    end for;
    Modelica.Utilities.Streams.print(linea,"riesgo_resumen.csv");
  end mesRiesgo;

  function prueba
    output Boolean ok;
  protected
    Boolean inc[31];
    Boolean prev[31];
    Integer n;
    Integer e[A,4,4,2,2];
    Integer v[A,4,4,2,2];
    Real res[14];
    BancoNativo.Registro r[60];
    Integer tipo[60];
    Real S[T+1,H];
    Integer nt[T+1];
    Real vo[13];
  algorithm
    inc:=fill(true,31);(prev,n):=diasPrevios(inc,7);
    assert(n==5 and prev[2] and prev[6] and not prev[1] and not prev[7],"Control sin anticipacion");
    e:=fill(0,A,4,4,2,2);v:=fill(0,A,4,4,2,2);
    e[1,1,1,1,1]:=10000;e[1,1,1,1,2]:=10000;
    v[1,1,1,1,1]:=100;v[1,1,1,1,2]:=1000;
    res:=perdidas(e,v,e,v);
    assert(res[1]==20000 and res[2]==1100 and res[9]<res[7],"Control afinidad informativa");
    for j in 1:60 loop
      if j<=30 then
        r[j]:=BancoNativo.Registro(3,1,-1,-1,28800,28860,1,0);tipo[j]:=1;
      else
        r[j]:=BancoNativo.Registro(3,1,-1,-1,28920,29040,2,0);tipo[j]:=2;
      end if;
    end for;
    (S,nt):=curvas(r,tipo,inc);
    vo:=ocupacion(r,tipo,3,S,nt,S,nt);
    assert(vo[6]>0 and abs(vo[7])<1e-10 and abs(vo[9])<1e-10,"Control ocupacion por tipo");
    ok:=true;
  end prueba;

  impure function ejecutar
    input Boolean riesgo;
    output Boolean ok;
  protected
    constant Integer meses[4]={1,3,4,5};
    constant Integer filas[4]={31599,38801,32036,39553};
    constant String archivos[4]={"January.txt","March.txt","April.txt","May.txt"};
    constant String cabO="obs,eneroGlobal,eneroTipo,prev5Global,prev5Tipo,MAE_eg,MAE_et,MAE_pg,MAE_pt,MSE_eg,MSE_et,MSE_pg,MSE_pt";
    constant String cabR="exposicion,eventos,p_base,p_cola,p_afinidad,p_ambos,LL_base,LL_cola,LL_afinidad,LL_ambos,Brier_base,Brier_cola,Brier_afinidad,Brier_ambos";
    String cat[T];
    String nueva[T];
    Real S0[T+1,H];
    Integer n0[T+1];
  algorithm
    assert(prueba(),"Control fallido");Modelica.Utilities.Streams.print("PREDICCION_CONTROL_OK");
    if riesgo then
      cat:=fill("",T);
      Modelica.Utilities.Streams.print("mes,dia,"+cabR,"riesgo_dias.csv");
      Modelica.Utilities.Streams.print("mes,dias,"+cabR,"riesgo_resumen.csv");
      for j in 1:4 loop nueva:=mesRiesgo(archivos[j],meses[j],filas[j],cat);cat:=nueva;end for;
      Modelica.Utilities.Streams.close("riesgo_dias.csv");Modelica.Utilities.Streams.close("riesgo_resumen.csv");
    else
      (cat,S0,n0):=enero();
      Modelica.Utilities.Streams.print("mes,dia,"+cabO,"ocupacion_tipos_dias.csv");
      Modelica.Utilities.Streams.print("mes,dias,"+cabO,"ocupacion_tipos.csv");
      // Enero completo solo calibra: no evaluarlo como si fuera futuro.
      for j in 2:4 loop nueva:=mesOcupacion(archivos[j],meses[j],filas[j],cat,S0,n0);cat:=nueva;end for;
      Modelica.Utilities.Streams.close("ocupacion_tipos_dias.csv");Modelica.Utilities.Streams.close("ocupacion_tipos.csv");
    end if;
    ok:=true;Modelica.Utilities.Streams.print("PREDICCION_NATIVA_OK");
  end ejecutar;

  model OcupacionTipos
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ejecutar(false);assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end OcupacionTipos;

  model RiesgoInicio
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ejecutar(true);assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end RiesgoInicio;
  annotation(uses(Modelica(version="4.0.0")));
end BancoPrediccion;
