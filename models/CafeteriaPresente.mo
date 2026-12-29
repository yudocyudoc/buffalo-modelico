within;
package CafeteriaPresente
  constant Integer D=14;
  constant Integer M=1440;
  constant Integer H=13;
  constant Integer B=3601 "Ultima clase: 3600 segundos o mas";
  constant Real duraciones[5]={1,2,3,4,6};
  constant Real multiplicadores[4]={0.5,1,2,3};

  record Datos
    Integer entra[D,M];
    Integer sale[D,M];
    Integer personal[D,M];
    Integer stock[D,M];
    Integer entradaSensor[D,H];
    Integer filaSensor[D,H];
    Integer lecturas[D,H];
    Integer histDia[D,B];
    Integer histHora[H,B];
    Integer fuera;
  end Datos;

  function campos
    input String s;
    input Integer n;
    output String c[n];
  protected
    Integer p;
    Integer q;
    Integer l;
  algorithm
    p:=1;l:=Modelica.Utilities.Strings.length(s);
    for j in 1:n loop
      q:=Modelica.Utilities.Strings.find(s,",",p);
      if j<n then assert(q>0,"Faltan columnas");else q:=l+1;end if;
      c[j]:=if q==p then "" else Modelica.Utilities.Strings.substring(s,p,q-1);
      p:=q+1;
    end for;
  end campos;

  function dia
    input String fecha;
    input Integer inicio;
    output Integer d;
  protected
    Integer dd;
    Integer mm;
  algorithm
    mm:=Modelica.Utilities.Strings.scanInteger(Modelica.Utilities.Strings.substring(fecha,6,7));
    dd:=Modelica.Utilities.Strings.scanInteger(Modelica.Utilities.Strings.substring(fecha,9,10));
    assert(mm==6 or mm==7,"Mes fuera de la ventana");
    d:=dd+(if mm==7 then 30 else 0)-inicio+1;
  end dia;

  function segundo
    input String hora;
    output Integer s;
  protected
    Integer hh;
    Integer mm;
    Integer ss;
  algorithm
    hh:=Modelica.Utilities.Strings.scanInteger(Modelica.Utilities.Strings.substring(hora,1,2));
    mm:=Modelica.Utilities.Strings.scanInteger(Modelica.Utilities.Strings.substring(hora,4,5));
    ss:=if Modelica.Utilities.Strings.length(hora)>=8 then Modelica.Utilities.Strings.scanInteger(Modelica.Utilities.Strings.substring(hora,7,8)) else 0;
    assert(hh>=0 and hh<24 and mm>=0 and mm<60 and ss>=0 and ss<60,"Hora");
    s:=3600*hh+60*mm+ss;
  end segundo;

  impure function leer
    input Integer inicio;
    output Datos x;
  protected
    String comandas[:]=Modelica.Utilities.Streams.readFile("comandas.csv");
    String turnos[:]=Modelica.Utilities.Streams.readFile("turnos.csv");
    String sensor[:]=Modelica.Utilities.Streams.readFile("sensor.csv");
    String co[7];
    String tu[5];
    String se[4];
    Integer d;
    Integer a;
    Integer z;
    Integer h;
    Integer dur;
    Integer k;
    Integer q;
  algorithm
    assert(comandas[1]=="comanda_id,ticket_id,fecha,hora_emision,hora_cierre,articulo,barista_id","Esquema comandas");
    assert(turnos[1]=="fecha,persona_id,puesto,entrada,salida","Esquema turnos");
    assert(sensor[1]=="fecha,hora,entradas,personas_en_fila","Esquema sensor");
    x.entra:=fill(0,D,M);x.sale:=fill(0,D,M);x.personal:=fill(0,D,M);x.stock:=fill(0,D,M);
    x.entradaSensor:=fill(0,D,H);x.filaSensor:=fill(0,D,H);x.lecturas:=fill(0,D,H);
    x.histDia:=fill(0,D,B);x.histHora:=fill(0,H,B);x.fuera:=0;
    for i in 2:size(comandas,1) loop
      co:=campos(comandas[i],7);
      d:=dia(co[3],inicio);assert(d>=1 and d<=D,"Comanda fuera del periodo");
      a:=segundo(co[4]);z:=segundo(co[5]);assert(z>=a,"Cierre anterior a emision");
      x.entra[d,div(a,60)+1]:=x.entra[d,div(a,60)+1]+1;
      x.sale[d,div(z,60)+1]:=x.sale[d,div(z,60)+1]+1;
      dur:=min(B,z-a+1);x.histDia[d,dur]:=x.histDia[d,dur]+1;
      h:=div(a,3600)-7+1;
      if h>=1 and h<=H then x.histHora[h,dur]:=x.histHora[h,dur]+1;
      else x.fuera:=x.fuera+1;end if;
    end for;
    for i in 2:size(turnos,1) loop
      tu:=campos(turnos[i],5);d:=dia(tu[1],inicio);assert(d>=1 and d<=D,"Turno fuera del periodo");
      if tu[3]=="barra" then
        a:=div(segundo(tu[4]),60);z:=div(segundo(tu[5]),60);
        assert(z>=a,"Turno nocturno no representado");
        for j in a+1:z loop x.personal[d,j]:=x.personal[d,j]+1;end for;
      end if;
    end for;
    for i in 2:size(sensor,1) loop
      se:=campos(sensor[i],4);d:=dia(se[1],inicio);assert(d>=1 and d<=D,"Sensor fuera del periodo");
      h:=div(segundo(se[2]),3600)-7+1;
      if h>=1 and h<=H then
        x.entradaSensor[d,h]:=x.entradaSensor[d,h]+Modelica.Utilities.Strings.scanInteger(se[3]);
        x.filaSensor[d,h]:=x.filaSensor[d,h]+Modelica.Utilities.Strings.scanInteger(se[4]);
        x.lecturas[d,h]:=x.lecturas[d,h]+1;
      end if;
    end for;
    for i in 1:D loop
      q:=0;
      for j in 1:M loop
        q:=q+x.entra[i,j]-x.sale[i,j];assert(q>=0,"Stock reconstruido negativo");x.stock[i,j]:=q;
      end for;
      assert(q==0 and sum(x.entra[i,:])==sum(x.histDia[i,:]),"Balance diario de comandas");
    end for;
    assert(sum(x.histDia)==sum(x.histHora)+x.fuera,"Cobertura por hora");
  annotation(Inline=false);
  end leer;

  function estadisticas
    input Integer hist[B];
    output Real r[4] "n, mediana s, p90 s, porcentaje >300 s";
  protected
    Integer n;
    Integer a;
    Boolean m;
    Boolean p;
  algorithm
    n:=sum(hist);r:={n,-1,-1,-1};a:=0;m:=false;p:=false;
    if n>0 then
      for j in 1:B loop
        a:=a+hist[j];
        if not m and 2*a>=n then r[2]:=j-1;m:=true;end if;
        if not p and 10*a>=9*n then r[3]:=j-1;p:=true;end if;
      end for;
      r[4]:=100.0*sum(hist[302:B])/n;
    end if;
  end estadisticas;

  impure function diagnostico
    input Integer inicio=7;
    output Boolean ok;
  protected
    Datos x;
    Real r[4];
    String linea;
    Integer total;
    Integer act;
    Integer n;
    Integer minPers;
    Real personal;
    Integer s;
  algorithm
    x:=leer(inicio);total:=0;act:=0;
    Modelica.Utilities.Streams.print("dia_relativo,comandas,p50_s,p90_s,pct_mas_5min,stock_max,minutos_persona_barra","cafeteria_dias.csv");
    for d in 1:D loop
      r:=estadisticas(x.histDia[d,:]);total:=total+integer(r[1]);if r[1]>0 then act:=act+1;end if;
      linea:=String(d);
      for j in 1:4 loop linea:=linea+","+String(r[j],significantDigits=10);end for;
      linea:=linea+","+String(max(x.stock[d,:]))+","+String(sum(x.personal[d,:]));
      Modelica.Utilities.Streams.print(linea,"cafeteria_dias.csv");
    end for;
    Modelica.Utilities.Streams.print("hora_inicio,comandas,p50_s,p90_s,pct_mas_5min,pendientes_medios,personal_registrado_medio,entradas_sensor,fila_sensor_media,lecturas_sensor","cafeteria_horas.csv");
    for h in 1:H loop
      r:=estadisticas(x.histHora[h,:]);n:=0;personal:=0;s:=0;
      for d in 1:D loop
        if sum(x.entra[d,:])>0 then
          n:=n+60;
          for j in (h+6)*60+1:(h+7)*60 loop
            personal:=personal+x.personal[d,j];s:=s+x.stock[d,j];
          end for;
        end if;
      end for;
      linea:=String(h+6);
      for j in 1:4 loop linea:=linea+","+String(r[j],significantDigits=10);end for;
      linea:=linea+","+String(if n>0 then s/(1.0*n) else -1)+","+String(if n>0 then personal/n else -1)+","+String(sum(x.entradaSensor[:,h]))+","+String(if sum(x.lecturas[:,h])>0 then sum(x.filaSensor[:,h])/(1.0*sum(x.lecturas[:,h])) else -1)+","+String(sum(x.lecturas[:,h]));
      Modelica.Utilities.Streams.print(linea,"cafeteria_horas.csv");
    end for;
    Modelica.Utilities.Streams.close("cafeteria_horas.csv");Modelica.Utilities.Streams.close("cafeteria_dias.csv");
    assert(total>0 and act>0,"Sin operacion");
    Modelica.Utilities.Streams.print("Comandas: "+String(total)+"; dias activos: "+String(act)+"; fuera de 07-20: "+String(x.fuera));
    ok:=true;Modelica.Utilities.Streams.print("CAFETERIA_REGISTROS_OK");
  annotation(Inline=false);
  end diagnostico;

  function simular
    input Integer entra[:];
    input Integer personal[size(entra,1)];
    input Integer familia;
    input Real dur;
    input Real factor;
    output Real pred[size(entra,1),2] "Pendientes al cierre de minuto, terminaciones en minuto";
  protected
    Real q;
    Real b;
    Real f;
    Real s;
    Real cap;
    Real acumulado;
    Real salidas;
    Real dt=0.25;
  algorithm
    q:=0;b:=0;acumulado:=0;salidas:=0;pred:=fill(0.0,size(entra,1),2);
    for i in 1:size(entra,1) loop
      cap:=factor*personal[i];
      for j in 1:4 loop
        q:=q+dt*entra[i];acumulado:=acumulado+dt*entra[i];
        if familia==1 then
          f:=min(q,min(q/dur,cap/dur)*dt);
          q:=q-f;
        else
          f:=min(b,b/dur*dt);b:=b-f;
          s:=min(q,max(0.0,cap-b));q:=q-s;b:=b+s;
        end if;
        pred[i,2]:=pred[i,2]+f;salidas:=salidas+f;
        assert(q>=-1e-8 and b>=-1e-8 and abs(acumulado-q-b-salidas)<1e-7*(1+acumulado),"Balance de simulacion");
      end for;
      pred[i,1]:=q+b;
    end for;
  annotation(Inline=false);
  end simular;

  function evaluar
    input Datos x;
    input Integer familia;
    input Real dur;
    input Real factor;
    output Real r[3] "MAE stock 07-20; MAE cierre por hora; saldo final medio";
  protected
    Real pred[M,2];
    Integer dias;
    Real errorQ;
    Real errorF;
    Real saldo;
    Integer a;
    Integer z;
  algorithm
    dias:=0;errorQ:=0;errorF:=0;saldo:=0;
    for d in 1:D loop
      if sum(x.entra[d,:])>0 then
        assert(sum(x.personal[d,:])>0,"Dia con comandas sin registro de plantilla");
        pred:=simular(x.entra[d,:],x.personal[d,:],familia,dur,factor);
        dias:=dias+1;
        for h in 1:H loop
          a:=(h+6)*60+1;z:=(h+7)*60;
          errorQ:=errorQ+sum(abs(pred[j,1]-x.stock[d,j]) for j in a:z);
          errorF:=errorF+abs(sum(pred[a:z,2])-sum(x.sale[d,a:z]));
        end for;
        saldo:=saldo+pred[M,1];
      end if;
    end for;
    assert(dias>0,"Sin dias de ajuste");
    r:={errorQ/(dias*H*60),errorF/(dias*H),saldo/dias};
  annotation(Inline=false);
  end evaluar;

  impure function ajustar
    input Integer inicio=7;
    output Boolean ok;
  protected
    Datos x;
    Real r[3];
    Real mejor[3];
    Real bestD;
    Real bestF;
    Real perfil[M];
    Real pred[M,2];
    Real error;
    Integer dias;
    String linea;
  algorithm
    x:=leer(inicio);dias:=0;perfil:=fill(0.0,M);
    for d in 1:D loop
      if sum(x.entra[d,:])>0 then dias:=dias+1;perfil:=perfil+x.stock[d,:];end if;
    end for;
    assert(dias>0,"Sin dias");perfil:=perfil/dias;error:=0;
    for d in 1:D loop
      if sum(x.entra[d,:])>0 then error:=error+sum(abs(perfil[j]-x.stock[d,j]) for j in 421:1200);end if;
    end for;
    Modelica.Utilities.Streams.print("MAE perfil medio (ajuste, mismos dias): "+String(error/(dias*780)));
    Modelica.Utilities.Streams.print("familia,dur_min,factor_capacidad,MAE_pendientes,MAE_cierres_hora,saldo_final_medio","cafeteria_ajuste.csv");
    Modelica.Utilities.Streams.print("familia,dia_relativo,MAE_pendientes,MAE_cierres_hora,saldo_final","cafeteria_ajuste_dias.csv");
    Modelica.Utilities.Streams.print("familia,dur_min,factor_capacidad,MAE_pendientes,MAE_cierres_hora,saldo_final_medio","cafeteria_candidatos.csv");
    for f in 1:2 loop
      mejor:={1e99,0,0};bestD:=0;bestF:=0;
      for a in 1:size(duraciones,1) loop
        for b in 1:size(multiplicadores,1) loop
          r:=evaluar(x,f,duraciones[a],multiplicadores[b]);
          linea:=String(f)+","+String(duraciones[a])+","+String(multiplicadores[b]);
          for j in 1:3 loop linea:=linea+","+String(r[j],significantDigits=10);end for;
          Modelica.Utilities.Streams.print(linea,"cafeteria_candidatos.csv");
          if r[1]<mejor[1] then mejor:=r;bestD:=duraciones[a];bestF:=multiplicadores[b];end if;
        end for;
      end for;
      linea:=String(f)+","+String(bestD)+","+String(bestF);
      for j in 1:3 loop linea:=linea+","+String(mejor[j],significantDigits=10);end for;
      Modelica.Utilities.Streams.print(linea,"cafeteria_ajuste.csv");
      for d in 1:D loop
        if sum(x.entra[d,:])>0 then
          pred:=simular(x.entra[d,:],x.personal[d,:],f,bestD,bestF);
          error:=sum(abs(pred[j,1]-x.stock[d,j]) for j in 421:1200)/780;
          linea:=String(f)+","+String(d)+","+String(error)+","+String(sum(abs(sum(pred[(h+6)*60+1:(h+7)*60,2])-sum(x.sale[d,(h+6)*60+1:(h+7)*60])) for h in 1:H)/H)+","+String(pred[M,1]);
          Modelica.Utilities.Streams.print(linea,"cafeteria_ajuste_dias.csv");
        end if;
      end for;
    end for;
    Modelica.Utilities.Streams.close("cafeteria_ajuste.csv");Modelica.Utilities.Streams.close("cafeteria_ajuste_dias.csv");Modelica.Utilities.Streams.close("cafeteria_candidatos.csv");
    ok:=true;Modelica.Utilities.Streams.print("CAFETERIA_AJUSTE_OK");
  annotation(Inline=false);
  end ajustar;

  model Reconstruccion
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=diagnostico();assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end Reconstruccion;
  model Presente
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ajustar();assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end Presente;
  annotation(uses(Modelica(version="4.0.0")));
end CafeteriaPresente;
