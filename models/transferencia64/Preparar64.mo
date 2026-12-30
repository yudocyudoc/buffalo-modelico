within ;
package Preparar64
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
    input Integer wA;
    input Integer wB;
    output Boolean ok;
  protected
    Integer imax=max(1,integer(max(dat[:,4])));
    Integer n=size(dat,1);
    Integer id,d,h,t,rol,c,p;
    Integer ds;
    Real hora[imax];
    Integer fecha[imax], grupo[imax],canal[imax],beb[imax];
    Real importe[imax];
    Real demanda[2*D,96,5];
    Real plantilla[2*D,96,2];
    Real perdidas[2*D,96,3] "no forma, abandono, sin mesa";
    Real obs[2*D,11] "compras,salon,sin mesa,no forma,abandona,ocupacion min,limpieza min,muestras,espera sum,ventas,grandes salon";
    Real hist[5],sBeb[5],sPrecio[5],histGrupo[3];
    Real pesos[5],pesosMesa[3],promBeb[4],promPrecio[4];
    Real tot[11];
    Real estancia,limpieza,espera,den;
    Real row[18];
    Real perfil[7,96,7];
    Real perfilObs[7,11];
    Integer cuenta[7];
    Integer w,orig;
    String archivo;
    String linea;
    Integer cats[4]={1,2,4,5};
  algorithm
    hora:=fill(-1.0,imax); fecha:=fill(0,imax); grupo:=fecha; canal:=fecha; beb:=fecha; importe:=fill(0.0,imax);
    demanda:=fill(0.0,2*D,96,5); plantilla:=fill(0.0,2*D,96,2); perdidas:=fill(0.0,2*D,96,3);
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
        h:=1+integer(floor(t/900)); c:=clase(grupo[i],canal[i]);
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
    // Reconstruccion de entradas; la estadistica de A usa exclusivamente 2024.
    perfil:=fill(0.0,7,96,7); perfilObs:=fill(0.0,7,11); cuenta:=fill(0,7);
    for i in 1:2*D loop
      for j in 1:96 loop
        demanda[i,j,:]:=demanda[i,j,:]+(perdidas[i,j,1]+perdidas[i,j,2])*pesos;
        for z in 1:3 loop demanda[i,j,z]:=demanda[i,j,z]+perdidas[i,j,3]*pesosMesa[z]; end for;
      end for;
      if i<=D then
        w:=1+mod(wA+i-1,7);
        cuenta[w]:=cuenta[w]+1;
        perfil[w,:,1:5]:=perfil[w,:,1:5]+demanda[i,:,:]/900;
        perfil[w,:,6:7]:=perfil[w,:,6:7]+plantilla[i,:,:];
        perfilObs[w,:]:=perfilObs[w,:]+obs[i,:];
      end if;
    end for;
    for i in 1:7 loop
      assert(cuenta[i]>0,"Falta dia de semana");
      perfil[i,:,:]:=perfil[i,:,:]/cuenta[i];
      perfilObs[i,:]:=perfilObs[i,:]/cuenta[i];
    end for;
    // Ficheros independientes: A no contiene dato alguno de 2025.
    for modo in 0:2 loop
      archivo:=if modo==0 then "ajuste.txt" elseif modo==1 then "A.txt" else "B.txt";
      S.print("#1",archivo);
      S.print("double entradas("+String(D*96+1)+",18)",archivo);
      for i in 1:D loop
        w:=1+mod(wB+i-1,7);
        orig:=if modo==0 then i else D+i;
        for j in 1:96 loop
          row[1]:=((i-1)*96+j-1)*900;
          row[2:8]:=if modo==1 then perfil[w,j,:] else cat(1,demanda[orig,j,:]/900,plantilla[orig,j,:]);
          row[9]:=estancia; row[10]:=limpieza; row[11:14]:=promBeb; row[15:18]:=promPrecio;
          linea:=String(row[1],significantDigits=12);
          for z in 2:18 loop linea:=linea+" "+String(row[z],significantDigits=12); end for;
          S.print(linea,archivo);
        end for;
      end for;
      row[1]:=D*86400; row[2:8]:=fill(0.0,7);
      linea:=String(row[1],significantDigits=12);
      for z in 2:18 loop linea:=linea+" "+String(row[z],significantDigits=12); end for;
      S.print(linea,archivo); S.close(archivo);
    end for;
    // Observado y regla sencilla: compras, salón, sin mesa, no forma, abandono,
    // ocupacion mesa-min, limpieza mesa-min, ventas. Espera se informa separada.
    for i in 1:D loop
      w:=1+mod(wB+i-1,7);
      for modo in 0:2 loop
        archivo:=if modo==0 then "observado24.dat" elseif modo==1 then "regla25.dat" else "observado25.dat";
        tot:=if modo==0 then obs[i,:] elseif modo==1 then perfilObs[w,:] else obs[D+i,:];
        linea:=String(i);
        for z in 1:7 loop linea:=linea+" "+String(tot[z],significantDigits=12); end for;
        linea:=linea+" "+String(tot[10],significantDigits=12)+" "+String(tot[9]/max(1,tot[8]),significantDigits=12);
        S.print(linea,archivo);
      end for;
    end for;
    S.close("observado24.dat"); S.close("regla25.dat"); S.close("observado25.dat");
    ok:=true;
    S.print("PREPARACION_DS_OK");
  end preparar;
  model Preparacion
    parameter Integer n=1 annotation(Evaluate=false);
    parameter Integer D=31;
    parameter Integer wA=0;
    parameter Integer wB=0;
    Boolean ok(fixed=true);
  algorithm
    when initial() then
      ok:=preparar(leer("registros.txt",n),D,wA,wB);
    end when;
  end Preparacion;
end Preparar64;
