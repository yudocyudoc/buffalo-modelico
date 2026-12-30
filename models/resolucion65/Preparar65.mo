within ;
package Preparar65
  import S=Modelica.Utilities.Streams;
  impure function leer
    input String archivo;
    input Integer n;
    output Real dat[n,8];
  protected
    String l[n+2];
    Integer q;
  algorithm
    assert(S.countLines(archivo)==n+2,"filas incorrectas");
    l:=S.readFile(archivo);
    assert(l[1]=="#1" and l[2]=="double datos("+String(n)+",8)","cabecera incorrecta");
    for i in 1:n loop
      q:=1;
      for j in 1:8 loop
        (dat[i,j],q):=Modelica.Utilities.Strings.scanReal(l[i+2],q);
      end for;
    end for;
  end leer;
  function clase
    input Integer grupo;
    input Integer canal;
    output Integer c;
  algorithm
    c:=if canal==1 then (if grupo<=2 then 1 elseif grupo<=4 then 2 else 3) elseif canal==2 then 4 else 5;
  end clase;
  impure function preparar
    input Real dat[:,8];
    input Integer D;
    output Boolean ok;
  protected
    Integer imax=max(1,integer(max(dat[:,4])));
    Integer n=size(dat,1);
    Integer id,d,h,t,rol,c,p;
    Integer ds;
    Real hora[imax];
    Integer fecha[imax], grupo[imax],canal[imax],beb[imax];
    Real importe[imax];
    Real demanda[2*D,1440,5];
    Real plantilla[2*D,96,2];
    Real perdidas[2*D,96,3] "no forma, abandono, sin mesa";
    Real obs[2*D,11] "compras,salon,sin mesa,no forma,abandona,ocupacion min,limpieza min,muestras,espera sum,ventas,grandes salon";
    Real hist[5],sBeb[5],sPrecio[5],histGrupo[3];
    Real pesos[5],pesosMesa[3],promBeb[4],promPrecio[4];
    Real tot[11];
    Real estancia,limpieza,espera,den;
    Real row[18];
    Integer resoluciones[4]={900,300,60,30};
    Integer dt,intervalos,h15,a,b,diaObjetivo;
    Real cantidad[5],perdida[5],sumaDia[5],referencia[5];
    Real oportunidades, oportunidades24;
    Real tasas[8];
    Integer cols[8]={1,2,3,4,5,6,7,10};
    String archivo;
    String linea;
    Integer cats[4]={1,2,4,5};
  algorithm
    hora:=fill(-1.0,imax); fecha:=fill(0,imax); grupo:=fecha; canal:=fecha; beb:=fecha; importe:=fill(0.0,imax);
    demanda:=fill(0.0,2*D,1440,5); plantilla:=fill(0.0,2*D,96,2); perdidas:=fill(0.0,2*D,96,3);
    hist:=fill(0.0,5); sBeb:=hist; sPrecio:=hist; histGrupo:=fill(0.0,3); obs:=fill(0.0,2*D,11);
    for i in 1:n loop
      d:=integer(dat[i,2]); t:=integer(dat[i,3]); id:=integer(dat[i,4]);
      assert(d>=1 and d<=2*D,"fuera de ventana");
      if dat[i,1]==1 then
        if hora[id]<0 then hora[id]:=t; fecha[id]:=d; else hora[id]:=min(hora[id],t); end if;
        importe[id]:=importe[id]+dat[i,5]*dat[i,6];
      elseif dat[i,1]==2 then
        grupo[id]:=integer(dat[i,5]); canal[id]:=integer(dat[i,6]);
      elseif dat[i,1]==3 then
        beb[id]:=beb[id]+1;
      elseif dat[i,1]==4 and t>=25200 and t<72000 then
        obs[d,6]:=obs[d,6]+5*dat[i,6]; obs[d,7]:=obs[d,7]+5*dat[i,8];
      elseif dat[i,1]==5 and t>=25200 and t<72000 then
        h:=1+integer(floor(t/900));
        perdidas[d,h,:]:=perdidas[d,h,:]+dat[i,4:6];
        obs[d,3]:=obs[d,3]+dat[i,6]; obs[d,4]:=obs[d,4]+dat[i,4]; obs[d,5]:=obs[d,5]+dat[i,5];
      elseif dat[i,1]==6 then
        rol:=integer(dat[i,5]);
        if rol==1 or rol==2 then
          for j in 1:96 loop
            // Fraccion de intervalo cubierta por el turno, no presencia efectiva demostrada.
            plantilla[d,j,rol]:=plantilla[d,j,rol]+max(0,min(id,j*900)-max(t,(j-1)*900))/900;
          end for;
        end if;
      elseif dat[i,1]==7 and dat[i,5]==1 and dat[i,6]>=0 and t>=25200 and t<72000 then
        obs[d,8]:=obs[d,8]+1; obs[d,9]:=obs[d,9]+dat[i,6];
      end if;
    end for;
    for i in 1:imax loop
      d:=fecha[i]; t:=integer(hora[i]);
      if d>=1 and d<=2*D and t>=25200 and t<72000 and canal[i]>0 then
        h:=1+integer(floor(t/60)); c:=clase(grupo[i],canal[i]);
        demanda[d,h,c]:=demanda[d,h,c]+1;
        obs[d,1]:=obs[d,1]+1; obs[d,10]:=obs[d,10]+importe[i];
        if canal[i]==1 then
          obs[d,2]:=obs[d,2]+1;
          if grupo[i]>=3 then obs[d,11]:=obs[d,11]+1; end if;
        end if;
        if d<=D then
          hist[c]:=hist[c]+1; sBeb[c]:=sBeb[c]+beb[i]; sPrecio[c]:=sPrecio[c]+importe[i];
          if canal[i]<>3 then
            c:=if grupo[i]<=2 then 1 elseif grupo[i]<=4 then 2 else 3;
            histGrupo[c]:=histGrupo[c]+1;
          end if;
        end if;
      end if;
    end for;
    assert(sum(hist)>0 and sum(obs[1:D,2])>0,"faltan registros de ajuste");
    // Mezcla de no compradores no se conoce: proxy de todos los grupos presenciales que compraron.
    // No derivarla solo de los que tuvieron mesa. Pseudocuenta evita excluir grandes en Hospital.
    pesosMesa:=(histGrupo+fill(1.0,3))/(sum(histGrupo)+3);
    pesos:=hist; pesos[5]:=0; pesos:=pesos/max(1,sum(pesos));
    for j in 1:4 loop
      c:=cats[j];
      promBeb[j]:=max(0.25,if hist[c]>0 then sBeb[c]/hist[c] else sum(sBeb)/sum(hist));
      promPrecio[j]:=if hist[c]>0 then sPrecio[c]/hist[c] else sum(sPrecio)/sum(hist);
    end for;
    den:=sum(obs[1:D,2]);
    espera:=sum(obs[1:D,9])/max(1,sum(obs[1:D,8]));
    estancia:=max(600,60*(sum(obs[1:D,6])/den-espera));
    limpieza:=max(30,60*sum(obs[1:D,7])/den);
    // La hora de POS solo tiene minutos, y representa el registro de compra,
    // no la llegada. Conteo de perdidas esta agrupado en intervalos de 900 s.
    // Distribuir uniformemente lo desconocido, NO inventar instantes.
    oportunidades24:=sum(obs[1:D,1])+sum(obs[1:D,3:5]);
    assert(oportunidades24>0,"Falta exposicion de ajuste");
    for z in 1:8 loop
      tasas[z]:=sum(obs[1:D,cols[z]])/oportunidades24;
    end for;
    for i in 1:D loop
      diaObjetivo:=D+i;
      oportunidades:=obs[diaObjetivo,1]+sum(obs[diaObjetivo,3:5]);
      for modo in 1:2 loop
        archivo:=if modo==1 then "observado25.dat" else "regla_conversion.dat";
        linea:=String(i);
        for z in 1:8 loop
          linea:=linea+" "+String(if modo==1 then obs[diaObjetivo,cols[z]] else oportunidades*tasas[z],significantDigits=12);
        end for;
        S.print(linea,archivo);
      end for;
    end for;
    S.close("observado25.dat"); S.close("regla_conversion.dat");
    for modo in 1:4 loop
      dt:=resoluciones[modo];
      intervalos:=div(86400,dt);
      archivo:="entradas_"+String(dt)+".txt";
      S.print("#1",archivo);
      S.print("double entradas("+String(D*intervalos+1)+",18)",archivo);
      for i in 1:D loop
        diaObjetivo:=D+i;
        sumaDia:=fill(0.0,5);
        for j in 1:intervalos loop
          h15:=1+div((j-1)*dt,900);
          a:=1+div((j-1)*dt,60);
          b:=1+div(j*dt-1,60);
          // los intervalos son divisores o multiplos enteros de 60 s.
          if dt>=60 then
            for z in 1:5 loop cantidad[z]:=sum(demanda[diaObjetivo,a:b,z]); end for;
          else
            cantidad:=demanda[diaObjetivo,a,:]*dt/60;
          end if;
          perdida:=(perdidas[diaObjetivo,h15,1]+perdidas[diaObjetivo,h15,2])*pesos;
          for z in 1:3 loop perdida[z]:=perdida[z]+perdidas[diaObjetivo,h15,3]*pesosMesa[z]; end for;
          cantidad:=cantidad+perdida*dt/900;
          sumaDia:=sumaDia+cantidad;
          row[1]:=((i-1)*intervalos+j-1)*dt;
          row[2:6]:=cantidad/dt;
          // Congelar capacidad a los mismos intervalos de 15 min del cuaderno 64.
          row[7:8]:=plantilla[diaObjetivo,h15,:];
          row[9]:=estancia; row[10]:=limpieza; row[11:14]:=promBeb; row[15:18]:=promPrecio;
          linea:=String(row[1],significantDigits=12);
          for z in 2:18 loop linea:=linea+" "+String(row[z],significantDigits=12); end for;
          S.print(linea,archivo);
        end for;
        referencia:=fill(0.0,5);
        for z in 1:5 loop
          referencia[z]:=sum(demanda[diaObjetivo,:,z])+(sum(perdidas[diaObjetivo,:,1])+sum(perdidas[diaObjetivo,:,2]))*pesos[z];
          if z<=3 then referencia[z]:=referencia[z]+sum(perdidas[diaObjetivo,:,3])*pesosMesa[z]; end if;
        end for;
        assert(max(abs(sumaDia-referencia))<1e-6,"Cambio en cantidad diaria por cohorte");
        assert(abs(sum(sumaDia)-obs[diaObjetivo,1]-sum(obs[diaObjetivo,3:5]))<1e-6,"Cambio en oportunidades");
      end for;
      row[1]:=D*86400; row[2:8]:=fill(0.0,7);
      linea:=String(row[1],significantDigits=12);
      for z in 2:18 loop linea:=linea+" "+String(row[z],significantDigits=12); end for;
      S.print(linea,archivo); S.close(archivo);
      S.print("MASA65_OK "+String(dt));
    end for;
    ok:=true;
    S.print("PREPARACION_DS_OK");
  end preparar;
  model Preparacion
    parameter Integer n=1 annotation(Evaluate=false);
    parameter Integer D=31;
    Boolean ok(fixed=true);
  algorithm
    when initial() then
      ok:=preparar(leer("registros.txt",n),D);
    end when;
  end Preparacion;
end Preparar65;
