within;
package BancoNativo
  constant Integer inicio=28800;
  constant Integer fin=43200;
  constant Integer N=fin-inicio;
  constant Integer maxAgentes=64;
  constant String encabezado="vru.line\tcall_id\tcustomer_id\tpriority\ttype\tdate\tvru_entry\tvru_exit\tvru_time\tq_start\tq_exit\tq_time\toutcome\tser_start\tser_exit\tser_time\tserver\tday.of.week";

  record Registro
    Integer dia;
    Integer resultado "1 servicio, 2 abandono, 0 phantom";
    Integer qi;
    Integer qf;
    Integer si;
    Integer sf;
    Integer agente "0 no identificado";
    Integer prioridad;
  end Registro;

  function campos
    input String linea;
    output String c[19];
  protected
    Integer p;
    Integer q;
    Integer l;
  algorithm
    p:=1;
    l:=Modelica.Utilities.Strings.length(linea);
    for i in 1:18 loop
      q:=Modelica.Utilities.Strings.find(linea,"\t",p);
      assert(q>=p,"TSV: se esperaban 19 campos (formato Berna con indice)");
      c[i]:=if q>p then Modelica.Utilities.Strings.substring(linea,p,q-1) else "";
      p:=q+1;
    end for;
    assert(Modelica.Utilities.Strings.find(linea,"\t",p)==0,"TSV: campos adicionales");
    c[19]:=if p<=l then Modelica.Utilities.Strings.substring(linea,p,l) else "";
  end campos;

  function entero
    input String s;
    output Integer v;
  protected
    Integer p;
  algorithm
    (v,p):=Modelica.Utilities.Strings.scanInteger(s);
    assert(p>Modelica.Utilities.Strings.length(s),"Entero incompleto");
  end entero;

  function hora
    input String s;
    output Integer t;
  protected
    Integer a;
    Integer b;
    Integer h;
    Integer m;
    Integer sec;
  algorithm
    a:=Modelica.Utilities.Strings.find(s,":");
    assert(a>1,"Hora sin separador");
    b:=Modelica.Utilities.Strings.find(s,":",a+1);
    assert(b>a+1,"Hora sin segundo separador");
    h:=entero(Modelica.Utilities.Strings.substring(s,1,a-1));
    m:=entero(Modelica.Utilities.Strings.substring(s,a+1,b-1));
    sec:=entero(Modelica.Utilities.Strings.substring(s,b+1,Modelica.Utilities.Strings.length(s)));
    assert(h>=0 and h<=23 and m>=0 and m<=59 and sec>=0 and sec<=59,"Hora fuera de rango");
    t:=3600*h+60*m+sec;
  end hora;

  function intervalo
    input String ini;
    input String termina;
    input String dur;
    output Integer a;
    output Integer b;
    output Boolean invalido;
  protected
    Integer segundos;
  algorithm
    a:=hora(ini);
    b:=hora(termina);
    segundos:=entero(dur);
    if b<a then b:=b+86400; end if;
    invalido:=a<>0 and (abs(b-a-segundos)>2 or segundos<0);
    if a==0 or invalido then
      a:=-1;
      b:=-1;
    end if;
  end intervalo;

  function diaLaboral
    input Integer mes;
    input Integer dia;
    output Boolean valido;
  protected
    constant Integer prev[12]={0,31,59,90,120,151,181,212,243,273,304,334};
    Integer sem;
  algorithm
    // 1999-01-01 fue viernes; 0 lunes, 6 domingo.
    sem:=mod(prev[mes]+dia-1+4,7);
    valido:=sem<=3 or sem==6;
  end diaLaboral;

  impure function leer
    input String ruta;
    input Integer mes;
    input Integer esperadas;
    output Registro r[esperadas];
    output Integer filas;
    output Integer qInvalidos;
    output Integer sInvalidos;
    output Integer agentes;
    output Integer phantom;
  protected
    String lineas[:]=Modelica.Utilities.Streams.readFile(ruta);
    String c[19];
    String nombres[maxAgentes]=fill("",maxAgentes);
    Integer fecha;
    Integer id;
    Integer qi;
    Integer qf;
    Integer si;
    Integer sf;
    Boolean mal;
    Integer estado;
    Integer prioridad;
    String nombre;
  algorithm
    assert(size(lineas,1)>1,"Archivo vacio");
    assert(lineas[1]==encabezado,"Encabezado distinto del formato Berna fijado");
    filas:=size(lineas,1)-1;
    assert(filas==esperadas,"Cantidad de filas distinta de referencia");
    // Cada elemento de r se asigna una vez en el bucle inferior.
    // Evitar fill(record, n): OMC 1.28 genera un helper C inexistente.
    qInvalidos:=0;
    sInvalidos:=0;
    agentes:=0;
    phantom:=0;
    for i in 1:filas loop
      c:=campos(lineas[i+1]);
      fecha:=entero(c[7]);
      assert(div(fecha,10000)==99 and mod(div(fecha,100),100)==mes,"Fecha fuera del mes");
      assert(mod(fecha,100)>=1 and mod(fecha,100)<=31,"Dia invalido");
      estado:=if c[14]=="AGENT" then 1 else if c[14]=="HANG" then 2 else 0;
      assert(estado<>0 or c[14]=="PHANTOM","Desenlace desconocido");
      if estado==0 then phantom:=phantom+1; end if;
      (qi,qf,mal):=intervalo(c[11],c[12],c[13]);
      if estado<>0 and mal then qInvalidos:=qInvalidos+1; end if;
      (si,sf,mal):=intervalo(c[15],c[16],c[17]);
      if estado==1 and mal then sInvalidos:=sInvalidos+1; end if;
      if estado<>1 then si:=-1;sf:=-1; end if;
      if estado==0 then qi:=-1;qf:=-1; end if;
      assert(qf<86400+inicio and sf<86400+inicio,"Intervalo nocturno llega a la ventana siguiente");
      id:=0;
      nombre:=c[18];
      if estado==1 and si>=0 and nombre<>"" and nombre<>"NO_SERVER" and nombre<>"NA" then
        for j in 1:agentes loop
          if nombres[j]==nombre then id:=j; end if;
        end for;
        if id==0 then
          agentes:=agentes+1;
          assert(agentes<=maxAgentes,"Demasiados agentes para el limite declarado");
          nombres[agentes]:=nombre;
          id:=agentes;
        end if;
      end if;
      prioridad:=entero(c[5]);
      r[i]:=Registro(mod(fecha,100),estado,qi,qf,si,sf,id,prioridad);
    end for;
  end leer;

  function libro
    input Registro r[:];
    input Integer mes;
    output Integer d[31,25];
  protected
    Integer qD[N+1];
    Integer sD[N+1];
    Integer aD[maxAgentes,N+1];
    Integer iniS[N];
    Integer iniQ[N];
    Integer durS[N];
    Integer durQ[N];
    Integer activo[maxAgentes];
    Integer Q;
    Integer B;
    Integer BconId;
    Integer distintos;
    Integer previo;
    Integer x;
    Integer y;
    Integer k;
    Integer a;
    Integer b;
  algorithm
    d:=fill(0,31,25);
    for dia in 1:31 loop
      if diaLaboral(mes,dia) then
        qD:=fill(0,N+1);sD:=fill(0,N+1);aD:=fill(0,maxAgentes,N+1);
        iniS:=fill(0,N);iniQ:=fill(0,N);durS:=fill(0,N);durQ:=fill(0,N);
        for j in 1:size(r,1) loop
          if r[j].dia==dia and r[j].resultado<>0 then
            a:=r[j].qi;b:=r[j].qf;
            if a>=0 then
              if a>=inicio and a<fin then d[dia,1]:=d[dia,1]+1; end if;
              if b>=inicio and b<fin then
                if r[j].resultado==1 then d[dia,2]:=d[dia,2]+1;
                else d[dia,3]:=d[dia,3]+1; end if;
              end if;
              if a<inicio and b>=inicio then d[dia,4]:=d[dia,4]+1; end if;
              if a<fin and b>=fin then d[dia,5]:=d[dia,5]+1; end if;
              x:=max(a,inicio);y:=min(b,fin);
              if y>x then qD[x-inicio+1]:=qD[x-inicio+1]+1;qD[y-inicio+1]:=qD[y-inicio+1]-1; end if;
            end if;
            a:=r[j].si;b:=r[j].sf;
            if a>=0 then
              if a>=inicio and a<fin then
                d[dia,6]:=d[dia,6]+1;
                d[dia,16]:=d[dia,16]+b-a;
                k:=a-inicio+1;
                iniS[k]:=iniS[k]+1;durS[k]:=durS[k]+b-a;
                if r[j].qi>=0 and r[j].qf>r[j].qi then
                  iniQ[k]:=iniQ[k]+1;durQ[k]:=durQ[k]+b-a;
                end if;
                if b-a<10 then d[dia,19]:=d[dia,19]+1; end if;
                if r[j].agente==0 then d[dia,21]:=d[dia,21]+1; end if;
                if r[j].prioridad>0 then d[dia,22]:=d[dia,22]+1; end if;
              end if;
              if b>=inicio and b<fin then d[dia,7]:=d[dia,7]+1; end if;
              if a<inicio and b>=inicio then d[dia,8]:=d[dia,8]+1; end if;
              if a<fin and b>=fin then d[dia,9]:=d[dia,9]+1; end if;
              x:=max(a,inicio);y:=min(b,fin);
              if y>x then
                sD[x-inicio+1]:=sD[x-inicio+1]+1;sD[y-inicio+1]:=sD[y-inicio+1]-1;
                if r[j].agente>0 then
                  aD[r[j].agente,x-inicio+1]:=aD[r[j].agente,x-inicio+1]+1;
                  aD[r[j].agente,y-inicio+1]:=aD[r[j].agente,y-inicio+1]-1;
                end if;
              end if;
            end if;
          end if;
        end for;
        Q:=0;B:=0;activo:=fill(0,maxAgentes);previo:=d[dia,4];
        for t in 1:N loop
          Q:=Q+qD[t];B:=B+sD[t];
          assert(Q>=0 and B>=0,"Stock negativo");
          BconId:=0;distintos:=0;
          for ag in 1:maxAgentes loop
            activo[ag]:=activo[ag]+aD[ag,t];
            assert(activo[ag]>=0,"Ocupacion negativa");
            BconId:=BconId+activo[ag];
            if activo[ag]>0 then distintos:=distintos+1; end if;
          end for;
          assert(distintos<=BconId and BconId<=B,"Ocupacion por agente incompatible");
          d[dia,12]:=d[dia,12]+Q;d[dia,13]:=d[dia,13]+B;
          if Q>0 then
            d[dia,11]:=d[dia,11]+1;d[dia,14]:=d[dia,14]+B;
            d[dia,23]:=d[dia,23]+distintos;d[dia,24]:=d[dia,24]+BconId-distintos;
            d[dia,25]:=d[dia,25]+B-BconId;
          else
            d[dia,20]:=d[dia,20]+B;
          end if;
          // Convencion: comienza con fila si tenia espera positiva o si habia fila justo antes.
          if previo>0 then
            d[dia,15]:=d[dia,15]+iniS[t];d[dia,17]:=d[dia,17]+durS[t];
            d[dia,18]:=d[dia,18]+iniS[t]-iniQ[t];
          else
            d[dia,15]:=d[dia,15]+iniQ[t];d[dia,17]:=d[dia,17]+durQ[t];
          end if;
          previo:=Q;
        end for;
        assert(Q+qD[N+1]==0 and B+sD[N+1]==0,"No cierran intervalos recortados");
        assert(d[dia,4]+d[dia,1]-d[dia,2]-d[dia,3]==d[dia,5],"Balance de cola");
        assert(d[dia,8]+d[dia,6]-d[dia,7]==d[dia,9],"Balance de servicio");
        assert(d[dia,14]+d[dia,20]==d[dia,13],"Balance de exposicion");
        assert(d[dia,23]+d[dia,24]+d[dia,25]==d[dia,14],"Balance de identidad de agentes");
      end if;
    end for;
  end libro;

  impure function auditar
    input String archivo;
    input Integer mes;
    input Integer esperadas;
    input String salida;
    input Integer minServicios=100;
    output Boolean ok;
    output Real resumen[12];
  protected
    Registro r[esperadas];
    Integer filas;
    Integer qMal;
    Integer sMal;
    Integer agentes;
    Integer phantom;
    Integer d[31,25];
    Integer total[25];
    Integer dias;
    String linea;
  algorithm
    (r,filas,qMal,sMal,agentes,phantom):=leer(archivo,mes,esperadas);
    assert(filas==esperadas,"Cantidad de filas distinta de referencia");
    d:=libro(r,mes);
    total:=fill(0,25);dias:=0;
    Modelica.Utilities.Streams.print("dia,entradasQ,servQ,abandQ,Q0,Q1,iniciosS,finS,B0,B1,reservado,segQ,personaSegQ,ocupacionSeg,ocupacionConQ,iniciosConQ,durS,durConQ,directasConQ,breves,ocupacionSinQ,sinAgente,prioridadPos,agentesDistintosConQ,solapamientosConQ,sinIdentidadConQ",salida);
    for dia in 1:31 loop
      if d[dia,6]>0 or d[dia,1]>0 then
        linea:=String(dia);
        for j in 1:25 loop linea:=linea+","+String(d[dia,j]); end for;
        Modelica.Utilities.Streams.print(linea,salida);
      end if;
      if d[dia,6]>=minServicios then
        dias:=dias+1;total:=total+d[dia,:];
      end if;
    end for;
    assert(dias>0 and total[11]>0 and total[15]>0 and total[6]>0,"Muestra congestion insuficiente");
    resumen:={dias,total[6],total[16]/(60.0*total[6]),60.0*total[15]/total[11],
              total[14]/(1.0*total[11]),total[17]/(60.0*total[15]),
              total[23]/(1.0*total[11]),total[24]/(1.0*total[11]),
              total[25]/(1.0*total[11]),total[18]/(1.0*total[15]),
              total[19]/(1.0*total[6]),total[12]/(1.0*N*dias)};
    Modelica.Utilities.Streams.print("filas="+String(filas)+" phantom="+String(phantom)+" qInvalidos="+String(qMal)+" sInvalidos="+String(sMal)+" agentesCodificados="+String(agentes));
    Modelica.Utilities.Streams.close(salida);
    ok:=true;
  end auditar;

  model Auditoria
    parameter String archivo="January.txt";
    parameter Integer mes=1;
    parameter Integer esperadas=31599;
    parameter String salida="enero.csv";
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false, fixed=false);
    discrete Real resumen[12](each start=0, each fixed=false);
  algorithm
    when initial() then
    (ok,resumen):=auditar(archivo,mes,esperadas,salida);
    assert(ok,"Auditoria incompleta");
    Modelica.Utilities.Streams.print("dias,servicios,duracionMin,iniciosPorMinConQ,ocupacionConQ,duracionConQMin,agentesDistintosConQ,solapamientoConQ,sinIdentidadConQ,fraccionDirectasConQ,fraccionBreves,colaMedia");
    Modelica.Utilities.Streams.print(String(resumen[1])+","+String(resumen[2])+","+String(resumen[3])+","+String(resumen[4])+","+String(resumen[5])+","+String(resumen[6])+","+String(resumen[7])+","+String(resumen[8])+","+String(resumen[9])+","+String(resumen[10])+","+String(resumen[11])+","+String(resumen[12]));
    end when;
  equation
    der(reloj)=1;
  end Auditoria;

  function prueba
    output Boolean ok;
  protected
    Registro r[3];
    Integer d[31,25];
  algorithm
    assert(hora("8:00:15")==28815 and hora("0:00:00")==0,"Parser de horas");
    r:={Registro(3,1,28790,28840,28840,28940,1,0),
        Registro(3,2,28820,29110,-1,-1,0,0),
        Registro(3,1,-1,-1,28860,28900,1,1)};
    d:=libro(r,1);
    assert(d[3,1]==1 and d[3,2]==1 and d[3,3]==1 and d[3,4]==1 and d[3,5]==0,"Prueba balance Q");
    assert(d[3,6]==2 and d[3,7]==2 and d[3,13]==140,"Prueba balance B");
    assert(d[3,11]==310 and d[3,12]==330,"Prueba exposicion");
    assert(d[3,14]==140 and d[3,23]==100 and d[3,24]==40 and d[3,25]==0,"Prueba identidad y solapamiento");
    ok:=true;
  end prueba;

  model Control
    Real reloj(start=0,fixed=true);
  algorithm
    when initial() then
      assert(prueba(),"Prueba fallida");
      Modelica.Utilities.Streams.print("CONTROL_NATIVO_OK");
    end when;
  equation
    der(reloj)=1;
  end Control;

  impure function comparar
    input Integer meses[:];
    input String archivos[size(meses,1)];
    input Integer filas[size(meses,1)];
    output Boolean ok;
    output Real matriz[size(meses,1),12];
  protected
    Real r[12];
    Boolean valido;
    Real tasa;
    Real duracion;
    Real ocupacion;
    Real residuo;
    String csv="comparacion.csv";
    String linea;
  algorithm
    Modelica.Utilities.Streams.print("mes,dias,servicios,duracionMin,iniciosPorMinConQ,ocupacionConQ,duracionConQMin,agentesDistintosConQ,solapamientoConQ,sinIdentidadConQ,fraccionDirectasConQ,fraccionBreves,colaMedia,razonTasa,razonDuracion,razonOcupacion,razonResidual",csv);
    for i in 1:size(meses,1) loop
      (valido,r):=auditar(archivos[i],meses[i],filas[i],"diario_"+String(meses[i])+".csv");
      assert(valido,"Mes incompleto");
      matriz[i,:]:=r;
      tasa:=r[4]/matriz[1,4];
      duracion:=r[6]/matriz[1,6];
      ocupacion:=r[5]/matriz[1,5];
      residuo:=tasa*duracion/ocupacion;
      assert(abs(tasa-ocupacion/duracion*residuo)<1e-9,"Identidad de razones");
      linea:=String(meses[i]);
      for j in 1:12 loop linea:=linea+","+String(r[j],significantDigits=10); end for;
      linea:=linea+","+String(tasa,significantDigits=10)+","+String(duracion,significantDigits=10)+","+String(ocupacion,significantDigits=10)+","+String(residuo,significantDigits=10);
      Modelica.Utilities.Streams.print(linea,csv);
    end for;
    Modelica.Utilities.Streams.close(csv);
    ok:=true;
  end comparar;

  model Comparacion
    parameter Integer meses[:]={1,3,4,5};
    parameter String archivos[size(meses,1)]={"January.txt","March.txt","April.txt","May.txt"};
    parameter Integer filas[size(meses,1)]={31599,38801,32036,39553};
    discrete Boolean ok(start=false,fixed=false);
    discrete Real matriz[size(meses,1),12](each start=0,each fixed=false);
    Real reloj(start=0,fixed=true);
  algorithm
    when initial() then
      (ok,matriz):=comparar(meses,archivos,filas);
      assert(ok,"Comparacion incompleta");
      Modelica.Utilities.Streams.print("COMPARACION_NATIVA_OK");
    end when;
  equation
    der(reloj)=1;
  end Comparacion;
  model EneroAbril
    extends Comparacion(meses={1,4},archivos={"January.txt","April.txt"},filas={31599,32036});
  end EneroAbril;
  annotation(uses(Modelica(version="4.0.0")));
end BancoNativo;
