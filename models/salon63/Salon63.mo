within ;
package Salon63
  import S=Modelica.Utilities.Streams;
  impure function leer
    input String archivo;
    input Integer n;
    input Integer c;
    output Real d[n,c];
  protected
    String l[n+2];
    Integer p;
  algorithm
    assert(S.countLines(archivo)==n+2,"filas incorrectas");
    l:=S.readFile(archivo);
    assert(l[1]=="#1" and l[2]=="double datos("+String(n)+","+String(c)+")","cabecera incorrecta");
    for i in 1:n loop
      p:=1;
      for j in 1:c loop
        (d[i,j],p):=Modelica.Utilities.Strings.scanReal(l[i+2],p);
      end for;
    end for;
  annotation(Inline=false);
  end leer;

  function layout
    input Integer original[12];
    input Integer k;
    output Integer m[12];
  protected
    Integer p=0;
    Integer rest=k;
  algorithm
    m:=fill(0,12);
    for i in 1:12 loop
      if original[i]==4 and rest>0 then
        p:=p+1; m[p]:=2; p:=p+1; m[p]:=2; rest:=rest-1;
      elseif original[i]>0 then
        p:=p+1; m[p]:=original[i];
      end if;
    end for;
    assert(rest==0 and sum(m)==sum(original),"conservacion de plazas");
  end layout;

  function reconstruir
    input Real dat[:,8];
    output Real ev[2*size(dat,1),7] "dia,s,grupo,canal,bebidas,importe,origen observado";
    output Integer ne;
    output Integer personal[91,96,2];
    output Real obs[91,10] "compras,salon,sin mesa,fila,mesamin ocupada,mesamin limpieza,muestra n,muestra min, muestra >5, importe";
    output Real estancia;
    output Real limpieza;
  protected
    Integer n=size(dat,1);
    Integer imax=max(1,integer(max(dat[:,4])));
    Real hora[imax];
    Real valor[imax];
    Integer dia[imax];
    Integer bebidas[imax];
    Integer grupo[imax];
    Integer canal[imax];
    Integer hist[8];
    Integer histSalon[8];
    Real gastos[8];
    Real beb[8];
    Integer d;
    Integer id;
    Integer g;
    Integer ch;
    Integer rol;
    Integer t;
    Integer k;
    Integer q;
    Integer total;
    Integer cum;
    Integer objetivo;
    Integer nl;
    Real v;
    Real b;
    Real pSalon;
    Real sumaSalon;
    Real muestra;
    Real espera;
    Real claves[2*n];
    Real orden[2*n];
    Integer ix[2*n];
    Real e2[2*n,7];
  algorithm
    hora:=fill(-1.0,imax); valor:=fill(0.0,imax); dia:=fill(0,imax);
    bebidas:=fill(0,imax); grupo:=fill(0,imax); canal:=fill(0,imax);
    hist:=fill(0,8); histSalon:=fill(0,8); gastos:=fill(0.0,8); beb:=fill(0.0,8);
    obs:=fill(0.0,91,10); personal:=fill(0,91,96,2); ev:=fill(0.0,2*n,7);
    ne:=0;
    for i in 1:n loop
      d:=integer(dat[i,2]); t:=integer(dat[i,3]); id:=integer(dat[i,4]);
      assert(d>=1 and d<=91,"dia fuera de enero-marzo");
      if dat[i,1]==1 then
        if hora[id]<0 then hora[id]:=t; dia[id]:=d; else hora[id]:=min(hora[id],t); end if;
        valor[id]:=valor[id]+dat[i,5]*dat[i,6];
      elseif dat[i,1]==2 then
        grupo[id]:=integer(dat[i,5]); canal[id]:=integer(dat[i,6]);
      elseif dat[i,1]==3 then
        bebidas[id]:=bebidas[id]+1;
      elseif dat[i,1]==4 and t>=25200 and t<72000 then
        obs[d,5]:=obs[d,5]+5*dat[i,6];
        obs[d,6]:=obs[d,6]+5*dat[i,8];
      elseif dat[i,1]==5 and t>=25200 and t<72000 then
        obs[d,3]:=obs[d,3]+dat[i,6];
        obs[d,4]:=obs[d,4]+dat[i,4]+dat[i,5];
      elseif dat[i,1]==6 then
        rol:=integer(dat[i,5]);
        if rol==1 or rol==2 then
          for j in 1:96 loop
            if (j-1)*900+450>=t and (j-1)*900+450<id then
              personal[d,j,rol]:=personal[d,j,rol]+1;
            end if;
          end for;
        end if;
      elseif dat[i,1]==7 and dat[i,5]==1 and dat[i,6]>=0 and t>=25200 and t<72000 then
        obs[d,7]:=obs[d,7]+1; obs[d,8]:=obs[d,8]+dat[i,6];
        if dat[i,6]>5 then obs[d,9]:=obs[d,9]+1; end if;
      end if;
    end for;
    for j in 1:imax loop
      d:=dia[j];
      if d>=8 and d<=91 and hora[j]>=25200 and hora[j]<72000 and canal[j]>0 then
        g:=max(1,min(8,grupo[j])); ch:=canal[j];
        ne:=ne+1; ev[ne,:]:={d,hora[j],g,ch,bebidas[j],valor[j],1};
        obs[d,1]:=obs[d,1]+1; obs[d,10]:=obs[d,10]+valor[j];
        if ch==1 then obs[d,2]:=obs[d,2]+1; end if;
        if d<=35 then
          hist[g]:=hist[g]+1; gastos[g]:=gastos[g]+valor[j]; beb[g]:=beb[g]+bebidas[j];
          if ch==1 then histSalon[g]:=histSalon[g]+1; end if;
        end if;
      end if;
    end for;
    assert(sum(hist)>0 and sum(histSalon)>0,"sin compras o salon en ajuste");
    sumaSalon:=sum(obs[8:35,2]); muestra:=sum(obs[8:35,7]);
    espera:=if muestra>0 then sum(obs[8:35,8])/muestra else 4;
    // Duracion de reserva observada menos espera de muestra (aproximacion, no identificacion exacta).
    estancia:=max(10,sum(obs[8:35,5])/sumaSalon-espera);
    limpieza:=max(0.5,sum(obs[8:35,6])/sumaSalon);
    pSalon:=sum(histSalon)/sum(hist);
    nl:=0;
    for i in 1:n loop
      d:=integer(dat[i,2]); t:=integer(dat[i,3]);
      if dat[i,1]==5 and d>=8 and t>=25200 and t<72000 then
        for tipo in 1:2 loop
          k:=if tipo==1 then integer(dat[i,6]) else integer(dat[i,4]+dat[i,5]);
          for j in 1:k loop
            nl:=nl+1;
            ch:=if tipo==1 or mod(nl*47,100)<100*pSalon then 1 else 2;
            total:=if ch==1 then sum(histSalon) else sum(hist);
            objetivo:=1+integer(floor(mod(nl*37,101)*total/101.0));
            cum:=0; g:=8;
            for u in 1:8 loop
              cum:=cum+(if ch==1 then histSalon[u] else hist[u]);
              if cum>=objetivo then g:=u; break; end if;
            end for;
            v:=if hist[g]>0 then gastos[g]/hist[g] else sum(gastos)/sum(hist);
            b:=if hist[g]>0 then beb[g]/hist[g] else sum(beb)/sum(hist);
            ne:=ne+1; assert(ne<=2*n,"capacidad de eventos");
            ev[ne,:]:={d,min(71999,t+900*(j-0.5)/max(1,k)),g,ch,max(0,integer(floor(b+0.5))),v,0};
          end for;
        end for;
      end if;
    end for;
    // Sortear solo el orden temporal, de forma determinista; los rellenos quedan al final.
    claves:=fill(1e12,2*n);
    for i in 1:ne loop
      claves[i]:=ev[i,1]*100000+ev[i,2]+i*1e-8;
    end for;
    (orden,ix):=Modelica.Math.Vectors.sort(claves);
    e2:=ev;
    for i in 1:ne loop ev[i,:]:=e2[ix[i],:]; end for;
    assert(ne>0,"sin oportunidades");
  annotation(Inline=false);
  end reconstruir;

  function simular
    input Real ev[:,:];
    input Integer ne;
    input Integer personal[91,96,2];
    input Integer mesas[12];
    input Integer desde;
    input Integer hasta;
    input Real estancia "minutos tras entrega";
    input Real limpiar "minutos activos por mesa";
    input Boolean comparte "limpieza usa barista cuando no hay pedidos";
    input Real beta "feedback de demanda, 0 fijo";
    input Real tolerancia=8 "minutos antes de pagar";
    input Real cajaSeg=45;
    input Real barraSeg=90;
    input Real llevar=0.35 "fraccion hipotetica que acepta para llevar";
    output Real diario[91,27];
    output Real horario[13,5] "cola caja, cola barra, ocupadas, sucias/limpieza, muestras";
  protected
    Integer cap=2*ne+20;
    Integer estado[12];
    Real vence[12];
    Integer mesaGrupo[cap];
    Real llegada[cap];
    Real gasto[cap];
    Real trabajo[cap];
    Integer qCaja[cap];
    Integer qBarra[cap];
    Integer cH; Integer cT; Integer bH; Integer bT;
    Integer caj[8]; Integer bar[8];
    Real finC[8]; Real finB[8];
    Integer encargado;
    Real finL;
    Integer ptr=1;
    Integer n;
    Integer j;
    Integer g;
    Integer ch;
    Integer mesa;
    Integer limpio;
    Integer nC;
    Integer nB;
    Integer h;
    Integer base;
    Integer repetir;
    Integer salida;
    Integer qc;
    Integer qb;
    Integer u;
    Real t;
    Real factor=1;
    Real acum;
    Real demora;
    Real calidad;
    Real dt=15;
    Real suma;
  algorithm
    diario:=fill(0.0,91,27); horario:=fill(0.0,13,5);
    mesaGrupo:=fill(0,cap); llegada:=fill(0.0,cap); gasto:=llegada; trabajo:=llegada;
    qCaja:=fill(0,cap); qBarra:=qCaja;
    while ptr<=ne loop
      if ev[ptr,1]>=desde then break; end if;
      ptr:=ptr+1;
    end while;
    for d in desde:hasta loop
      estado:=fill(0,12); vence:=fill(0.0,12);
      caj:=fill(0,8); bar:=fill(0,8); finC:=fill(0.0,8); finB:=finC;
      encargado:=0; finL:=0; cH:=1; cT:=0; bH:=1; bT:=0; n:=0; acum:=0;
      diario[d,23]:=factor;
      for paso in 0:4079 loop
        t:=25200+dt*paso;
        h:=min(96,1+integer(floor(t/900)));
        // Despues de las 20 se permite terminar pedidos con un puesto de cada tipo; coste extra separado.
        nC:=if t<72000 then personal[d,h,1] else 1;
        nB:=if t<72000 then personal[d,h,2] else 1;
        assert(nC<=8 and nB<=8,"plantilla excede puestos del modelo");

        // Fin de servicio: flujo caja -> barra -> entrega -> estancia.
        for w in 1:8 loop
          if caj[w]>0 and finC[w]<=t then
            j:=caj[w]; caj[w]:=0; bT:=bT+1; qBarra[bT]:=j;
          end if;
          if bar[w]<>0 and finB[w]<=t then
            if bar[w]<0 then
              mesa:=-bar[w]; estado[mesa]:=0; diario[d,8]:=diario[d,8]+1;
            else
              j:=bar[w]; demora:=(t-llegada[j])/60;
              diario[d,2]:=diario[d,2]+1;
              diario[d,12]:=diario[d,12]+demora;
              if demora>5 then diario[d,13]:=diario[d,13]+1; end if;
              diario[d,19]:=diario[d,19]+gasto[j];
              mesa:=mesaGrupo[j];
              if mesa>0 then
                estado[mesa]:=2; vence[mesa]:=t+60*estancia;
                diario[d,5]:=diario[d,5]+1;
              end if;
            end if;
            bar[w]:=0;
          end if;
        end for;
        if encargado>0 and finL<=t then
          estado[encargado]:=0; encargado:=0; diario[d,8]:=diario[d,8]+1;
        end if;
        for m in 1:12 loop
          if estado[m]==2 and vence[m]<=t then
            estado[m]:=3; vence[m]:=t; diario[d,7]:=diario[d,7]+1;
          end if;
        end for;

        // Llegadas y asignacion anticipada de mesa.
        while ptr<=ne loop
          if ev[ptr,1]<>d or ev[ptr,2]>t then break; end if;
          acum:=acum+factor; repetir:=integer(floor(acum+1e-9)); acum:=acum-repetir;
          for copia in 1:repetir loop
            g:=integer(ev[ptr,3]); ch:=integer(ev[ptr,4]); n:=n+1;
            assert(n<=cap,"capacidad de grupos");
            diario[d,1]:=diario[d,1]+1; mesa:=0;
            if ch==1 then
              for m in 1:12 loop
                if estado[m]==0 and mesas[m]>=g then
                  if mesa==0 then mesa:=m; elseif mesas[m]<mesas[mesa] then mesa:=m; end if;
                end if;
              end for;
              if mesa==0 then
                if mod(ptr*37+copia*17,100)<100*llevar then ch:=2; diario[d,6]:=diario[d,6]+1;
                else
                  diario[d,3]:=diario[d,3]+1;
                  if g>=3 then diario[d,22]:=diario[d,22]+1; end if;
                  ch:=0;
                end if;
              else estado[mesa]:=1;
              end if;
            end if;
            if ch>0 then
              mesaGrupo[n]:=mesa; llegada[n]:=t; gasto[n]:=ev[ptr,6]; trabajo[n]:=max(0.25,ev[ptr,5]);
              if ch==3 then bT:=bT+1; qBarra[bT]:=n;
              else cT:=cT+1; qCaja[cT]:=n; end if;
            end if;
          end for;
          ptr:=ptr+1;
        end while;

        // Desistimiento previo a cobrar: liberar reserva, sin asumir que se ensucio.
        while cH<=cT loop
          j:=qCaja[cH];
          if t-llegada[j]<tolerancia*60 then break; end if;
          cH:=cH+1; diario[d,4]:=diario[d,4]+1; mesa:=mesaGrupo[j];
          if mesa>0 then estado[mesa]:=0; end if;
        end while;
        for w in 1:nC loop
          if caj[w]==0 and cH<=cT then
            caj[w]:=qCaja[cH]; cH:=cH+1; finC[w]:=t+cajaSeg;
          end if;
        end for;

        // Limpieza independiente, o trabajo compartido con prioridad de bebidas.
        if not comparte and encargado==0 then
          limpio:=0;
          for m in 1:12 loop
            if estado[m]==3 then
              if limpio==0 then limpio:=m; elseif vence[m]<vence[limpio] then limpio:=m; end if;
            end if;
          end for;
          if limpio>0 then
            encargado:=limpio; estado[limpio]:=4; finL:=t+limpiar*60;
            diario[d,9]:=diario[d,9]+limpiar;
          end if;
        end if;
        for w in 1:nB loop
          if bar[w]==0 then
            if bH<=bT then
              j:=qBarra[bH]; bH:=bH+1; bar[w]:=j; finB[w]:=t+barraSeg*trabajo[j];
            elseif comparte then
              limpio:=0;
              for m in 1:12 loop
                if estado[m]==3 then
                  if limpio==0 then limpio:=m; elseif vence[m]<vence[limpio] then limpio:=m; end if;
                end if;
              end for;
              if limpio>0 then
                bar[w]:=-limpio; estado[limpio]:=4; finB[w]:=t+60*limpiar;
                diario[d,9]:=diario[d,9]+limpiar;
              end if;
            end if;
          end if;
        end for;
        qc:=cT-cH+1; qb:=bT-bH+1;
        if t<72000 then
          h:=1+integer(floor((t-25200)/3600));
          diario[d,10]:=diario[d,10]+qc*dt/60; diario[d,11]:=diario[d,11]+qb*dt/60;
          diario[d,14]:=max(diario[d,14],qc); diario[d,15]:=max(diario[d,15],qb);
          horario[h,1]:=horario[h,1]+qc; horario[h,2]:=horario[h,2]+qb;
          horario[h,3]:=horario[h,3]+sum(if estado[m]==1 or estado[m]==2 then 1 else 0 for m in 1:12);
          horario[h,4]:=horario[h,4]+sum(if estado[m]==3 or estado[m]==4 then 1 else 0 for m in 1:12);
          horario[h,5]:=horario[h,5]+1;
          diario[d,16]:=diario[d,16]+dt/60*sum(if estado[m]==1 or estado[m]==2 then 1 else 0 for m in 1:12);
          diario[d,17]:=diario[d,17]+dt/60*sum(if estado[m]==3 or estado[m]==4 then 1 else 0 for m in 1:12);
          diario[d,24]:=diario[d,24]+dt/60*sum(if estado[m]==4 then 1 else 0 for m in 1:12);
        else
          diario[d,18]:=diario[d,18]+dt/60*(sum(if caj[w]>0 then 1 else 0 for w in 1:8)+sum(if bar[w]<>0 then 1 else 0 for w in 1:8)+(if encargado>0 then 1 else 0));
        end if;
        diario[d,20]:=diario[d,20]+dt/60*sum(if bar[w]>0 then 1 else 0 for w in 1:8);
      end for;
      diario[d,21]:=diario[d,1]-diario[d,2]-diario[d,3]-diario[d,4];
      assert(diario[d,21]>=0,"balance grupos negativo");
      // Las mesas que no completaron su ciclo al final se dejan explicitamente en estado pendiente.
      diario[d,25]:=sum(if estado[m]==1 then 1 else 0 for m in 1:12);
      diario[d,26]:=sum(if estado[m]==2 then 1 else 0 for m in 1:12);
      diario[d,27]:=sum(if estado[m]==3 or estado[m]==4 then 1 else 0 for m in 1:12);
      assert(diario[d,5]==diario[d,7]+diario[d,26] and diario[d,7]==diario[d,8]+diario[d,27],"balances de mesa");
      assert(diario[d,8]<=diario[d,7] and diario[d,7]<=diario[d,5],"balance recambios");
      assert(sum(if estado[m]>0 then 1 else 0 for m in 1:12)<=sum(if mesas[m]>0 then 1 else 0 for m in 1:12),"mesas fantasma");
      calidad:=(diario[d,2]-diario[d,13])/max(1,diario[d,1]);
      // Solo el siguiente dia reacciona; referencia 70% a tiempo sobre oportunidades, no estimada.
      factor:=min(1.2,max(0.8,0.8*factor+0.2*(1+beta*(calidad-0.7))));
    end for;
  annotation(Inline=false);
  end simular;

  function pruebas
    output Boolean ok;
  protected
    Real e[2,7]=[8,25200,2,1,1,100,1;8,25200,2,1,1,100,1];
    Integer p[91,96,2];
    Integer m[12]={4,0,0,0,0,0,0,0,0,0,0,0};
    Real d[91,27];
    Real h[13,5];
  algorithm
    p:=fill(1,91,96,2);
    (d,h):=simular(e,2,p,m,8,8,10,2,false,0,8,45,90,0);
    assert(d[8,1]==2 and d[8,2]==1 and d[8,3]==1 and d[8,8]==1 and d[8,21]==0,"control mesa cuatro");
    (d,h):=simular(e,2,p,layout(m,1),8,8,10,2,true,0,8,45,90,0);
    assert(d[8,1]==2 and d[8,2]==2 and d[8,3]==0 and d[8,8]==2 and d[8,21]==0,"control dos mesas y recambio");
    ok:=true;
  annotation(Inline=false);
  end pruebas;

  impure function estudio
    input String archivo;
    input Integer n;
    input Integer original[12];
    output Boolean ok;
  protected
    Real dat[n,8];
    Real ev[2*n,7];
    Integer ne;
    Integer p[91,96,2];
    Real obs[91,10];
    Real estancia;
    Real limpieza;
    Integer K;
    Integer m[12];
    Real d[91,27];
    Real h[13,5];
    Real tot[27];
    Real o[10];
    String nombre;
    Real beta;
    Real tiempo;
    Real barSeg;
    Boolean comparte;
    String linea;
    Integer ini;
    Integer fin;
  algorithm
    assert(pruebas(),"controles");
    dat:=leer(archivo,n,8);
    (ev,ne,p,obs,estancia,limpieza):=reconstruir(dat);
    K:=sum(if original[i]==4 then 1 else 0 for i in 1:12);
    S.print("minutos_estancia_tras_entrega="+String(estancia)+"; proxy limpieza por grupo="+String(limpieza)+"; eventos="+String(ne));
    S.print("periodo,compras,salon,sin_mesa,fila,ocupadas_mesa_min,limpieza_mesa_min,n_muestra,espera_muestra_min,pct_muestra_mas5,ventas","observado.csv");
    for per in 1:2 loop
      ini:=if per==1 then 8 else 36; fin:=if per==1 then 35 else 91;
      for j in 1:10 loop o[j]:=sum(obs[ini:fin,j]); end for;
      S.print(String(per)+","+String(o[1])+","+String(o[2])+","+String(o[3])+","+String(o[4])+","+String(o[5])+","+String(o[6])+","+String(o[7])+","+String(o[8]/max(1,o[7]))+","+String(100*o[9]/max(1,o[7]))+","+String(o[10]),"observado.csv");
    end for;
    S.close("observado.csv");
    S.print("periodo,escenario,partidas,oportunidades,entregas,sin_mesa,sin_pago_fila,salon,convertidos_admitidos,mesas_liberadas,mesas_limpiadas,limpieza_labor_min,cola_caja_grupo_min,cola_barra_grupo_min,espera_entrega_min,pct_mas5,max_caja,max_barra,ocupacion_mesa_min,sucias_limpieza_mesa_min,extra_labor_min,ingreso_proxy,barra_labor_min,pendientes,perdidas_grandes,factor_demanda_medio,limpieza_activa_mesa_min,reservadas_fin,ocupadas_fin,sucias_fin","resumen.csv");
    S.print("periodo,escenario,partidas,dia,oportunidades,entregas,sin_mesa,fila,mesas_limpiadas,limpieza_labor_min,espera_media,pct_mas5,ingreso_proxy,pendientes,factor_demanda","diario.csv");
    S.print("periodo,escenario,partidas,hora,cola_caja_media,cola_barra_media,mesas_ocupadas_media,mesas_sucias_o_limpieza_media","horario.csv");
    for per in 1:2 loop
      ini:=if per==1 then 8 else 36; fin:=if per==1 then 35 else 91;
      for esc in 1:(if per==1 then 1 else 5) loop
        nombre:=if esc==1 then "dedicada" elseif esc==2 then "compartida" elseif esc==3 then "compartida_lenta" elseif esc==4 then "retorno" else "barra_lenta";
        comparte:=esc<>1; tiempo:=limpieza*(if esc==3 then 2 else 1);
        beta:=if esc==4 then 0.5 else 0;
        barSeg:=if esc==5 then 135 else 90;
        for k in 0:(if per==1 then 0 else K) loop
          m:=layout(original,k);
          (d,h):=simular(ev,ne,p,m,ini,fin,estancia,tiempo,comparte,beta,8,45,barSeg,0.35);
          for j in 1:27 loop tot[j]:=sum(d[ini:fin,j]); end for;
          linea:=String(per)+","+nombre+","+String(k);
          for j in 1:27 loop
            if j==12 then linea:=linea+","+String(tot[j]/max(1,tot[2]));
            elseif j==13 then linea:=linea+","+String(100*tot[j]/max(1,tot[2]));
            elseif j==14 or j==15 then linea:=linea+","+String(max(d[ini:fin,j]));
            elseif j==23 then linea:=linea+","+String(tot[j]/(fin-ini+1));
            else linea:=linea+","+String(tot[j]); end if;
          end for;
          S.print(linea,"resumen.csv");
          for day in ini:fin loop
            S.print(String(per)+","+nombre+","+String(k)+","+String(day)+","+String(d[day,1])+","+String(d[day,2])+","+String(d[day,3])+","+String(d[day,4])+","+String(d[day,8])+","+String(d[day,9])+","+String(d[day,12]/max(1,d[day,2]))+","+String(100*d[day,13]/max(1,d[day,2]))+","+String(d[day,19])+","+String(d[day,21])+","+String(d[day,23]),"diario.csv");
          end for;
          for hour in 1:13 loop
            S.print(String(per)+","+nombre+","+String(k)+","+String(hour+6)+","+String(h[hour,1]/max(1,h[hour,5]))+","+String(h[hour,2]/max(1,h[hour,5]))+","+String(h[hour,3]/max(1,h[hour,5]))+","+String(h[hour,4]/max(1,h[hour,5])),"horario.csv");
          end for;
        end for;
      end for;
    end for;
    S.close("resumen.csv"); S.close("diario.csv"); S.close("horario.csv");
    ok:=true; S.print("SALON_63_OK");
  annotation(Inline=false);
  end estudio;

  model Control
    Real reloj(start=0,fixed=true);
    discrete Boolean ok;
  equation
    der(reloj)=1;
  algorithm
    when initial() then
      ok:=pruebas(); assert(ok,"control nativo"); S.print("SALON_CONTROL_OK");
    end when;
  end Control;

  model Estudio
    parameter Integer n=1 annotation(Evaluate=false);
    parameter Integer mesas[12]={2,2,2,4,0,0,0,0,0,0,0,0};
    Real reloj(start=0,fixed=true);
    discrete Boolean ok;
  equation
    der(reloj)=1;
  algorithm
    when initial() then
      ok:=estudio("registros.txt",n,mesas); assert(ok,"estudio nativo terminado");
    end when;
  end Estudio;
end Salon63;
