within;
package BancoIntegrado
  constant Integer T=BancoTipos.T;
  constant Integer ini=25200;
  constant Integer fin=43200;
  constant Integer L=fin-ini;
  constant Integer Bins=10;
  constant Integer P=240;
  constant Integer comienzo=28800;

  impure function leer
    input String archivo;
    input Integer mes;
    input Integer filas;
    input String cat[T];
    output BancoNativo.Registro r[filas];
    output Integer tipo[filas];
    output String nueva[T];
    output Integer proxy[filas] "Fin VRU estimado: entrada + duracion";
    output Integer salida[filas] "Fin VRU registrado, -1 ausente";
    output Integer destino[filas] "Primera entrada a cola o inicio directo";
  protected
    String lineas[:]=Modelica.Utilities.Streams.readFile(archivo);
    String c[19];
    Integer a;
    Integer b;
    Integer d;
  algorithm
    (r,tipo,nueva):=BancoTipos.leerTipos(archivo,mes,filas,cat);
    assert(size(lineas,1)==filas+1,"Alineacion VRU");
    for j in 1:filas loop
      c:=BancoNativo.campos(lineas[j+1]);
      a:=BancoNativo.hora(c[8]);b:=BancoNativo.hora(c[9]);d:=BancoNativo.entero(c[10]);
      proxy[j]:=if a>0 and d>=0 then a+d else -1;
      salida[j]:=if b>0 then (if b<a then b+86400 else b) else -1;
      destino[j]:=if r[j].qi>=0 then r[j].qi else if r[j].resultado==1 then r[j].si else -1;
    end for;
  end leer;

  function tiempos
    input BancoNativo.Registro r[:];
    input Integer proxy[size(r,1)];
    input Integer salida[size(r,1)];
    input Integer destino[size(r,1)];
    input Boolean incluir[31];
    output Real res[2,11] "total, proxyValido, salidaValida, errorMedio, absMedio, dentro2,10,60, salidaAbsMedio, salidaDentro2, sinProxy";
  protected
    Integer g;
    Integer e;
  algorithm
    res:=fill(0.0,2,11);
    for j in 1:size(r,1) loop
      if incluir[r[j].dia] and r[j].resultado<>0 and destino[j]>=comienzo and destino[j]<fin then
        g:=if r[j].qi>=0 and r[j].qf>r[j].qi then 1 else 2;
        res[g,1]:=res[g,1]+1;
        if proxy[j]>=0 then
          e:=proxy[j]-destino[j];res[g,2]:=res[g,2]+1;
          res[g,4]:=res[g,4]+e;res[g,5]:=res[g,5]+abs(e);
          if abs(e)<=2 then res[g,6]:=res[g,6]+1;end if;
          if abs(e)<=10 then res[g,7]:=res[g,7]+1;end if;
          if abs(e)<=60 then res[g,8]:=res[g,8]+1;end if;
        else
          res[g,11]:=res[g,11]+1;
        end if;
        if salida[j]>=0 then
          e:=salida[j]-destino[j];res[g,3]:=res[g,3]+1;
          res[g,9]:=res[g,9]+abs(e);
          if abs(e)<=2 then res[g,10]:=res[g,10]+1;end if;
        end if;
      end if;
    end for;
    for g in 1:2 loop
      assert(res[g,1]==res[g,2]+res[g,11],"Balance de registros");
      if res[g,2]>0 then
        for k in 4:8 loop res[g,k]:=res[g,k]/res[g,2];end for;
      else
        for k in 4:8 loop res[g,k]:=-1;end for;
      end if;
      if res[g,3]>0 then
        res[g,9]:=res[g,9]/res[g,3];res[g,10]:=res[g,10]/res[g,3];
      else
        res[g,9]:=-1;res[g,10]:=-1;
      end if;
    end for;
  end tiempos;

  impure function diario
    input BancoNativo.Registro r[:];
    input Integer tipo[size(r,1)];
    input Integer proxy[size(r,1)];
    input Integer destino[size(r,1)];
    input Integer dia;
    output Integer entrada[T,L];
    output Integer oracle[T,L];
    output Integer Q[L];
    output Integer B[L];
    output Real cap[Bins];
    output Integer n[T+1];
    output Real dur[T+1];
    output Integer abandonos;
    output Integer exposicion;
    output Integer faltan;
  protected
    Integer qD[L+1];
    Integer bD[L+1];
    Integer x;
    Integer y;
    Integer a;
    Integer z;
    Integer k;
    Integer q;
    Integer b;
  algorithm
    entrada:=fill(0,T,L);oracle:=fill(0,T,L);qD:=fill(0,L+1);bD:=fill(0,L+1);
    n:=fill(0,T+1);dur:=fill(0.0,T+1);cap:=fill(0.0,Bins);
    abandonos:=0;exposicion:=0;faltan:=0;
    for j in 1:size(r,1) loop
      if r[j].dia==dia and r[j].resultado<>0 then
        k:=tipo[j];
        if destino[j]>=0 and proxy[j]>=0 then
          if proxy[j]>=ini and proxy[j]<fin then entrada[k,proxy[j]-ini+1]:=entrada[k,proxy[j]-ini+1]+1;end if;
          if destino[j]>=ini and destino[j]<fin then oracle[k,destino[j]-ini+1]:=oracle[k,destino[j]-ini+1]+1;end if;
        elseif destino[j]>=ini and destino[j]<fin then faltan:=faltan+1;
        end if;
        a:=r[j].qi;z:=r[j].qf;
        if a>=0 and z>a then
          x:=max(a,ini);y:=min(z,fin);
          if y>x then qD[x-ini+1]:=qD[x-ini+1]+1;qD[y-ini+1]:=qD[y-ini+1]-1;end if;
          if r[j].resultado==2 and z>=ini and z<fin then abandonos:=abandonos+1;end if;
        end if;
        if r[j].resultado==1 and r[j].si>=0 then
          a:=r[j].si;z:=r[j].sf;
          x:=max(a,ini);y:=min(z,fin);
          if y>x then bD[x-ini+1]:=bD[x-ini+1]+1;bD[y-ini+1]:=bD[y-ini+1]-1;end if;
          if a>=ini and a<fin then
            n[k]:=n[k]+1;n[T+1]:=n[T+1]+1;
            dur[k]:=dur[k]+z-a;dur[T+1]:=dur[T+1]+z-a;
          end if;
        end if;
      end if;
    end for;
    q:=0;b:=0;
    for i in 1:L loop
      q:=q+qD[i];b:=b+bD[i];assert(q>=0 and b>=0,"Stock observado negativo");
      Q[i]:=q;B[i]:=b;exposicion:=exposicion+q;
      k:=div(i-1,1800)+1;cap[k]:=max(cap[k],b);
    end for;
    assert(q+qD[L+1]==0 and b+bD[L+1]==0,"Balance observado");
    assert(sum(n[1:T])==n[T+1],"Balance tipos");
  annotation(Inline=false);
  end diario;

  impure function simular
    input Integer entrada[T,:];
    input Real cap[Bins];
    input Real media[T];
    input Real abandono;
    input Integer warm=comienzo-ini;
    output Real Q[P];
    output Real B[P];
    output Real salidas[3] "inicios, fin de servicio, abandonos en 7-12";
  protected
    Real q[T];
    Real b[T];
    Real dq;
    Real db;
    Real inicios;
    Real f;
    Real disponibles;
    Real total;
    Real acum;
    Integer p;
  algorithm
    q:=fill(0.0,T);b:=fill(0.0,T);salidas:=fill(0.0,3);
    Q:=fill(0.0,P);B:=fill(0.0,P);acum:=0;
    for i in 1:size(entrada,2) loop
      for k in 1:T loop
        db:=min(b[k],b[k]/max(1.0,media[k]));
        dq:=min(q[k],max(0.0,abandono)*q[k]);
        b[k]:=b[k]-db;q[k]:=q[k]-dq+entrada[k,i];
        salidas[2]:=salidas[2]+db;salidas[3]:=salidas[3]+dq;
        acum:=acum+entrada[k,i];
      end for;
      total:=sum(q);disponibles:=max(0.0,cap[div(i-1,1800)+1]-sum(b));
      inicios:=min(total,disponibles);
      if total>0 then
        for k in 1:T loop
          f:=inicios*q[k]/total;q[k]:=q[k]-f;b[k]:=b[k]+f;
        end for;
      end if;
      salidas[1]:=salidas[1]+inicios;
      assert(abs(acum-sum(q)-sum(b)-salidas[2]-salidas[3])<1e-6*(1+acum),"Balance integrado");
      if i>=warm+1 and mod(i-1-warm,60)==0 then
        p:=div(i-1-warm,60)+1;assert(p<=P,"Muestreo fuera de rango");Q[p]:=sum(q);B[p]:=sum(b);
      end if;
    end for;
  annotation(Inline=false);
  end simular;

  impure function prueba
    output Boolean ok;
  protected
    Integer e[T,121];
    Real Q[P];
    Real B[P];
    Real s[3];
  algorithm
    e:=fill(0,T,121);e[1,1]:=3;
    (Q,B,s):=simular(e,fill(2.0,Bins),fill(60.0,T),0,0);
    assert(abs(Q[1]-1)<1e-10 and abs(B[1]-2)<1e-10,"Control de transferencia cola servicio");
    assert(s[1]>2 and s[1]<=3.0000001 and abs(s[3])<1e-10,"Control de salida");
    (Q,B,s):=simular(e,fill(0.0,Bins),fill(60.0,T),0,0);
    assert(Q[1]==3 and Q[3]==3 and sum(B)==0,"Control sin capacidad");
    ok:=true;
  annotation(Inline=false);
  end prueba;

  impure function mesBanco
    input String archivo;
    input Integer mes;
    input Integer filas;
    input String cat[T];
    input Boolean integrado;
    output String nueva[T];
  protected
    BancoNativo.Registro r[filas];
    Integer tipo[filas];
    Integer proxy[filas];
    Integer salida[filas];
    Integer destino[filas];
    Boolean incluir[31];
    Boolean previo[31];
    Integer np;
    Real tr[2,11];
    Integer ent[T,L];
    Integer ora[T,L];
    Integer qo[L];
    Integer bo[L];
    Real cap[Bins];
    Integer ns[T+1];
    Real ds[T+1];
    Integer ab;
    Integer expQ;
    Integer falta;
    Real cap5[Bins];
    Integer n5[T+1];
    Real d5[T+1];
    Integer ab5;
    Integer exp5;
    Real tasa;
    Real global[T];
    Real mezcla[T];
    Real Qref[P];
    Real Bref[P];
    Real Qpred[4,P];
    Real Bpred[4,P];
    Real outs[3];
    Real Q[P];
    Real B[P];
    Real met[26] "obsQ,obsB, 4 MAE Q, 4 MAE B, 4 MSE Q, proxy/oracle/faltan, obs abandono, cap media, inicios obs y 3 pred, 3 abandonos pred";
    Real tot[26];
    Integer dias;
    String linea;
  algorithm
    Modelica.Utilities.Streams.print("INTEGRADO_MES "+String(mes));
    (r,tipo,nueva,proxy,salida,destino):=leer(archivo,mes,filas,cat);
    incluir:=BancoDuracion.seleccion(r,mes);
    if not integrado then
      tr:=tiempos(r,proxy,salida,destino,incluir);
      for g in 1:2 loop
        linea:=String(mes)+","+String(g);
        for k in 1:11 loop linea:=linea+","+String(tr[g,k],significantDigits=10);end for;
        Modelica.Utilities.Streams.print(linea,"reloj_vru.csv");
      end for;
    else
      tot:=fill(0.0,26);dias:=0;
      for d in 1:31 loop
        if incluir[d] then
          (previo,np):=BancoPrediccion.diasPrevios(incluir,d);
          if np==5 then
            cap5:=fill(0.0,Bins);n5:=fill(0,T+1);d5:=fill(0.0,T+1);ab5:=0;exp5:=0;
            Qref:=fill(0.0,P);Bref:=fill(0.0,P);
            for p in 1:31 loop
              if previo[p] then
                (ent,ora,qo,bo,cap,ns,ds,ab,expQ,falta):=diario(r,tipo,proxy,destino,p);
                cap5:=cap5+cap/5.0;n5:=n5+ns;d5:=d5+ds;ab5:=ab5+ab;exp5:=exp5+expQ;
                for k in 1:P loop
                  Qref[k]:=Qref[k]+qo[3601+60*(k-1)]/5.0;
                  Bref[k]:=Bref[k]+bo[3601+60*(k-1)]/5.0;
                end for;
              end if;
            end for;
            assert(n5[T+1]>0,"Sin duraciones previas");
            tasa:=if exp5>0 then ab5/(1.0*exp5) else 0;
            global:=fill(max(1.0,d5[T+1]/n5[T+1]),T);
            for k in 1:T loop mezcla[k]:=if n5[k]>=30 then max(1.0,d5[k]/n5[k]) else global[k];end for;
            (ent,ora,qo,bo,cap,ns,ds,ab,expQ,falta):=diario(r,tipo,proxy,destino,d);
            (Q,B,outs):=simular(ent,cap5,global,tasa);Qpred[1,:]:=Q;Bpred[1,:]:=B;met[21]:=outs[1];met[24]:=outs[3];
            (Q,B,outs):=simular(ent,cap5,mezcla,tasa);Qpred[2,:]:=Q;Bpred[2,:]:=B;met[22]:=outs[1];met[25]:=outs[3];
            (Q,B,outs):=simular(ora,cap5,global,tasa);Qpred[3,:]:=Q;Bpred[3,:]:=B;met[23]:=outs[1];met[26]:=outs[3];
            Qpred[4,:]:=Qref;Bpred[4,:]:=Bref;
            met[1]:=sum(qo[3601:60:L])/(1.0*P);met[2]:=sum(bo[3601:60:L])/(1.0*P);
            for k in 1:4 loop
              met[2+k]:=sum(abs(Qpred[k,i]-qo[3601+60*(i-1)]) for i in 1:P)/P;
              met[6+k]:=sum(abs(Bpred[k,i]-bo[3601+60*(i-1)]) for i in 1:P)/P;
              met[10+k]:=sum((Qpred[k,i]-qo[3601+60*(i-1)])^2 for i in 1:P)/P;
            end for;
            met[15]:=sum(ent);met[16]:=sum(ora);met[17]:=falta;met[18]:=ab;met[19]:=sum(cap5)/Bins;met[20]:=ns[T+1];
            linea:=String(mes)+","+String(d);
            for k in 1:26 loop linea:=linea+","+String(met[k],significantDigits=10);end for;
            Modelica.Utilities.Streams.print(linea,"integrado_dias.csv");
            tot:=tot+met;dias:=dias+1;
          end if;
        end if;
      end for;
      assert(dias>0,"Sin examen");
      linea:=String(mes)+","+String(dias);
      for k in 1:26 loop linea:=linea+","+String(tot[k]/dias,significantDigits=10);end for;
      Modelica.Utilities.Streams.print(linea,"integrado_resumen.csv");
    end if;
  end mesBanco;

  impure function ejecutar
    input Boolean integrado;
    output Boolean ok;
  protected
    constant Integer meses[4]={1,3,4,5};
    constant Integer filas[4]={31599,38801,32036,39553};
    constant String archivos[4]={"January.txt","March.txt","April.txt","May.txt"};
    String cat[T];
    String nueva[T];
    constant String cab="obsQ,obsB,MAEQ_global,MAEQ_tipo,MAEQ_oracle,MAEQ_perfil,MAEB_global,MAEB_tipo,MAEB_oracle,MAEB_perfil,MSEQ_global,MSEQ_tipo,MSEQ_oracle,MSEQ_perfil,entradas_proxy,entradas_reconstruidas,faltan_proxy,abandonos_obs,cap_proxy_media,inicios_obs,inicios_global,inicios_tipo,inicios_oracle,aband_global,aband_tipo,aband_oracle";
  algorithm
    assert(prueba(),"Control fallido");Modelica.Utilities.Streams.print("INTEGRADO_CONTROL_OK");
    cat:=fill("",T);
    if integrado then
      Modelica.Utilities.Streams.print("mes,dia,"+cab,"integrado_dias.csv");Modelica.Utilities.Streams.print("mes,dias,"+cab,"integrado_resumen.csv");
    else
      Modelica.Utilities.Streams.print("mes,grupo,total,proxyValido,salidaValida,errorMedio_s,absMedio_s,dentro2,dentro10,dentro60,salidaAbsMedio_s,salidaDentro2,sinProxy","reloj_vru.csv");
    end if;
    for j in 1:4 loop nueva:=mesBanco(archivos[j],meses[j],filas[j],cat,integrado);cat:=nueva;end for;
    if integrado then
      Modelica.Utilities.Streams.close("integrado_dias.csv");Modelica.Utilities.Streams.close("integrado_resumen.csv");
    else
      Modelica.Utilities.Streams.close("reloj_vru.csv");
    end if;
    ok:=true;Modelica.Utilities.Streams.print("INTEGRADO_NATIVO_OK");
  end ejecutar;

  model RelojVru
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ejecutar(false);assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end RelojVru;
  model ColaServicio
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ejecutar(true);assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end ColaServicio;
  annotation(uses(Modelica(version="4.0.0")));
end BancoIntegrado;
