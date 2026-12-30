within ;
package Cafeterias61_62
  import S = Modelica.Utilities.Streams;
  function fila
    input Real datos[:,2] "dia, segundo de emision; una bebida por fila";
    input Real servicio "segundos por bebida a habilidad unitaria";
    input Real manana;
    input Real tarde;
    input Integer corte=11*3600;
    output Real r[6] "n, media espera, p90 espera, porcentaje entrega >5min, segundos extra, max espera";
  protected
    Real libre[2];
    Real inicio;
    Real fin;
    Real espera;
    Real suma=0;
    Real extra=0;
    Real maximo=0;
    Integer dia=-1;
    Integer n=0;
    Integer tardios=0;
    Integer k;
    Real esperas[size(datos,1)];
    Real ordenadas[size(datos,1)];
    Integer p90=0;
  algorithm
    libre := fill(7*3600.0,2);
    esperas := fill(0.0,size(datos,1));
    for i in 1:size(datos,1) loop
      if integer(datos[i,1]) <> dia then
        if dia <> -1 then
          extra := extra + max(0,libre[1]-15*3600)+max(0,libre[2]-15*3600);
        end if;
        dia := integer(datos[i,1]);
        libre := fill(7*3600.0,2);
      end if;
      if datos[i,2]>=7*3600 and datos[i,2]<15*3600 then
        k := if libre[1]<=libre[2] then 1 else 2;
        inicio := max(datos[i,2],libre[k]);
        fin := inicio + servicio/(if inicio<corte then manana else tarde);
        libre[k] := fin;
        espera := inicio-datos[i,2];
        n := n+1;
        suma := suma+espera;
        maximo := max(maximo,espera);
        if fin-datos[i,2]>300 then tardios:=tardios+1; end if;
        assert(espera<86400,"Espera excede un dia; no ocultar saturacion");
        esperas[n]:=ceil(espera);
      end if;
    end for;
    if dia <> -1 then
      extra:=extra+max(0,libre[1]-15*3600)+max(0,libre[2]-15*3600);
    end if;
    assert(n>0,"Sin pedidos en la ventana");
    // Los elementos no usados quedan en cero; seleccionar el rango de n pedidos.
    ordenadas:=Modelica.Math.Vectors.sort(esperas);
    p90:=integer(ordenadas[size(datos,1)-n+integer(ceil(0.9*n))]);
    assert(n<=size(datos,1),"Balance de pedidos");
    r:={n,suma/n,p90,100.0*tardios/n,extra,maximo};
  end fila;

  function lote
    input Real d[:,4] "dia, instante, clase (1 elegible; 2 filtrado observado; 0 otro), cantidad";
    input Integer tam;
    input Real vida "segundos tras acabar elaboracion";
    input Integer sustitucion "cada n compras elegibles; 0 ninguna";
    input Integer recuperacion "una compra adicional hipotetica cada n elegibles; 0 ninguna";
    input Real prep=180 "segundos de elaboracion del lote";
    output Real r[10] "filtrados observados al final; elegibles, sustituidos, nuevos, filtrados, descartes, lotes, faltantes, barra evitada, caja adicional";
  protected
    Integer stock=0;
    Integer dia=-1;
    Integer eleg=0;
    Integer sust=0;
    Integer nuevos=0;
    Integer serv=0;
    Integer merma=0;
    Integer lotes=0;
    Integer falta=0;
    Integer obs=0;
    Real listo=-1;
    Real expira=-1;
    Boolean pide;
    Boolean extra;
  algorithm
    for i in 1:size(d,1) loop
      if integer(d[i,1])<>dia then
        merma:=merma+stock;
        stock:=0;
        dia:=integer(d[i,1]);
        listo:=7*3600+prep;
        expira:=listo+vida;
        if tam>0 then stock:=tam; lotes:=lotes+1; end if;
      end if;
      if d[i,2]>=7*3600 and d[i,2]<15*3600 then
        if stock>0 and d[i,2]>=expira then merma:=merma+stock; stock:=0; end if;
        for j in 1:integer(d[i,4]) loop
          if d[i,3]==2 then obs:=obs+1; end if;
          if d[i,3]==1 or d[i,3]==2 then
            eleg:=eleg+1;
            pide:=sustitucion>0 and mod(eleg,max(1,sustitucion))==0;
            extra:=recuperacion>0 and mod(eleg,max(1,recuperacion))==0;
            for tipo in 1:2 loop
              if (tipo==1 and pide) or (tipo==2 and extra) then
                if tam>0 then
                  if stock==0 then
                    stock:=tam;
                    lotes:=lotes+1;
                    listo:=d[i,2]+prep;
                    expira:=listo+vida;
                  end if;
                end if;
                if stock>0 and d[i,2]>=listo and d[i,2]<expira then
                  stock:=stock-1;
                  serv:=serv+1;
                  if tipo==1 then sust:=sust+1; else nuevos:=nuevos+1; end if;
                else
                  falta:=falta+1;
                end if;
              end if;
            end for;
          end if;
        end for;
      end if;
    end for;
    merma:=merma+stock;
    assert(lotes*tam==serv+merma,"Balance de tazas");
    assert(serv==sust+nuevos,"Balance de ventas");
    r:={eleg,sust,nuevos,serv,merma,lotes,falta,sust,nuevos,obs};
  end lote;

  impure function leerTabla
    input String archivo;
    input Integer n;
    input Integer columnas;
    output Real datos[n,columnas];
  protected
    String lineas[n+2];
    Integer siguiente;
  algorithm
    assert(S.countLines(archivo)==n+2,"Numero de filas incorrecto en "+archivo);
    lineas:=S.readFile(archivo);
    assert(lineas[1]=="#1" and lineas[2]=="double datos("+String(n)+","+String(columnas)+")","Cabecera de matriz incorrecta");
    for i in 1:n loop
      siguiente:=1;
      for j in 1:columnas loop
        (datos[i,j],siguiente):=Modelica.Utilities.Strings.scanReal(lineas[i+2],siguiente);
      end for;
    end for;
  annotation(Inline=false);
  end leerTabla;

  impure function personal
    input Integer n;
    input String archivo;
    output Boolean ok;
  protected
    Real d[n,2];
    Real r[6];
    Real base[6];
    Real tasas[3]={1,0.85,0.70};
  algorithm
    d:=leerTabla(archivo,n,2);
    r:=fila([1,25200;1,25200;1,25200],60,1,1);
    assert(r[1]==3 and abs(r[2]-20)<1e-9 and r[3]==60,"Control de dos servidores");
    S.print("servicio_s,habilidad_relativa,n,espera_media_s,p90_espera_s,pct_entrega_mayor_5min,horas_extra,max_espera_s","personal.csv");
    for s in 1:3 loop
      base:=fila(d,45.0*s,1,1);
      for j in 1:3 loop
        r:=fila(d,45.0*s,tasas[j],tasas[j]);
        if j==1 then
          for k in 1:6 loop
            assert(abs(r[k]-base[k])<1e-9,"Igual habilidad e igual cobertura deben coincidir");
          end for;
        end if;
        S.print(String(45*s)+","+String(tasas[j])+","+String(r[1])+","+String(r[2])+","+String(r[3])+","+String(r[4])+","+String(r[5]/3600)+","+String(r[6]),"personal.csv");
      end for;
    end for;
    S.close("personal.csv");
    ok:=true; S.print("PERSONAL_61_OK");
  annotation(Inline=false);
  end personal;

  model Personal
    parameter Integer n=1 annotation(Evaluate=false);
    Real reloj(start=0,fixed=true);
    discrete Boolean ok;
  equation
    der(reloj)=1;
  algorithm
    when initial() then ok:=personal(n,"comandas.txt"); assert(ok,"Personal no terminado"); end when;
  end Personal;

  impure function cafe
    input Integer n;
    input String archivo;
    output Boolean ok;
  protected
    Real d[n,4];
    Real r[10];
    Integer los[3]={0,2,6};
    Integer sus[3]={0,10,3};
    Integer rec[2]={0,10};
    Integer vidas[2]={1800,3600};
  algorithm
    d:=leerTabla(archivo,n,4);
    r:=lote([1,25400,1,1;1,25401,1,1;1,25402,1,1],2,1800,1,0);
    assert(r[2]==2 and r[5]==2 and r[6]==2 and r[7]==1,"Control lote, reposicion y merma");
    S.print("lote,vida_s,una_sustitucion_cada,un_recuperado_cada,elegibles,sustituidos,nuevos,filtrados,merma,lotes,faltantes,barra_evitada,caja_adicional,filtrados_observados","cafe.csv");
    for b in 1:3 loop
      for v in 1:2 loop
        for s in 1:3 loop
          for q in 1:2 loop
            r:=lote(d,los[b],vidas[v],sus[s],rec[q]);
            if b==1 then assert(r[4]==0 and r[5]==0,"Sin lote no se sirve filtrado"); end if;
            S.print(String(los[b])+","+String(vidas[v])+","+String(sus[s])+","+String(rec[q])+","+String(r[1])+","+String(r[2])+","+String(r[3])+","+String(r[4])+","+String(r[5])+","+String(r[6])+","+String(r[7])+","+String(r[8])+","+String(r[9])+","+String(r[10]),"cafe.csv");
          end for;
        end for;
      end for;
    end for;
    S.close("cafe.csv");
    ok:=true; S.print("CAFE_62_OK");
  annotation(Inline=false);
  end cafe;

  model Cafe
    parameter Integer n=1 annotation(Evaluate=false);
    Real reloj(start=0,fixed=true);
    discrete Boolean ok;
  equation
    der(reloj)=1;
  algorithm
    when initial() then ok:=cafe(n,"pos.txt"); assert(ok,"Cafe no terminado"); end when;
  end Cafe;
end Cafeterias61_62;
