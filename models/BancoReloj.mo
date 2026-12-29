within;
package BancoReloj
  constant Integer comienzo=28800;
  constant Integer fin=43200;

  function tiempos
    input BancoNativo.Registro r[:];
    input Integer proxy[size(r,1)];
    input Integer salida[size(r,1)];
    input Integer destino[size(r,1)];
    input Boolean incluir[31];
    output Real res[2,11] "total, proxyValido, salidaValida, errorMedio, absMedio, dentro2,10,60, salidaAbsMedio, salidaDentro2, sinProxy";
  protected
    Integer g;
    Integer e;
  algorithm
    res:=fill(0.0,2,11);
    for j in 1:size(r,1) loop
      if incluir[r[j].dia] and r[j].resultado<>0 and destino[j]>=comienzo and destino[j]<fin then
        g:=if r[j].qi>=0 and r[j].qf>r[j].qi then 1 else 2;
        res[g,1]:=res[g,1]+1;
        if proxy[j]>=0 then
          e:=proxy[j]-destino[j];res[g,2]:=res[g,2]+1;
          res[g,4]:=res[g,4]+e;res[g,5]:=res[g,5]+abs(e);
          if abs(e)<=2 then res[g,6]:=res[g,6]+1;end if;
          if abs(e)<=10 then res[g,7]:=res[g,7]+1;end if;
          if abs(e)<=60 then res[g,8]:=res[g,8]+1;end if;
        else
          res[g,11]:=res[g,11]+1;
        end if;
        if salida[j]>=0 then
          e:=salida[j]-destino[j];res[g,3]:=res[g,3]+1;
          res[g,9]:=res[g,9]+abs(e);
          if abs(e)<=2 then res[g,10]:=res[g,10]+1;end if;
        end if;
      end if;
    end for;
    for g in 1:2 loop
      assert(res[g,1]==res[g,2]+res[g,11],"Balance de registros");
      if res[g,2]>0 then
        for k in 4:8 loop res[g,k]:=res[g,k]/res[g,2];end for;
      else
        for k in 4:8 loop res[g,k]:=-1;end for;
      end if;
      if res[g,3]>0 then
        res[g,9]:=res[g,9]/res[g,3];res[g,10]:=res[g,10]/res[g,3];
      else
        res[g,9]:=-1;res[g,10]:=-1;
      end if;
    end for;
  end tiempos;


  impure function mesBanco
    input String archivo;
    input Integer mes;
    input Integer filas;
    output Real res[2,11];
  protected
    BancoNativo.Registro r[filas];
    String lineas[:]=Modelica.Utilities.Streams.readFile(archivo);
    String c[19];
    Integer proxy[filas];
    Integer salida[filas];
    Integer destino[filas];
    Integer a;
    Integer b;
    Integer d;
    Integer nf;
    Integer qi;
    Integer si;
    Integer agentes;
    Integer phantom;
    Boolean incluir[31];
  algorithm
    (r,nf,qi,si,agentes,phantom):=BancoNativo.leer(archivo,mes,filas);
    assert(size(lineas,1)==filas+1 and nf==filas,"Alineacion VRU");
    incluir:=BancoDuracion.seleccion(r,mes);
    for j in 1:filas loop
      c:=BancoNativo.campos(lineas[j+1]);
      a:=BancoNativo.hora(c[8]);b:=BancoNativo.hora(c[9]);d:=BancoNativo.entero(c[10]);
      proxy[j]:=if a>0 and d>=0 then a+d else -1;
      salida[j]:=if b>0 then (if b<a then b+86400 else b) else -1;
      destino[j]:=if r[j].qi>=0 then r[j].qi else if r[j].resultado==1 then r[j].si else -1;
    end for;
    res:=tiempos(r,proxy,salida,destino,incluir);
  end mesBanco;

  impure function ejecutar
    output Boolean ok;
  protected
    constant Integer meses[4]={1,3,4,5};
    constant Integer filas[4]={31599,38801,32036,39553};
    constant String archivos[4]={"January.txt","March.txt","April.txt","May.txt"};
    Real tr[2,11];
    String linea;
  algorithm
    Modelica.Utilities.Streams.print("mes,grupo,total,proxyValido,salidaValida,errorMedio_s,absMedio_s,dentro2,dentro10,dentro60,salidaAbsMedio_s,salidaDentro2,sinProxy","reloj_vru.csv");
    for j in 1:4 loop
      Modelica.Utilities.Streams.print("RELOJ_MES "+String(meses[j]));
      tr:=mesBanco(archivos[j],meses[j],filas[j]);
      for g in 1:2 loop
        assert(tr[g,1]>0 and tr[g,1]==tr[g,2]+tr[g,11],"Cobertura VRU");
        linea:=String(meses[j])+","+String(g);
        for k in 1:11 loop linea:=linea+","+String(tr[g,k],significantDigits=10);end for;
        Modelica.Utilities.Streams.print(linea,"reloj_vru.csv");
      end for;
    end for;
    Modelica.Utilities.Streams.close("reloj_vru.csv");
    ok:=true;
    Modelica.Utilities.Streams.print("RELOJ_CONTROL_OK");
    Modelica.Utilities.Streams.print("RELOJ_NATIVO_OK");
  end ejecutar;

  model RelojVru
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ejecutar();assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end RelojVru;
  annotation(uses(Modelica(version="4.0.0")));
end BancoReloj;
