within;
package BancoResiduos
  constant Integer ini=25200;
  constant Integer fin=43200;
  constant Integer Bins=10;
  // 42: salidas guardadas; mes,dia,aband_obs,aband_global,aband_tipo,inicios_obs,inicios_global.
  // Notebook blob 7c4e676b285bf5fd5a1d749dc358e4f8d1475bac.
  constant Real ref42[61,7]=[
      1,10,68,1.557045306,1.824980312,454,520.4429547;
      1,13,69,32.52239793,10.61696773,285,329.4776021;
      1,14,97,25.18367318,27.50690319,404,478.8163268;
      1,17,36,15.29785559,23.42704406,432,453.7021444;
      1,18,57,25.41899011,32.38775389,410,443.5810099;
      1,19,71,19.52202114,24.37403421,383,438.4779789;
      1,20,47,13.01252987,14.65117702,366,401.9874701;
      1,21,103,18.53761415,19.53809403,377,462.4623858;
      1,24,21,2.486720954,2.555965011,349,368.513279;
      1,25,8,3.664687681,3.50918932,357,361.3353123;
      1,26,5,0.5929147483,0.295096307,334,338.4070853;
      1,27,23,2.243049243,2.627701607,315,335.7569508;
      1,28,33,7.787630246,6.965496204,333,358.2123698;
      1,31,34,1.939322091,1.071356477,329,361.0606779;
      3,8,144,11.56253681,16.93730794,324,459.4374632;
      3,9,68,12.46624021,6.956233277,352,408.5337598;
      3,10,167,46.77434508,45.99904567,404,527.2256549;
      3,11,248,123.6694315,100.046479,426,551.1333062;
      3,14,184,79.62049777,66.78217771,388,491.4271762;
      3,15,142,123.9612343,118.1206313,412,426.1568806;
      3,16,110,34.61850223,28.854036,368,444.3814978;
      3,17,78,17.41274086,16.24049551,339,400.5872591;
      3,18,163,42.92021135,45.89208842,333,458.0797887;
      3,21,243,98.12120727,92.08610799,359,509.3159051;
      3,22,133,59.8480669,57.95540092,321,399.1519331;
      3,23,172,55.37119438,51.72003564,333,448.0086993;
      3,24,229,34.72258191,33.78579413,216,413.8871863;
      3,25,127,78.51060918,71.1854089,340,384.5336875;
      3,28,107,76.43918612,61.03972996,383,415.6927978;
      3,29,77,57.77161382,51.67761684,398,419.2283862;
      3,30,104,60.46939505,65.43656777,384,426.5306049;
      3,31,93,38.46615027,21.38637508,330,383.5338497;
      4,13,163,34.85260986,40.65482007,354,484.1473901;
      4,14,125,31.86316762,31.88079762,351,449.5586116;
      4,15,90,13.79645745,11.67532147,339,419.2035425;
      4,18,83,66.60313657,53.87692184,424,452.3968634;
      4,19,60,13.94908329,12.47684328,358,404.5091658;
      4,20,28,21.58561947,10.44102842,349,356.4143805;
      4,22,170,67.7768233,70.40172736,379,481.226282;
      4,25,92,33.44046343,37.50397441,358,418.3553749;
      4,26,43,8.100720242,10.50007027,380,417.8992798;
      4,27,34,7.840757187,13.60633993,361,389.1592428;
      4,28,107,49.90617419,53.21947519,416,476.0938258;
      4,29,77,11.06881351,11.83635758,374,441.9311865;
      5,9,158,42.58769212,44.03899938,392,509.4123079;
      5,10,151,29.73387351,25.78704047,387,512.7615412;
      5,11,115,48.87022608,44.90100516,426,492.4110557;
      5,12,61,23.43090101,19.96957862,409,453.2616615;
      5,13,46,8.51081017,8.945431002,394,431.4891898;
      5,16,105,48.46560311,49.65290164,432,489.4075986;
      5,17,127,305.2792478,297.9372376,445,277.7207522;
      5,18,146,26.77894138,32.49744756,371,495.0809016;
      5,19,120,21.64042422,23.98787891,353,455.4881862;
      5,20,28,4.785350323,0.9142717598,327,351.2146497;
      5,23,137,44.47116267,43.7420828,389,486.5288373;
      5,24,117,41.16277422,46.27765745,383,460.1645234;
      5,25,70,65.39006684,66.20952121,457,461.6099332;
      5,26,40,21.48442523,24.36483364,383,403.5155748;
      5,27,37,11.40689564,25.49040823,404,432.5931044;
      5,30,79,18.53282415,13.35128636,408,470.4671759;
      5,31,67,12.02199246,7.098317688,393,448.9780075];

  function previos
    input Boolean inc[31];
    input Integer dia;
    output Boolean prev[31];
    output Integer n;
  algorithm
    prev:=fill(false,31);n:=0;
    for d in dia-1:-1:1 loop
      if inc[d] and n<5 then prev[d]:=true;n:=n+1;end if;
    end for;
  end previos;

  impure function diario
    input BancoNativo.Registro r[:];
    input Integer dia;
    input Integer segundos;
    output Integer Q[segundos];
    output Integer B[segundos];
    output Real cap[Bins];
    output Integer ab;
    output Integer expo;
    output Integer serv;
  protected
    Integer qD[segundos+1];
    Integer bD[segundos+1];
    Integer a;
    Integer z;
    Integer x;
    Integer y;
    Integer q;
    Integer b;
    Integer k;
  algorithm
    assert(segundos==fin-ini,"Horizonte");
    qD:=fill(0,segundos+1);bD:=fill(0,segundos+1);
    cap:=fill(0.0,Bins);ab:=0;expo:=0;serv:=0;
    for j in 1:size(r,1) loop
      if r[j].dia==dia and r[j].resultado<>0 then
        a:=r[j].qi;z:=r[j].qf;
        if a>=0 and z>a then
          x:=max(a,ini);y:=min(z,fin);
          if y>x then qD[x-ini+1]:=qD[x-ini+1]+1;qD[y-ini+1]:=qD[y-ini+1]-1;end if;
          if r[j].resultado==2 and z>=ini and z<fin then ab:=ab+1;end if;
        end if;
        if r[j].resultado==1 and r[j].si>=0 then
          a:=r[j].si;z:=r[j].sf;
          x:=max(a,ini);y:=min(z,fin);
          if y>x then bD[x-ini+1]:=bD[x-ini+1]+1;bD[y-ini+1]:=bD[y-ini+1]-1;end if;
          if a>=ini and a<fin then serv:=serv+1;end if;
        end if;
      end if;
    end for;
    q:=0;b:=0;
    for i in 1:segundos loop
      q:=q+qD[i];b:=b+bD[i];
      assert(q>=0 and b>=0,"Stock negativo");
      Q[i]:=q;B[i]:=b;expo:=expo+q;
      k:=div(i-1,1800)+1;cap[k]:=max(cap[k],b);
    end for;
    assert(q+qD[segundos+1]==0 and b+bD[segundos+1]==0,"Balance observado");
  annotation(Inline=false);
  end diario;

  function brechas
    input Integer Q[:];
    input Integer B[size(Q,1)];
    input Real pasado[:];
    input Real actual[size(pasado,1)];
    input Integer tamBloque;
    output Real v[8] "segundos Q>0, brecha >=1 pasada, actual, Q exposición con brecha pasada/actual, rachas max pasada/actual, segundos que B supera proxy pasado";
  protected
    Integer h;
    Integer rp;
    Integer ra;
    Boolean p;
    Boolean a;
  algorithm
    assert(size(Q,1)==size(pasado,1)*tamBloque,"Dimensiones");
    v:=fill(0.0,8);rp:=0;ra:=0;
    for i in 1:size(Q,1) loop
      h:=div(i-1,tamBloque)+1;
      if B[i]>pasado[h]+1e-9 then v[8]:=v[8]+1;end if;
      p:=Q[i]>0 and pasado[h]-B[i]>=1-1e-9;
      a:=Q[i]>0 and actual[h]-B[i]>=1-1e-9;
      if Q[i]>0 then v[1]:=v[1]+1;end if;
      if p then v[2]:=v[2]+1;v[4]:=v[4]+Q[i];rp:=rp+1;else rp:=0;end if;
      if a then v[3]:=v[3]+1;v[5]:=v[5]+Q[i];ra:=ra+1;else ra:=0;end if;
      v[6]:=max(v[6],rp);v[7]:=max(v[7],ra);
    end for;
    assert(v[2]<=v[1] and v[3]<=v[1],"Subconjuntos");
  end brechas;

  function prueba
    output Boolean ok;
  protected
    Real v[8];
  algorithm
    v:=brechas({1,2,0,3},{1,2,2,0},{2.0},{3.0},4);
    assert(v[1]==3 and v[2]==2 and v[3]==3 and v[4]==4 and v[5]==6 and v[6]==1 and v[7]==2 and v[8]==0,"Control brechas");
    ok:=true;
  end prueba;

  impure function mes
    input String archivo;
    input Integer mm;
    input Integer filas;
    input Integer segundos;
    input Boolean abandono;
    input String out;
    output Integer dias;
  protected
    BancoNativo.Registro r[filas];
    Integer nf;
    Integer qi;
    Integer si;
    Integer ag;
    Integer ph;
    Integer Q[segundos];
    Integer B[segundos];
    Real cap[Bins];
    Real cap5[Bins];
    Integer ab;
    Integer expo;
    Integer serv;
    Integer ab5;
    Integer expo5;
    Real tasa;
    Real esperado;
    Integer np;
    Boolean inc[31];
    Boolean prev[31];
    Integer ix;
    Real v[8];
    Real dato[12];
    Real tot[12];
    String linea;
  algorithm
    (r,nf,qi,si,ag,ph):=BancoNativo.leer(archivo,mm,filas);
    inc:=BancoDuracion.seleccion(r,mm);
    dias:=0;tot:=fill(0.0,12);
    for d in 1:31 loop
      if inc[d] then
        (prev,np):=previos(inc,d);
        if np==5 then
          ix:=0;
          for j in 1:size(ref42,1) loop
            if ref42[j,1]==mm and ref42[j,2]==d then ix:=j;end if;
          end for;
          assert(ix>0,"Dia no coincide con 42");
          cap5:=fill(0.0,Bins);ab5:=0;expo5:=0;
          for p in 1:31 loop
            if prev[p] then
              (Q,B,cap,ab,expo,serv):=diario(r,p,segundos);
              cap5:=cap5+cap/5.0;ab5:=ab5+ab;expo5:=expo5+expo;
            end if;
          end for;
          (Q,B,cap,ab,expo,serv):=diario(r,d,segundos);
          assert(ab==ref42[ix,3] and serv==ref42[ix,6],"Conteos no coinciden con 42");
          tasa:=if expo5>0 then ab5/(1.0*expo5) else 0;
          esperado:=tasa*expo;
          if abandono then
            dato:={ab,ref42[ix,4],ref42[ix,5],esperado,ab-esperado,esperado-ref42[ix,4],ab-ref42[ix,4],expo,ab5,expo5,serv,ref42[ix,7]};
            assert(abs(dato[5]+dato[6]-dato[7])<1e-6,"Descomposicion de residuo");
          else
            v:=brechas(Q,B,cap5,cap,1800);
            dato:={v[1],v[2],v[3],v[4],v[5],v[6],v[7],v[8],expo,serv,ref42[ix,7],ref42[ix,7]-serv};
          end if;
          linea:=String(mm)+","+String(d);
          for k in 1:12 loop linea:=linea+","+String(dato[k],significantDigits=10);end for;
          Modelica.Utilities.Streams.print(linea,out+"_dias.csv");
          if abandono then
            tot:=tot+dato;
          else
            for k in 1:12 loop
              tot[k]:=if k==6 or k==7 then max(tot[k],dato[k]) else tot[k]+dato[k];
            end for;
          end if;
          dias:=dias+1;
        end if;
      end if;
    end for;
    assert(dias>0,"Sin dias");
    linea:=String(mm)+","+String(dias);
    for k in 1:12 loop linea:=linea+","+String(tot[k],significantDigits=10);end for;
    Modelica.Utilities.Streams.print(linea,out+"_resumen.csv");
  annotation(Inline=false);
  end mes;

  impure function ejecutar
    input Boolean abandono;
    output Boolean ok;
  protected
    constant Integer meses[4]={1,3,4,5};
    constant Integer filas[4]={31599,38801,32036,39553};
    constant String archivos[4]={"January.txt","March.txt","April.txt","May.txt"};
    String out;
    String cab;
    Integer n;
    Integer total;
  algorithm
    assert(prueba(),"Control");
    Modelica.Utilities.Streams.print("RESIDUOS_CONTROL_OK");
    out:=if abandono then "abandono" else "capacidad";
    cab:=if abandono then "aband_obs,aband_global42,aband_tipo42,esperado_Qobs,residuo_tasa,brecha_exposicion_dinamica,residuo_total,expo_obs,ab5_sum,expo5_sum,inicios_obs,inicios_global42" else "qpositiva_s,brecha_pasado_s,brecha_actual_s,expo_brecha_pasado,expo_brecha_actual,max_racha_pasado_s,max_racha_actual_s,ocupacion_supera_pasado_s,expo_total,inicios_obs,inicios_global42,exceso_inicios42";
    Modelica.Utilities.Streams.print("mes,dia,"+cab,out+"_dias.csv");
    Modelica.Utilities.Streams.print("mes,dias,"+cab,out+"_resumen.csv");
    total:=0;
    for j in 1:4 loop
      Modelica.Utilities.Streams.print("RESIDUOS_MES "+String(meses[j]));
      n:=mes(archivos[j],meses[j],filas[j],fin-ini,abandono,out);total:=total+n;
    end for;
    assert(total==61,"Cobertura del 42");
    Modelica.Utilities.Streams.close(out+"_dias.csv");
    Modelica.Utilities.Streams.close(out+"_resumen.csv");
    ok:=true;
    Modelica.Utilities.Streams.print("RESIDUOS_NATIVO_OK");
  end ejecutar;

  model Abandono
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ejecutar(true);assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end Abandono;
  model Capacidad
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then ok:=ejecutar(false);assert(ok,"Incompleto");end when;
  equation
    der(reloj)=1;
  end Capacidad;
  annotation(uses(Modelica(version="4.0.0")));
end BancoResiduos;
