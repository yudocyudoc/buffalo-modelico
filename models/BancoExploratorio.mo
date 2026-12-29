within;
package BancoExploratorio
  constant Integer ini=25200;
  constant Integer fin=43200;
  constant Integer W=3600;
  constant Integer P=240;
  constant Integer N=9;
  constant Real factores[3]={0.70,0.85,1.0};
  constant Real demoras[3]={1.0,30.0,90.0};

  function factor
    input Integer k;
    output Real f;
  algorithm
    f:=factores[div(k-1,3)+1];
  end factor;

  function demora
    input Integer k;
    output Real t;
  algorithm
    t:=demoras[mod(k-1,3)+1];
  end demora;

  impure function leer
    input String archivo;
    input Integer mm;
    input Integer filas;
    output BancoNativo.Registro r[filas];
    output Integer proxy[filas];
    output Integer destino[filas];
  protected
    String lineas[:]=Modelica.Utilities.Streams.readFile(archivo);
    String c[19];
    Integer nf;
    Integer qi;
    Integer si;
    Integer ag;
    Integer ph;
    Integer a;
    Integer d;
  algorithm
    (r,nf,qi,si,ag,ph):=BancoNativo.leer(archivo,mm,filas);
    assert(nf==filas and size(lineas,1)==filas+1,"Alineacion");
    for j in 1:filas loop
      c:=BancoNativo.campos(lineas[j+1]);
      a:=BancoNativo.hora(c[8]);d:=BancoNativo.entero(c[10]);
      proxy[j]:=if a>0 and d>=0 then a+d else -1;
      destino[j]:=if r[j].qi>=0 then r[j].qi else if r[j].resultado==1 then r[j].si else -1;
    end for;
  end leer;

  impure function dia
    input BancoNativo.Registro r[:];
    input Integer proxy[size(r,1)];
    input Integer destino[size(r,1)];
    input Integer d;
    input Integer segundos;
    output Integer E[segundos];
    output Integer Q[segundos];
    output Integer B[segundos];
    output Real cap[10];
    output Integer ab;
    output Integer expo;
    output Integer serv;
    output Real dur;
  algorithm
    (Q,B,cap,ab,expo,serv):=BancoResiduos.diario(r,d,segundos);
    E:=fill(0,segundos);dur:=0;
    for i in 1:size(r,1) loop
      if r[i].dia==d and r[i].resultado<>0 then
        if destino[i]>=0 and proxy[i]>=ini and proxy[i]<fin then
          E[proxy[i]-ini+1]:=E[proxy[i]-ini+1]+1;
        end if;
        if r[i].resultado==1 and r[i].si>=ini and r[i].si<fin then
          dur:=dur+r[i].sf-r[i].si;
        end if;
      end if;
    end for;
  annotation(Inline=false);
  end dia;

  function simular
    input Integer E[:];
    input Integer Qobs[size(E,1)];
    input Integer Bobs[size(E,1)];
    input Real K[:];
    input Real media;
    input Real tasa;
    input Real f;
    input Real tau;
    input Real extra=0;
    input Integer warm=W;
    input Integer bloque=1800;
    output Real v[8] "Q media, B media, MAEQ, MAEB, abandonos, inicios, completados, exposicion";
  protected
    Real q;
    Real b;
    Real dq;
    Real db;
    Real s;
    Real acum;
    Integer n;
    Integer h;
  algorithm
    assert(size(E,1)==size(K,1)*bloque and f>0 and tau>=1 and extra>=0,"Dimensiones o parametros");
    q:=0;b:=0;n:=0;acum:=0;v:=fill(0.0,8);
    for i in 1:size(E,1) loop
      h:=div(i-1,bloque)+1;
      db:=min(b,b/max(1.0,media));dq:=min(q,max(0.0,tasa)*q);
      b:=b-db;q:=q-dq+E[i];
      s:=min(q,min(max(0.0,f*K[h]+extra-b),q/tau));
      q:=q-s;b:=b+s;
      v[5]:=v[5]+dq;v[6]:=v[6]+s;v[7]:=v[7]+db;v[8]:=v[8]+q;
      acum:=acum+E[i];
      assert(q>=-1e-9 and b>=-1e-9 and abs(acum-q-b-v[5]-v[7])<1e-6*(1+acum),"Balance exploratorio");
      if i>=warm+1 and mod(i-1-warm,60)==0 then
        n:=n+1;v[1]:=v[1]+q;v[2]:=v[2]+b;
        v[3]:=v[3]+abs(q-Qobs[i]);v[4]:=v[4]+abs(b-Bobs[i]);
      end if;
    end for;
    assert(n>0,"Sin muestras");
    for k in 1:4 loop v[k]:=v[k]/n;end for;
  annotation(Inline=false);
  end simular;

  function frontera
    input Real error[:,3];
    output Boolean ret[size(error,1)];
  protected
    Boolean domina;
    Boolean estricto;
  algorithm
    ret:=fill(true,size(error,1));
    for i in 1:size(error,1) loop
      for j in 1:size(error,1) loop
        if i<>j then
          domina:=true;estricto:=false;
          for k in 1:3 loop
            if error[j,k]>error[i,k]+1e-8 then domina:=false;end if;
            if error[j,k]<error[i,k]-1e-8 then estricto:=true;end if;
          end for;
          if domina and estricto then ret[i]:=false;end if;
        end if;
      end for;
    end for;
  end frontera;

  function prueba
    output Boolean ok;
  protected
    Real a[8];
    Real b[8];
    Real c[8];
    Boolean r[3];
  algorithm
    a:=simular({3,0,0,0},{0,0,0,0},{0,0,0,0},{2.0},60,0,1,1,0,0,4);
    b:=simular({3,0,0,0},{0,0,0,0},{0,0,0,0},{2.0},60,0,1,1,1,0,4);
    c:=simular({3,0,0,0},{0,0,0,0},{0,0,0,0},{2.0},60,0,1,3,0,0,4);
    assert(abs(a[1]-1)<1e-8 and abs(a[2]-2)<1e-8,"Control inicio");
    assert(abs(b[1])<1e-8 and abs(b[2]-3)<1e-8,"Control plaza adicional");
    assert(abs(c[1]-2)<1e-8 and abs(c[2]-1)<1e-8,"Control demora");
    r:=frontera([1.0,2.0,3.0;2.0,1.0,3.0;2.0,2.0,4.0]);
    assert(r[1] and r[2] and not r[3],"Control Pareto");
    ok:=true;
  end prueba;

  impure function mes
    input String archivo;
    input Integer mm;
    input Integer filas;
    input Integer segundos;
    input Boolean politica;
    input String out;
    output Integer dias;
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
    Real err[N,3];
    Boolean ret[N];
    Real v[8];
    Real a[8];
    Real b[8];
    Real c[8];
    Real qref[P];
    Real bref[P];
    Real perfilQ;
    Real perfilB;
    Real obs[4];
    Real bajo[4];
    Real alto[4];
    Real pred[4];
    Real ganA[3];
    Real ganB[3];
    Real ganC[3];
    Real inter[3];
    Real gmin[3,3];
    Real gmax[3,3];
    Real gan[3,3];
    Integer cnt;
    Integer ix;
    Integer nr;
    Integer cubre[4];
    Real total[N,6];
    Real bounds[3,3,2];
    Integer daysGood[3];
    Integer daysBad[3];
    Real meanRet;
    String linea;
  algorithm
    (r,proxy,destino):=leer(archivo,mm,filas);
    inc:=BancoDuracion.seleccion(r,mm);
    dias:=0;cubre:=fill(0,4);total:=fill(0.0,N,6);
    bounds:=fill(0.0,3,3,2);daysGood:=fill(0,3);daysBad:=fill(0,3);meanRet:=0;
    for d in 1:31 loop
      if inc[d] then
        (prev,np):=BancoResiduos.previos(inc,d);
        if np==5 then
          Modelica.Utilities.Streams.print("EXPLORATORIO_DIA "+String(mm)+"/"+String(d));
          cap5:=fill(0.0,10);ab5:=0;exp5:=0;serv5:=0;dur5:=0;
          qref:=fill(0.0,P);bref:=fill(0.0,P);
          for p in 1:31 loop
            if prev[p] then
              (E,Q,B,cap,ab,expo,serv,dur):=dia(r,proxy,destino,p,segundos);
              cap5:=cap5+cap/5.0;ab5:=ab5+ab;exp5:=exp5+expo;serv5:=serv5+serv;dur5:=dur5+dur;
              for k in 1:P loop
                qref[k]:=qref[k]+Q[W+1+60*(k-1)]/5.0;
                bref[k]:=bref[k]+B[W+1+60*(k-1)]/5.0;
              end for;
            end if;
          end for;
          assert(serv5>0,"Sin servicios de ajuste");media:=max(1.0,dur5/serv5);
          tasa:=if exp5>0 then ab5/(1.0*exp5) else 0;
          // Seleccion estrictamente anterior a la mañana de examen.
          err:=fill(0.0,N,3);
          for p in 1:31 loop
            if prev[p] then
              (E,Q,B,cap,ab,expo,serv,dur):=dia(r,proxy,destino,p,segundos);
              for k in 1:N loop
                v:=simular(E,Q,B,cap5,media,tasa,factor(k),demora(k));
                err[k,1]:=err[k,1]+v[3]/5.0;
                err[k,2]:=err[k,2]+v[4]/5.0;
                err[k,3]:=err[k,3]+abs(v[5]-ab)/5.0;
              end for;
            end if;
          end for;
          ret:=frontera(err);nr:=sum((if ret[k] then 1 else 0) for k in 1:N);
          assert(nr>=1,"Frontera vacia");
          meanRet:=meanRet+nr;
          (E,Q,B,cap,ab,expo,serv,dur):=dia(r,proxy,destino,d,segundos);
          ix:=0;
          for j in 1:size(BancoResiduos.ref42,1) loop
            if BancoResiduos.ref42[j,1]==mm and BancoResiduos.ref42[j,2]==d then ix:=j;end if;
          end for;
          assert(ix>0,"Dia no coincide 42");
          assert(BancoResiduos.ref42[ix,3]==ab and BancoResiduos.ref42[ix,6]==serv,"Conteos de 42");
          // k=7: f=1,tau=1 reproduce el brazo global del 42.
          v:=simular(E,Q,B,cap5,media,tasa,1,1);
          assert(abs(v[5]-BancoResiduos.ref42[ix,4])<1e-4 and abs(v[6]-BancoResiduos.ref42[ix,7])<1e-4,"Equivalencia global 42");
          obs:={sum(Q[W+1:60:segundos])/(1.0*P),sum(B[W+1:60:segundos])/(1.0*P),ab,serv};
          perfilQ:=sum(abs(qref[k]-Q[W+1+60*(k-1)]) for k in 1:P)/P;
          perfilB:=sum(abs(bref[k]-B[W+1+60*(k-1)]) for k in 1:P)/P;
          cnt:=0;
          for k in 1:N loop
            v:=simular(E,Q,B,cap5,media,tasa,factor(k),demora(k));
            if not politica then
              linea:=String(mm)+","+String(d)+","+String(k)+","+String(factor(k))+","+String(demora(k))+","+String(if ret[k] then 1 else 0);
              for z in 1:3 loop linea:=linea+","+String(err[k,z],significantDigits=10);end for;
              for z in 1:8 loop linea:=linea+","+String(v[z],significantDigits=10);end for;
              for z in 1:4 loop linea:=linea+","+String(obs[z],significantDigits=10);end for;
              linea:=linea+","+String(perfilQ,significantDigits=10)+","+String(perfilB,significantDigits=10);
              Modelica.Utilities.Streams.print(linea,out+"_dias.csv");
              total[k,:]:=total[k,:]+{if ret[k] then 1.0 else 0.0,v[3],v[4],abs(v[5]-ab),perfilQ,perfilB};
              if ret[k] then
                pred:={v[1],v[2],v[5],v[6]};
                if cnt==0 then bajo:=pred;alto:=pred;
                else
                  for z in 1:4 loop bajo[z]:=min(bajo[z],pred[z]);alto[z]:=max(alto[z],pred[z]);end for;
                end if;
                cnt:=cnt+1;
              end if;
            else
              a:=simular(E,Q,B,cap5,media,tasa,factor(k),demora(k),1);
              b:=simular(E,Q,B,cap5,media,tasa,factor(k),max(1.0,demora(k)/2));
              c:=simular(E,Q,B,cap5,media,tasa,factor(k),max(1.0,demora(k)/2),1);
              // Mejoras: menos Q, menos abandono, mas servicios COMPLETADOS.
              ganA:={v[1]-a[1],v[5]-a[5],a[7]-v[7]};
              ganB:={v[1]-b[1],v[5]-b[5],b[7]-v[7]};
              ganC:={v[1]-c[1],v[5]-c[5],c[7]-v[7]};
              inter:=ganC-ganA-ganB;
              gan[1,:]:=ganA;gan[2,:]:=ganB;gan[3,:]:=ganC;
              if cnt==0 then gmin:=gan;gmax:=gan;
              else
                for x in 1:3 loop
                  for y in 1:3 loop gmin[x,y]:=min(gmin[x,y],gan[x,y]);gmax[x,y]:=max(gmax[x,y],gan[x,y]);end for;
                end for;
              end if;
              cnt:=cnt+1;
              linea:=String(mm)+","+String(d)+","+String(k)+","+String(factor(k))+","+String(demora(k))+","+String(if ret[k] then 1 else 0);
              for x in 1:3 loop
                for y in 1:3 loop linea:=linea+","+String(gan[x,y],significantDigits=10);end for;
              end for;
              for y in 1:3 loop linea:=linea+","+String(inter[y],significantDigits=10);end for;
              Modelica.Utilities.Streams.print(linea,out+"_dias.csv");
            end if;
          end for;
          assert(cnt==(if politica then N else nr),"Cobertura candidatos");
          if not politica then
            for z in 1:4 loop if obs[z]>=bajo[z]-1e-8 and obs[z]<=alto[z]+1e-8 then cubre[z]:=cubre[z]+1;end if;end for;
            linea:=String(mm)+","+String(d)+","+String(nr);
            for z in 1:4 loop linea:=linea+","+String(obs[z],significantDigits=10)+","+String(bajo[z],significantDigits=10)+","+String(alto[z],significantDigits=10);end for;
            Modelica.Utilities.Streams.print(linea,out+"_envolvente.csv");
          else
            for x in 1:3 loop
              for y in 1:3 loop
                bounds[x,y,1]:=bounds[x,y,1]+gmin[x,y];bounds[x,y,2]:=bounds[x,y,2]+gmax[x,y];
              end for;
              if min(gmin[x,:])>=-1e-8 and gmin[x,2]>1e-8 then daysGood[x]:=daysGood[x]+1;end if;
              if min(gmin[x,:])< -1e-8 then daysBad[x]:=daysBad[x]+1;end if;
            end for;
            linea:=String(mm)+","+String(d)+","+String(nr);
            for x in 1:3 loop
              for y in 1:3 loop linea:=linea+","+String(gmin[x,y],significantDigits=10)+","+String(gmax[x,y],significantDigits=10);end for;
            end for;
            Modelica.Utilities.Streams.print(linea,out+"_envolvente.csv");
          end if;
          dias:=dias+1;
        end if;
      end if;
    end for;
    assert(dias>0,"Sin dias");
    if not politica then
      for k in 1:N loop
        linea:=String(mm)+","+String(dias)+","+String(k)+","+String(factor(k))+","+String(demora(k))+","+String(total[k,1]);
        for z in 2:6 loop linea:=linea+","+String(total[k,z]/dias,significantDigits=10);end for;
        Modelica.Utilities.Streams.print(linea,out+"_resumen.csv");
      end for;
      linea:=String(mm)+","+String(dias)+","+String(meanRet/dias,significantDigits=10);
      for z in 1:4 loop linea:=linea+","+String(cubre[z]);end for;
      Modelica.Utilities.Streams.print(linea,out+"_cobertura.csv");
    else
      for x in 1:3 loop
        linea:=String(mm)+","+String(dias)+","+String(x)+","+String(meanRet/dias,significantDigits=10)+","+String(daysGood[x])+","+String(daysBad[x]);
        for y in 1:3 loop
          for z in 1:2 loop linea:=linea+","+String(if y==1 then bounds[x,y,z]/dias else bounds[x,y,z],significantDigits=10);end for;
        end for;
        Modelica.Utilities.Streams.print(linea,out+"_resumen.csv");
      end for;
    end if;
  annotation(Inline=false);
  end mes;

  impure function ejecutar
    input Boolean politica;
    output Boolean ok;
  protected
    constant Integer meses[4]={1,3,4,5};
    constant Integer filas[4]={31599,38801,32036,39553};
    constant String archivos[4]={"January.txt","March.txt","April.txt","May.txt"};
    String out;
    Integer n;
    Integer total;
  algorithm
    assert(prueba(),"Control exploratorio");
    Modelica.Utilities.Streams.print("EXPLORATORIO_CONTROL_OK");
    out:=if politica then "politicas" else "ensamble";
    if not politica then
      Modelica.Utilities.Streams.print("mes,dia,candidato,f,tau,retenido,ajuste_MAEQ,ajuste_MAEB,ajuste_MAEaband,Qmedia,Bmedia,MAEQ,MAEB,aband,inicios,completados,expo,Qobs,Bobs,aband_obs,inicios_obs,MAEQ_perfil,MAEB_perfil",out+"_dias.csv");
      Modelica.Utilities.Streams.print("mes,dias,candidato,f,tau,dias_retenido,MAEQ,MAEB,MAEaband,MAEQ_perfil,MAEB_perfil",out+"_resumen.csv");
      Modelica.Utilities.Streams.print("mes,dia,nret,Qobs,Qmin,Qmax,Bobs,Bmin,Bmax,abobs,abmin,abmax,servobs,servmin,servmax",out+"_envolvente.csv");
      Modelica.Utilities.Streams.print("mes,dias,media_retenido,cubre_Q,cubre_B,cubre_ab,cubre_inicios",out+"_cobertura.csv");
    else
      Modelica.Utilities.Streams.print("mes,dia,candidato,f,tau,retenido,A_Q,A_ab,A_fin,B_Q,B_ab,B_fin,C_Q,C_ab,C_fin,inter_Q,inter_ab,inter_fin",out+"_dias.csv");
      Modelica.Utilities.Streams.print("mes,dias,accion,media_retenido,dias_acuerdo_favorable,dias_algun_deterioro,Qmin,Qmax,abmin,abmax,finmin,finmax",out+"_resumen.csv");
      Modelica.Utilities.Streams.print("mes,dia,nret,A_Qmin,A_Qmax,A_abmin,A_abmax,A_finmin,A_finmax,B_Qmin,B_Qmax,B_abmin,B_abmax,B_finmin,B_finmax,C_Qmin,C_Qmax,C_abmin,C_abmax,C_finmin,C_finmax",out+"_envolvente.csv");
    end if;
    total:=0;
    for j in 1:4 loop
      n:=mes(archivos[j],meses[j],filas[j],fin-ini,politica,out);total:=total+n;
    end for;
    assert(total==61,"Cobertura 42");
    Modelica.Utilities.Streams.close(out+"_dias.csv");Modelica.Utilities.Streams.close(out+"_resumen.csv");Modelica.Utilities.Streams.close(out+"_envolvente.csv");
    if not politica then Modelica.Utilities.Streams.close(out+"_cobertura.csv");end if;
    ok:=true;Modelica.Utilities.Streams.print("EXPLORATORIO_NATIVO_OK");
  end ejecutar;

  model Ensamble
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ejecutar(false);assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end Ensamble;
  model Politicas
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ejecutar(true);assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end Politicas;
  annotation(uses(Modelica(version="4.0.0")));
end BancoExploratorio;
