within;
package Auditoria58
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
  annotation(Inline=false);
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
  annotation(Inline=false);
  end dia;

  function segundo
    input String hora;
    output Integer s;
  protected
    Integer hh;
    Integer mm;
    Integer ss;
  algorithm
    assert(Modelica.Utilities.Strings.length(hora)>=5,"Hora ausente o incompleta: "+hora);
    hh:=Modelica.Utilities.Strings.scanInteger(Modelica.Utilities.Strings.substring(hora,1,2));
    mm:=Modelica.Utilities.Strings.scanInteger(Modelica.Utilities.Strings.substring(hora,4,5));
    ss:=if Modelica.Utilities.Strings.length(hora)>=8 then Modelica.Utilities.Strings.scanInteger(Modelica.Utilities.Strings.substring(hora,7,8)) else 0;
    assert(hh>=0 and hh<24 and mm>=0 and mm<60 and ss>=0 and ss<60,"Hora");
    s:=3600*hh+60*mm+ss;
  annotation(Inline=false);
  end segundo;


  impure function auditar
    input Integer esperadas;
    output Boolean ok;
  protected
    String com[:]=Modelica.Utilities.Streams.readFile("comandas.csv");
    String pos[:]=Modelica.Utilities.Streams.readFile("pos.csv");
    String sen[:]=Modelica.Utilities.Streams.readFile("sensor.csv");
    String tur[:]=Modelica.Utilities.Streams.readFile("turnos.csv");
    Integer nc=size(com,1)-1;
    Integer np=size(pos,1)-1;
    Integer cd[nc]; Integer ce[nc]; Integer cc[nc];
    String ct[nc]; String cb[nc];
    Integer pd[np]; Integer pe[np]; String pt[np];
    String c[5]; String p[3]; String s[3]; String t[5];
    Integer conteos[14,2,10];
    Integer a; Integer z; Integer d; Integer h; Integer primero; Integer primerGrupo;
    Boolean nuevo; Boolean nuevoGrupo; Boolean encontrado; Boolean bloque;
    String linea;
  algorithm
    assert(nc==esperadas,"No coincide el numero de comandas del 58");
    assert(com[1]=="fecha,ticket_id,barista_id,hora_emision,hora_cierre","Esquema comandas");
    assert(pos[1]=="fecha,ticket_id,hora","Esquema POS");
    assert(sen[1]=="fecha,hora,entradas","Esquema sensor");
    assert(tur[1]=="fecha,persona_id,puesto,entrada,salida","Esquema turnos");
    conteos:=fill(0,14,2,10);
    for i in 1:nc loop
      c:=campos(com[i+1],5);
      cd[i]:=dia(c[1],35);ct[i]:=c[2];cb[i]:=c[3];ce[i]:=segundo(c[4]);
      cc[i]:=if c[5]=="" then -1 else segundo(c[5]);
      assert(cd[i]>=1 and cd[i]<=14 and ct[i]<>"","Comanda invalida");
    end for;
    for i in 1:np loop
      p:=campos(pos[i+1],3);pd[i]:=dia(p[1],35);pt[i]:=p[2];pe[i]:=segundo(p[3]);
      assert(pd[i]>=1 and pd[i]<=14 and pt[i]<>"","POS invalido");
    end for;
    for i in 1:nc loop
      d:=cd[i];h:=div(ce[i],3600)-7;
      if h>=1 and h<=2 then
        conteos[d,h,1]:=conteos[d,h,1]+1;
        if cc[i]<0 then conteos[d,h,6]:=conteos[d,h,6]+1;end if;
        bloque:=false;
        if cc[i]>=0 then
          for j in 1:nc loop
            if cd[j]==d and cb[j]==cb[i] and cc[j]==cc[i] and ct[j]<>ct[i] then bloque:=true;break;end if;
          end for;
        end if;
        if bloque then conteos[d,h,7]:=conteos[d,h,7]+1;end if;
      end if;
      nuevo:=true;nuevoGrupo:=true;
      for j in 1:i-1 loop
        if cd[j]==d and ct[j]==ct[i] then
          nuevo:=false;
          if cb[j]==cb[i] then nuevoGrupo:=false;end if;
        end if;
      end for;
      if nuevo or nuevoGrupo then
        primero:=ce[i];primerGrupo:=ce[i];
        for j in i+1:nc loop
          if cd[j]==d and ct[j]==ct[i] then
            primero:=min(primero,ce[j]);
            if cb[j]==cb[i] then primerGrupo:=min(primerGrupo,ce[j]);end if;
          end if;
        end for;
        h:=div(primero,3600)-7;
        if nuevo and h>=1 and h<=2 then
          conteos[d,h,2]:=conteos[d,h,2]+1;
          encontrado:=false;
          for j in 1:np loop
            if pd[j]==d and pt[j]==ct[i] then encontrado:=true;break;end if;
          end for;
          if encontrado then conteos[d,h,5]:=conteos[d,h,5]+1;end if;
        end if;
        h:=div(primerGrupo,3600)-7;
        if nuevoGrupo and h>=1 and h<=2 then conteos[d,h,3]:=conteos[d,h,3]+1;end if;
      end if;
    end for;
    for i in 1:np loop
      nuevo:=true;
      for j in 1:i-1 loop
        if pd[j]==pd[i] and pt[j]==pt[i] then nuevo:=false;break;end if;
      end for;
      if nuevo then
        primero:=pe[i];
        for j in i+1:np loop
          if pd[j]==pd[i] and pt[j]==pt[i] then primero:=min(primero,pe[j]);end if;
        end for;
        h:=div(primero,3600)-7;
        if h>=1 and h<=2 then conteos[pd[i],h,4]:=conteos[pd[i],h,4]+1;end if;
      end if;
    end for;
    for i in 2:size(sen,1) loop
      s:=campos(sen[i],3);d:=dia(s[1],35);h:=div(segundo(s[2]),3600)-7;
      assert(d>=1 and d<=14,"Sensor fuera de ventana");
      if h>=1 and h<=2 then
        conteos[d,h,8]:=conteos[d,h,8]+Modelica.Utilities.Strings.scanInteger(s[3]);
        conteos[d,h,9]:=conteos[d,h,9]+1;
      end if;
    end for;
    for i in 2:size(tur,1) loop
      t:=campos(tur[i],5);d:=dia(t[1],35);
      assert(d>=1 and d<=14,"Turno fuera de ventana");
      if t[3]=="barra" then
        a:=segundo(t[4]);z:=segundo(t[5]);assert(z>=a,"Turno cruzado");
        for k in 1:2 loop
          conteos[d,k,10]:=conteos[d,k,10]+max(0,min(z,(k+8)*3600)-max(a,(k+7)*3600));
        end for;
      end if;
    end for;
    assert(sum(conteos[:,:,5])<=sum(conteos[:,:,2]),"Enlace imposible");
    Modelica.Utilities.Streams.print("dia_julio,hora,comandas,tickets_comanda,ticket_barista,tickets_pos,comanda_con_pos,comandas_sin_cierre,comandas_cierre_compartido,entradas_sensor,lecturas_sensor,segundos_turno_barra","diario.csv");
    for i in 1:14 loop
      for k in 1:2 loop
        linea:=String(i+4)+","+String(k+7);
        for j in 1:10 loop linea:=linea+","+String(conteos[i,k,j]);end for;
        Modelica.Utilities.Streams.print(linea,"diario.csv");
      end for;
    end for;
    Modelica.Utilities.Streams.close("diario.csv");
    Modelica.Utilities.Streams.print("comandas,tickets_comanda,ticket_barista,tickets_pos,comanda_con_pos,comandas_sin_cierre,comandas_cierre_compartido,entradas_sensor,lecturas_sensor,segundos_turno_barra","resumen.csv");
    linea:=String(sum(conteos[:,:,1]));
    for j in 2:10 loop linea:=linea+","+String(sum(conteos[:,:,j]));end for;
    Modelica.Utilities.Streams.print(linea,"resumen.csv");
    Modelica.Utilities.Streams.close("resumen.csv");
    ok:=true;Modelica.Utilities.Streams.print("AUDITORIA_58_OK");
  annotation(Inline=false);
  end auditar;
  model Auditoria
    parameter Integer esperadas=2410 annotation(Evaluate=false);
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=auditar(esperadas);assert(ok,"Auditoria no terminada");end when;
  equation
    der(reloj)=1;
  end Auditoria;
end Auditoria58;
