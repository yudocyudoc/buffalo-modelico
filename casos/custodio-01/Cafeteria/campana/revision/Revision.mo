within ;
package Revision "Comprobaciones sobre Operativa.mo, sin modificarlo"
  function di "Un renglón al archivo"
    input String t; input String f;
  algorithm
    Modelica.Utilities.Streams.print(t,f);
  end di;
  function n0 input Real x; output String s; algorithm s:=String(x,format=".0f"); end n0;
  function n1 input Real x; output String s; algorithm s:=String(x,format=".1f"); end n1;

  model Caso "Un caso del ejercicio más su cuenta. Sin cambios es MedioA1"
    extends Casos.MedioA1;
    parameter Real costo[4]={12,200,28,42} "pan, café, leche, avena: los hipotéticos del informe";
    parameter Real pauta=10000;
    Real J "contribución a la fecha";
    Real otros(start=0,fixed=true) "ingreso de otros alimentos, que el informe suma sin costo";
    Real dias(start=0,fixed=true) "días en que faltó café";
    Real llenas(start=0,fixed=true) "medias horas con más de 15 personas";
    Real faltaAyer(start=0,fixed=true);
  equation
    J=ingreso-costo*(compras-stock+{pan0,cafe0,leche0,avena0})-pauta;
  algorithm
    when sample(1/48,1/48) then
      otros:=pre(otros)+(if datos.y[2]>0.5 then datos.y[15]*(1+incremento*(1-nuevoPaquete)) else 0);
      llenas:=pre(llenas)+(if datos.y[1]*(1+incremento)>15 and datos.y[2]>0.5 then 1 else 0);
    end when;
    when sample(1,1) then
      dias:=pre(dias)+(if bebidasPorFaltaCafe-pre(faltaAyer)>0.01 then 1 else 0);
      faltaAyer:=bebidasPorFaltaCafe;
    end when;
  end Caso;

  model Repite "1. ¿Salen los mismos números del informe? 2. ¿Y si el café no está al 30 %?"
    parameter Real inc[4]={0,0,0.10,0.25};
    parameter Real mig[4]={0,0.5,0.5,1};
    parameter Real agr[4]={0,0.10,0.25,0.50};
    parameter Real nue[4]={0,0,0.15,0.30};
    parameter Real pau[4]={0,10000,10000,10000};
    Caso c[4](incremento=inc,migra=mig,agrega=agr,nuevoPaquete=nue,pauta=pau);
    Caso k[4](incremento=inc,migra=mig,agrega=agr,nuevoPaquete=nue,pauta=pau,each tope={26.025,33,6.6},each punto={11.25,15.6,2.750001});
  protected
    constant String N[4]={"A0 sin campaña","I sin captación","II +10 %","III +25 %"};
  algorithm
    when terminal() then
      di("## Los mismos casos, recalculados\n\n| Caso | Contribución contra A0 | Ingreso contra A0 | De ese ingreso, otros alimentos sin costo | Bebidas sin café | Días con falta de café | Medias horas con más de 15 personas |\n| --- | --- | --- | --- | --- | --- | --- |","revision.md");
      for i in 1:4 loop
        di("| "+N[i]+" | "+n0(c[i].J-c[1].J)+" | "+n0(c[i].ingreso-c[1].ingreso)+" | "+n0(c[i].otros-c[1].otros)+" | "+n1(c[i].bebidasPorFaltaCafe)+" | "+n0(c[i].dias)+" | "+n0(c[i].llenas)+" |","revision.md");
      end for;
      di("\nA0: ingreso "+n0(c[1].ingreso)+", contribución "+n0(c[1].J)+", otros alimentos "+n0(c[1].otros)+"\n\n## Solo el café con la regla de 2024 (tope 26.0 kg, pide en 11.25 kg); lo demás igual\n\n| Caso | Contribución contra su propio A0 | Contra el A0 del informe | Ingreso contra su propio A0 | Bebidas sin café | sin leche | sin avena |\n| --- | --- | --- | --- | --- | --- | --- |","revision.md");
      for i in 1:4 loop
        di("| "+N[i]+" | "+n0(k[i].J-k[1].J)+" | "+n0(k[i].J-c[1].J)+" | "+n0(k[i].ingreso-k[1].ingreso)+" | "+n1(k[i].bebidasPorFaltaCafe)+" | "+n1(k[i].bebidasPorFaltaLeche)+" | "+n1(k[i].bebidasPorFaltaAvena)+" |","revision.md");
      end for;
    end when;
  end Repite;

  model Barrido "3. ¿Cuánta gente de más hace falta? Mezcla comercial del caso II"
    Caso b(incremento=0,migra=0,agrega=0,nuevoPaquete=0,pauta=0);
    Caso a[31](incremento={0.01*(i-1) for i in 1:31});
  algorithm
    when terminal() then
      di("\n## Contribución contra A0 al subir la gente de 1 en 1 %, mezcla del caso II y 10,000 de pauta\n\n| Gente de más, % | Contribución | Ingreso | Días con falta de café | Bebidas sin café |\n| --- | --- | --- | --- | --- |","revision.md");
      for i in 1:31 loop
        di("| "+String(i-1)+" | "+n0(a[i].J-b.J)+" | "+n0(a[i].ingreso-b.ingreso)+" | "+n0(a[i].dias)+" | "+n1(a[i].bebidasPorFaltaCafe)+" |","revision.md");
      end for;
    end when;
  end Barrido;

  model Arranque "4. ¿Aguanta el resultado si el café inicial cambia unos gramos?"
    Caso b[9](each incremento=0,each migra=0,each agrega=0,each nuevoPaquete=0,each pauta=0,cafe0={3.3+0.1*(i-1) for i in 1:9});
    Caso a[9](cafe0={3.3+0.1*(i-1) for i in 1:9});
    Caso t[9](each incremento=0.25,each migra=1,each agrega=0.5,each nuevoPaquete=0.3,cafe0={3.3+0.1*(i-1) for i in 1:9});
  algorithm
    when terminal() then
      di("\n## Los casos II y III con otro café inicial (el conteo fue 3.7 kg)\n\n| Café inicial, kg | II contra A0 | III contra A0 | Días con falta de café: A0 | II | III |\n| --- | --- | --- | --- | --- | --- |","revision.md");
      for i in 1:9 loop
        di("| "+n1(a[i].cafe0)+" | "+n0(a[i].J-b[i].J)+" | "+n0(t[i].J-b[i].J)+" | "+n0(b[i].dias)+" | "+n0(a[i].dias)+" | "+n0(t[i].dias)+" |","revision.md");
      end for;
    end when;
  end Arranque;

  model Politica "5. La regla de pedidos contra enero: entra la gente real, los pedidos los decide el modelo"
    extends Casos10.Validacion(replay=false);
    Modelica.Blocks.Sources.CombiTimeTable registro(tableOnFile=true,tableName="registro",fileName="registro.txt",columns=2:7,smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint) "café, leche y avena contados; recibidos";
    Modelica.Blocks.Sources.CombiTimeTable ventas(tableOnFile=true,tableName="ventas",fileName="ventas.txt",columns=2:3,smoothness=Modelica.Blocks.Types.Smoothness.ConstantSegments,extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint) "panes y bebidas vendidas";
    Real bebidas(start=0,fixed=true); Real panes(start=0,fixed=true); Real llenas(start=0,fixed=true);
    Real mermaAyer(start=0,fixed=true); Real comprasAyer(start=0,fixed=true); Real ventaAyer(start=0,fixed=true); Real bebidasAyer(start=0,fixed=true);
    Real error(start=0,fixed=true); Real errorLeche(start=0,fixed=true); Real pedReal(start=0,fixed=true); Real pedModelo(start=0,fixed=true); Real mismo(start=0,fixed=true); Real bajoReal(start=0,fixed=true); Real bajoModelo(start=0,fixed=true); Real bajoMismo(start=0,fixed=true); Real conteos(start=0,fixed=true);
  algorithm
    when initial() then
      di("\n## La regla de pedidos contra los conteos de enero (10 al 30)\n\nEntra la gente real; los pedidos los decide el modelo.\n\n| Día | Café al cerrar: contado, kg | modelo | Café recibido: registro | modelo | Bebidas: vendidas | modelo |\n| --- | --- | --- | --- | --- | --- | --- |","revision.md");
    end when;
    when sample(1/48,1/48) then
      panes:=pre(panes)+ventas.y[1]; bebidas:=pre(bebidas)+ventas.y[2];
      llenas:=pre(llenas)+(if datos.y[1]>15 and datos.y[2]>0.5 then 1 else 0);
    end when;
    when sample(1,1) then
      di("| "+String(integer(time+0.5)+9)+" | "+n1(registro.y[1])+" | "+n1(cafe)+" | "+n1(registro.y[4])+" | "+n1(compras[2]-pre(comprasAyer))+" | "+n0(bebidas-pre(bebidasAyer))+" | "+n0(ventaCafe-pre(ventaAyer))+" |","revision.md");
      if registro.y[1]>=0 then
        conteos:=pre(conteos)+1; error:=pre(error)+abs(registro.y[1]-cafe);
      end if;
      if registro.y[2]>=0 then errorLeche:=pre(errorLeche)+abs(registro.y[2]-(lecheNueva+lecheVieja+merma[3]-pre(mermaAyer))); end if;
      if registro.y[4]>0 then pedReal:=pre(pedReal)+1; end if;
      if compras[2]-pre(comprasAyer)>0 then pedModelo:=pre(pedModelo)+1; end if;
      if registro.y[4]>0 and compras[2]-pre(comprasAyer)>0 then mismo:=pre(mismo)+1; end if;
      if registro.y[1]>=0 and registro.y[1]<0.35 then bajoReal:=pre(bajoReal)+1; end if;
      if cafe<0.35 then bajoModelo:=pre(bajoModelo)+1; end if;
      if cafe<0.35 and registro.y[1]>=0 and registro.y[1]<0.35 then bajoMismo:=pre(bajoMismo)+1; end if;
      mermaAyer:=merma[3]; comprasAyer:=compras[2]; ventaAyer:=ventaCafe; bebidasAyer:=bebidas;
    end when;
    when terminal() then
      di("\nCafé: "+String(error/conteos,format=".2f")+" kg de diferencia media por noche. Llegadas de café: "+n0(pedReal)+" en registros, "+n0(pedModelo)+" en el modelo, "+n0(mismo)+" el mismo día. Noches con menos de 0.35 kg: "+n0(bajoReal)+" contadas, "+n0(bajoModelo)+" en el modelo, "+n0(bajoMismo)+" la misma noche. Leche: "+String(errorLeche/21,format=".1f")+" L de diferencia media.\n\nBebidas en 21 días: "+n0(bebidas)+" vendidas, "+n0(ventaCafe)+" en el modelo. Pan: "+n0(panes)+" y "+n0(ventaPan)+". Medias horas con más de 15 personas en estos 21 días reales: "+n0(llenas)+".","revision.md");
    end when;
  end Politica;

  function leer
    input String archivo; input Integer n; input Integer c; output Real T[n,c];
  protected
    String L; Integer i; Real v;
  algorithm
    for f in 1:n loop
      L:=Modelica.Utilities.Streams.readLine(archivo,f); i:=1;
      for j in 1:c loop (v,i):=Modelica.Utilities.Strings.scanReal(L,i); T[f,j]:=v; end for;
    end for;
  end leer;
  function salidas "6. Salidas contadas según cuánta gente entra en esa media hora"
    input Integer na; input Integer nb; output Real x;
  protected
    Real A[na,3]; Real B[nb,2]; Real e[1536]; Real s[1536]; Real h[1536]; Real m[4]; Real p[4]; Real q[4]; Integer k; Integer j;
    constant String N[4]={"0 a 6","7 a 10","11 a 15","16 o más"};
  algorithm
    A:=leer("observacion.txt",na,3); B:=leer("entradas.txt",nb,2);
    e:=zeros(1536); s:=zeros(1536); h:=zeros(1536); m:=zeros(4); p:=zeros(4); q:=zeros(4); x:=0;
    for i in 1:nb loop k:=integer(B[i,1]); e[k]:=e[k]+B[i,2]; end for;
    for i in 1:na loop k:=integer(A[i,1]); h[k]:=h[k]+1; s[k]:=s[k]+A[i,3]; end for;
    for i in 1:1536 loop
      if h[i]>0 then
        j:=if e[i]<=6 then 1 elseif e[i]<=10 then 2 elseif e[i]<=15 then 3 else 4;
        m[j]:=m[j]+1; p[j]:=p[j]+e[i]; q[j]:=q[j]+s[i]; x:=x+s[i];
      end if;
    end for;
    di("\n## Salidas contadas en `observacion`, 1 al 28 de enero\n\n| Entran en media hora | Medias horas | Personas | Salidas contadas | Salidas por cada 100 que entran |\n| --- | --- | --- | --- | --- |","revision.md");
    for i in 1:4 loop di("| "+N[i]+" | "+n0(m[i])+" | "+n0(p[i])+" | "+n0(q[i])+" | "+n1(100*q[i]/max(1,p[i]))+" |","revision.md"); end for;
  end salidas;
  model Salidas
    parameter Integer na=1; parameter Integer nb=1;
    Real x(start=0,fixed=true);
  algorithm
    when terminal() then x:=salidas(na,nb); end when;
  end Salidas;
end Revision;
