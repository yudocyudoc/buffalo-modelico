within;
package BancoTipos
  constant Integer T=32;
  constant Integer A=BancoNativo.maxAgentes;
  constant Integer inicio=BancoNativo.inicio;
  constant Integer fin=BancoNativo.fin;
  constant Integer W=inicio-600;
  constant Integer L=fin-W;
  constant Integer edades[9]={0,30,60,120,180,300,600,1200,1800};

  impure function leerTipos
    input String archivo;
    input Integer mes;
    input Integer filas;
    input String previo[T];
    output BancoNativo.Registro r[filas];
    output Integer tipo[filas];
    output String catalogo[T];
  protected
    String lineas[:]=Modelica.Utilities.Streams.readFile(archivo);
    String c[19];
    Integer n;
    Integer qMal;
    Integer sMal;
    Integer agentes;
    Integer phantom;
    Integer nt;
    Integer id;
  algorithm
    (r,n,qMal,sMal,agentes,phantom):=BancoNativo.leer(archivo,mes,filas);
    assert(size(lineas,1)==filas+1,"Filas de tipos");
    catalogo:=previo;nt:=0;
    for k in 1:T loop
      if catalogo[k]<>"" then nt:=k; end if;
    end for;
    for j in 1:filas loop
      c:=BancoNativo.campos(lineas[j+1]);
      assert(mod(BancoNativo.entero(c[7]),100)==r[j].dia,"Alineacion");
      id:=0;
      for k in 1:nt loop
        if catalogo[k]==c[6] then id:=k; end if;
      end for;
      if id==0 then
        nt:=nt+1;assert(nt<=T,"Mas tipos de los previstos");
        catalogo[nt]:=c[6];id:=nt;
      end if;
      tipo[j]:=id;
    end for;
  end leerTipos;

  function curvaTipos
    input BancoNativo.Registro r[:];
    input Integer tipo[size(r,1)];
    input Boolean incluir[31];
    output Integer n[T+1] "Ultima fila: global";
    output Real media[T+1];
    output Real S[T+1,size(edades,1)];
  protected
    Integer d;
    Integer k;
    Integer v[T+1,size(edades,1)];
  algorithm
    n:=fill(0,T+1);media:=fill(0.0,T+1);v:=fill(0,T+1,size(edades,1));
    for j in 1:size(r,1) loop
      if incluir[r[j].dia] and r[j].resultado==1 and r[j].si>=inicio and r[j].si<fin then
        k:=tipo[j];d:=r[j].sf-r[j].si;
        assert(d>=0 and k>=1 and k<=T,"Registro de duracion");
        n[k]:=n[k]+1;n[T+1]:=n[T+1]+1;
        media[k]:=media[k]+d;media[T+1]:=media[T+1]+d;
        for e in 1:size(edades,1) loop
          if d>edades[e] then v[k,e]:=v[k,e]+1;v[T+1,e]:=v[T+1,e]+1; end if;
        end for;
      end if;
    end for;
    assert(n[T+1]>0 and sum(n[1:T])==n[T+1],"Balance tipos");
    S:=fill(0.0,T+1,size(edades,1));
    for k in 1:T+1 loop
      if n[k]>0 then
        media[k]:=media[k]/n[k];
        for e in 1:size(edades,1) loop S[k,e]:=v[k,e]/(1.0*n[k]); end for;
      end if;
    end for;
  end curvaTipos;

  impure function mesTipos
    input String archivo;
    input Integer mes;
    input Integer filas;
    input String previo[T];
    output String catalogo[T];
    output Integer n[T+1];
    output Real media[T+1];
    output Real S[T+1,size(edades,1)];
  protected
    BancoNativo.Registro r[filas];
    Integer tipo[filas];
    Boolean incluir[31];
  algorithm
    (r,tipo,catalogo):=leerTipos(archivo,mes,filas,previo);
    incluir:=BancoDuracion.seleccion(r,mes);
    (n,media,S):=curvaTipos(r,tipo,incluir);
  end mesTipos;

  function puntuar
    input Integer n[T+1];
    input Real media[T+1];
    input Real S[T+1,size(edades,1)];
    input Integer n0[T+1];
    input Real m0[T+1];
    input Real S0[T+1,size(edades,1)];
    output Real res[8] "n, media observada, global enero, mezcla enero, cambio mezcla, resto, Brier global, Brier tipo";
  protected
    Integer k0;
    Real mix;
    Real bg;
    Real bt;
    Real peso;
  algorithm
    mix:=0;bg:=0;bt:=0;
    for k in 1:T loop
      if n[k]>0 then
        k0:=if n0[k]>=30 then k else T+1;
        peso:=n[k]/(1.0*n[T+1]);
        mix:=mix+peso*m0[k0];
        for e in 1:size(edades,1) loop
          bg:=bg+peso*BancoDuracion.brier(S[k,e],S0[T+1,e])/size(edades,1);
          bt:=bt+peso*BancoDuracion.brier(S[k,e],S0[k0,e])/size(edades,1);
        end for;
      end if;
    end for;
    res:={n[T+1],media[T+1],m0[T+1],mix,mix-m0[T+1],media[T+1]-mix,bg,bt};
    assert(abs(res[5]+res[6]-(res[2]-res[3]))<1e-7,"Balance del cambio");
  end puntuar;

  function entrenar
    input BancoNativo.Registro r[:];
    input Integer tipo[size(r,1)];
    input Boolean incluir[31];
    output Integer cuenta[A,T];
    output Boolean examen[31];
  protected
    Integer d;
  algorithm
    cuenta:=fill(0,A,T);examen:=fill(false,31);d:=0;
    for i in 1:31 loop
      if incluir[i] then
        d:=d+1;
        if d>5 then examen[i]:=true; end if;
      end if;
    end for;
    for j in 1:size(r,1) loop
      if incluir[r[j].dia] and not examen[r[j].dia] and r[j].resultado==1 and r[j].agente>0 and r[j].si>=inicio and r[j].si<fin then
        cuenta[r[j].agente,tipo[j]]:=cuenta[r[j].agente,tipo[j]]+1;
      end if;
    end for;
  end entrenar;

  function medirDia
    input BancoNativo.Registro r[:];
    input Integer tipo[size(r,1)];
    input Integer dia;
    input Integer cuenta[A,T];
    output Integer expo[A,4,4,2,2] "Agente, hora, edad libre, tamano cola, compatibilidad";
    output Integer eventos[A,4,4,2,2];
  protected
    Integer qD[T,L+1];
    Integer bD[A,L+1];
    Integer iniA[A,L];
    Integer finA[A,L];
    Integer q[T];
    Integer b[A];
    Integer ultima[A];
    Boolean activo[A];
    Integer a;
    Integer z;
    Integer x;
    Integer y;
    Integer ag;
    Integer t;
    Integer total;
    Integer compat;
    Integer g;
    Integer h;
    Integer edad;
    Integer w;
    Integer k;
  algorithm
    expo:=fill(0,A,4,4,2,2);eventos:=fill(0,A,4,4,2,2);
    qD:=fill(0,T,L+1);bD:=fill(0,A,L+1);iniA:=fill(0,A,L);finA:=fill(0,A,L);
    for j in 1:size(r,1) loop
      if r[j].dia==dia and r[j].resultado<>0 then
        a:=r[j].qi;z:=r[j].qf;k:=tipo[j];
        if a>=0 and z>a then
          x:=max(a,W);y:=min(z,fin);
          if y>x then qD[k,x-W+1]:=qD[k,x-W+1]+1;qD[k,y-W+1]:=qD[k,y-W+1]-1;end if;
        end if;
        ag:=r[j].agente;
        if r[j].resultado==1 and ag>0 and r[j].si>=0 then
          a:=r[j].si;z:=r[j].sf;
          x:=max(a,W);y:=min(z,fin);
          if y>x then bD[ag,x-W+1]:=bD[ag,x-W+1]+1;bD[ag,y-W+1]:=bD[ag,y-W+1]-1;end if;
          if a>=W and a<fin then iniA[ag,a-W+1]:=iniA[ag,a-W+1]+1;end if;
          if z>=W and z<fin then finA[ag,z-W+1]:=finA[ag,z-W+1]+1;end if;
        end if;
      end if;
    end for;
    q:=fill(0,T);b:=fill(0,A);ultima:=fill(-1,A);
    for ag in 1:A loop activo[ag]:=max(cuenta[ag,:])>=3; end for;
    for i in 1:L loop
      t:=W+i-1;total:=sum(q);
      // Evaluar estado al segundo anterior; no se usa la llamada que va a comenzar.
      if t>=inicio and (total==1 or total==2 or total>=5) then
        g:=if total>=5 then 2 else 1;h:=div(t-inicio,3600)+1;
        for ag in 1:A loop
          if activo[ag] and b[ag]==0 and ultima[ag]>=0 and t-ultima[ag]>=1 and t-ultima[ag]<=600 then
            edad:=t-ultima[ag];w:=if edad<=10 then 1 else if edad<=60 then 2 else if edad<=300 then 3 else 4;
            compat:=1;
            for k in 1:T loop
              if cuenta[ag,k]>=3 and q[k]>0 then compat:=2;end if;
            end for;
            expo[ag,h,w,g,compat]:=expo[ag,h,w,g,compat]+1;
            if iniA[ag,i]>0 then eventos[ag,h,w,g,compat]:=eventos[ag,h,w,g,compat]+1;end if;
          end if;
        end for;
      end if;
      for k in 1:T loop q[k]:=q[k]+qD[k,i];assert(q[k]>=0,"Cola negativa");end for;
      for ag in 1:A loop
        b[ag]:=b[ag]+bD[ag,i];assert(b[ag]>=0,"Ocupacion negativa");
        if finA[ag,i]>0 then ultima[ag]:=t;end if;
      end for;
    end for;
    assert(sum(eventos)<=sum(expo),"Eventos sin exposicion");
  end medirDia;

  function comparar
    input Integer e[A,4,4,2,2];
    input Integer v[A,4,4,2,2];
    input Integer w;
    input Boolean ajustar "Estratos agente, hora, edad y si hay tipo observado en entrenamiento";
    output Real r[5] "Peso comparable, tasa 1-2, tasa 5+, cociente, estratos";
  protected
    Integer el;
    Integer eh;
    Integer vl;
    Integer vh;
    Integer peso;
    Real low;
    Real high;
    Real pesos;
    Integer estratos;
  algorithm
    low:=0;high:=0;pesos:=0;estratos:=0;
    for a in 1:A loop
      for h in 1:4 loop
        for c in 1:(if ajustar then 2 else 1) loop
          el:=if ajustar then e[a,h,w,1,c] else sum(e[a,h,w,1,:]);
          eh:=if ajustar then e[a,h,w,2,c] else sum(e[a,h,w,2,:]);
          vl:=if ajustar then v[a,h,w,1,c] else sum(v[a,h,w,1,:]);
          vh:=if ajustar then v[a,h,w,2,c] else sum(v[a,h,w,2,:]);
          if el>0 and eh>0 then
            peso:=min(el,eh);pesos:=pesos+peso;estratos:=estratos+1;
            low:=low+peso*vl/(1.0*el);high:=high+peso*vh/(1.0*eh);
          end if;
        end for;
      end for;
    end for;
    r:={pesos,if pesos>0 then 60*low/pesos else -1,if pesos>0 then 60*high/pesos else -1,if low>0 then high/low else -1,estratos};
  end comparar;

  function prueba
    output Boolean ok;
  protected
    BancoNativo.Registro r[3];
    Boolean incluir[31];
    Integer tipo[3];
    Integer n[T+1];
    Real m[T+1];
    Real S[T+1,size(edades,1)];
    Integer cuenta[A,T];
    Integer e[A,4,4,2,2];
    Integer v[A,4,4,2,2];
    Real rr[5];
  algorithm
    r:={BancoNativo.Registro(3,1,-1,-1,28780,28799,1,0),
        BancoNativo.Registro(3,2,28790,28820,-1,-1,0,0),
        BancoNativo.Registro(3,1,-1,-1,28805,28865,1,0)};
    tipo:={1,2,1};incluir:=BancoDuracion.seleccion(r,1,1);
    (n,m,S):=curvaTipos(r,tipo,incluir);
    assert(n[T+1]==1 and m[T+1]==60 and S[T+1,2]==1 and S[T+1,3]==0,"Control tipos");
    cuenta:=fill(0,A,T);cuenta[1,1]:=3;
    (e,v):=medirDia(r,tipo,3,cuenta);
    assert(v[1,1,1,1,1]==1 and sum(v)==1,"Control de inicio con cola incompatible");
    assert(sum(e)>0 and sum(e[:,:,:,:,2])==0,"Control compatibilidad");
    e:=fill(0,A,4,4,2,2);v:=fill(0,A,4,4,2,2);
    e[1,1,1,1,1]:=100;e[1,1,1,2,1]:=100;
    v[1,1,1,1,1]:=10;v[1,1,1,2,1]:=20;
    rr:=comparar(e,v,1,true);assert(abs(rr[4]-2)<1e-10,"Control cociente");
    ok:=true;
  end prueba;

  impure function mesAfinidad
    input String archivo;
    input Integer mes;
    input Integer filas;
    input String previo[T];
    output String catalogo[T];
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
    Real res[5];
    String linea;
  algorithm
    (r,tipo,catalogo):=leerTipos(archivo,mes,filas,previo);
    incluir:=BancoDuracion.seleccion(r,mes);
    (cuenta,examen):=entrenar(r,tipo,incluir);
    et:=fill(0,A,4,4,2,2);vt:=fill(0,A,4,4,2,2);
    for d in 1:31 loop
      if examen[d] then
        (e,v):=medirDia(r,tipo,d,cuenta);
        et:=et+e;vt:=vt+v;
      end if;
    end for;
    for w in 1:4 loop
      for aj in 0:1 loop
        res:=comparar(et,vt,w,aj==1);
        linea:=String(mes)+","+String(w)+","+String(aj);
        for k in 1:5 loop linea:=linea+","+String(res[k],significantDigits=10);end for;
        Modelica.Utilities.Streams.print(linea,"afinidad.csv");
      end for;
    end for;
    for w in 1:4 loop
      for g in 1:2 loop
        for c in 1:2 loop
          Modelica.Utilities.Streams.print(String(mes)+","+String(w)+","+String(g)+","+String(c)+","+String(sum(et[:,:,w,g,c]))+","+String(sum(vt[:,:,w,g,c])),"exposicion.csv");
        end for;
      end for;
    end for;
  end mesAfinidad;

  impure function ejecutar
    input Boolean afinidad;
    output Boolean ok;
  protected
    constant Integer meses[4]={1,3,4,5};
    constant Integer filas[4]={31599,38801,32036,39553};
    constant String archivos[4]={"January.txt","March.txt","April.txt","May.txt"};
    String cat[T];
    String nueva[T];
    Integer n0[T+1];
    Integer n[T+1];
    Real m0[T+1];
    Real m[T+1];
    Real S0[T+1,size(edades,1)];
    Real S[T+1,size(edades,1)];
    Real res[8];
    String linea;
  algorithm
    assert(prueba(),"Control fallido");Modelica.Utilities.Streams.print("TIPOS_CONTROL_OK");
    cat:=fill("",T);
    if afinidad then
      Modelica.Utilities.Streams.print("mes,edad_libre,ajuste_compat,peso_segundos,tasa_baja_min,tasa_alta_min,cociente,estratos","afinidad.csv");
      Modelica.Utilities.Streams.print("mes,edad_libre,grupo_cola,compatibilidad,exposicion_seg,eventos","exposicion.csv");
      for j in 1:4 loop
        nueva:=mesAfinidad(archivos[j],meses[j],filas[j],cat);cat:=nueva;
      end for;
      Modelica.Utilities.Streams.close("afinidad.csv");Modelica.Utilities.Streams.close("exposicion.csv");
    else
      Modelica.Utilities.Streams.print("mes,n,media_s,media_enero_s,mezcla_predicha_s,cambio_mezcla_s,resto_s,Brier_global,Brier_tipo","tipos_resumen.csv");
      Modelica.Utilities.Streams.print("mes,tipo,n,media_s,n_enero,media_enero_s,fallback_global","tipos_detalle.csv");
      for j in 1:4 loop
        (nueva,n,m,S):=mesTipos(archivos[j],meses[j],filas[j],cat);cat:=nueva;
        if j==1 then n0:=n;m0:=m;S0:=S;end if;
        res:=puntuar(n,m,S,n0,m0,S0);
        linea:=String(meses[j]);
        for k in 1:8 loop linea:=linea+","+String(res[k],significantDigits=10);end for;
        Modelica.Utilities.Streams.print(linea,"tipos_resumen.csv");
        for k in 1:T loop
          if n[k]>0 then
            Modelica.Utilities.Streams.print(String(meses[j])+","+cat[k]+","+String(n[k])+","+String(m[k],significantDigits=10)+","+String(n0[k])+","+String(m0[k],significantDigits=10)+","+String(if n0[k]<30 then 1 else 0),"tipos_detalle.csv");
          end if;
        end for;
      end for;
      Modelica.Utilities.Streams.close("tipos_resumen.csv");Modelica.Utilities.Streams.close("tipos_detalle.csv");
    end if;
    ok:=true;Modelica.Utilities.Streams.print("TIPOS_NATIVO_OK");
  end ejecutar;
  model DuracionPorTipo
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ejecutar(false);assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end DuracionPorTipo;
  model Afinidad
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ejecutar(true);assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end Afinidad;
  annotation(uses(Modelica(version="4.0.0")));
end BancoTipos;
