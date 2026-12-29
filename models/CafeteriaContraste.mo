within;
package CafeteriaContraste
  impure function leerPerfil
    input Integer nm;
    output Real perfil[nm];
  protected
    String lineas[:]=Modelica.Utilities.Streams.readFile("perfil_base.txt");
  algorithm
    assert(size(lineas,1)==nm,"Perfil de entrenamiento incompleto");
    for j in 1:nm loop
      perfil[j]:=Modelica.Utilities.Strings.scanReal(lineas[j]);
    end for;
  annotation(Inline=false);
  end leerPerfil;

  impure function ejecutar
    input Integer inicio;
    input Integer nd;
    input Integer nm;
    input Integer nh;
    input Integer nb;
    input Boolean base;
    output Boolean ok;
  protected
    Integer entra[nd,nm], sale[nd,nm], personal[nd,nm], stock[nd,nm], sinCierre[nd,nm];
    Integer entradaSensor[nd,nh], filaSensor[nd,nh], lecturas[nd,nh];
    Integer histDia[nd,nb], histHora[nh,nb], fuera;
    Real perfil[nm];
    Real pred[nm,2];
    Real errorQ, errorF, sesgoQ, q, v;
    Real totQ[3], totF[3], totSesgo[3], totSaldo[3];
    Real horaQ[3,nh], horaSesgo[3,nh], horaF[3,nh], horaReal[nh];
    Integer dias, a, z;
    String linea;
  algorithm
    (entra,sale,personal,stock,entradaSensor,filaSensor,lecturas,histDia,histHora,fuera,sinCierre):=
      CafeteriaPresente.leer(inicio,nd,nm,nh,nb);
    dias:=0;perfil:=fill(0.0,nm);
    for d in 1:nd loop
      if sum(entra[d,:])>0 then
        dias:=dias+1;
        perfil:=perfil+stock[d,:];
      end if;
    end for;
    assert(dias>0,"Sin dias de operacion con cierres");
    if base then
      perfil:=perfil/dias;
      for j in 1:nm loop
        Modelica.Utilities.Streams.print(String(perfil[j],significantDigits=16),"perfil_base.txt");
      end for;
      Modelica.Utilities.Streams.close("perfil_base.txt");
      Modelica.Utilities.Streams.print("BASE_CONGELADA_OK");
    else
      perfil:=leerPerfil(nm);
      totQ:=zeros(3);totF:=zeros(3);totSesgo:=zeros(3);totSaldo:=zeros(3);
      horaQ:=zeros(3,nh);horaSesgo:=zeros(3,nh);horaF:=zeros(3,nh);horaReal:=zeros(nh);
      Modelica.Utilities.Streams.print("familia,dia_relativo,MAE_pendientes,sesgo_pendientes,MAE_cierres_hora,saldo_final","contraste_dias.csv");
      for d in 1:nd loop
        if sum(entra[d,:])>0 then
          assert(sum(personal[d,:])>0,"Dia con trabajo sin turnos");
          for f in 1:3 loop
            if f==1 then pred:=CafeteriaPresente.simular(entra[d,:],personal[d,:],1,4.0,3.0);
            elseif f==2 then pred:=CafeteriaPresente.simular(entra[d,:],personal[d,:],2,3.0,3.0);
            else
              pred[:,1]:=perfil;pred[:,2]:=zeros(nm);
            end if;
            errorQ:=0;errorF:=0;sesgoQ:=0;
            for h in 1:nh loop
              a:=(h+6)*60+1;z:=(h+7)*60;
              q:=sum(abs(pred[j,1]-stock[d,j]) for j in a:z);
              v:=sum(pred[a:z,1])-sum(stock[d,a:z]);
              errorQ:=errorQ+q;sesgoQ:=sesgoQ+v;
              horaQ[f,h]:=horaQ[f,h]+q;horaSesgo[f,h]:=horaSesgo[f,h]+v;
              if f<3 then
                v:=abs(sum(pred[a:z,2])-sum(sale[d,a:z]));
                errorF:=errorF+v;horaF[f,h]:=horaF[f,h]+v;
              end if;
              if f==1 then horaReal[h]:=horaReal[h]+sum(stock[d,a:z]);end if;
            end for;
            totQ[f]:=totQ[f]+errorQ;totSesgo[f]:=totSesgo[f]+sesgoQ;
            totF[f]:=totF[f]+errorF;totSaldo[f]:=totSaldo[f]+pred[nm,1];
            linea:=String(f)+","+String(d)+","+String(errorQ/(nh*60))+","+String(sesgoQ/(nh*60))+","+String(if f<3 then errorF/nh else -1)+","+String(pred[nm,1]);
            Modelica.Utilities.Streams.print(linea,"contraste_dias.csv");
          end for;
        end if;
      end for;
      Modelica.Utilities.Streams.print("familia,MAE_pendientes,sesgo_pendientes,MAE_cierres_hora,saldo_final_medio","contraste_total.csv");
      Modelica.Utilities.Streams.print("familia,hora_inicio,pendientes_observados,MAE_pendientes,sesgo_pendientes,MAE_cierres","contraste_horas.csv");
      for f in 1:3 loop
        linea:=String(f)+","+String(totQ[f]/(dias*nh*60))+","+String(totSesgo[f]/(dias*nh*60))+","+String(if f<3 then totF[f]/(dias*nh) else -1)+","+String(totSaldo[f]/dias);
        Modelica.Utilities.Streams.print(linea,"contraste_total.csv");
        for h in 1:nh loop
          linea:=String(f)+","+String(h+6)+","+String(horaReal[h]/(dias*60))+","+String(horaQ[f,h]/(dias*60))+","+String(horaSesgo[f,h]/(dias*60))+","+String(if f<3 then horaF[f,h]/dias else -1);
          Modelica.Utilities.Streams.print(linea,"contraste_horas.csv");
        end for;
      end for;
      Modelica.Utilities.Streams.close("contraste_dias.csv");Modelica.Utilities.Streams.close("contraste_total.csv");Modelica.Utilities.Streams.close("contraste_horas.csv");
      Modelica.Utilities.Streams.print("EXAMEN_CON_CIERRE: "+String(sum(entra))+"; SIN_CIERRE: "+String(sum(sinCierre))+"; DIAS: "+String(dias));
      Modelica.Utilities.Streams.print("CAFETERIA_CONTRASTE_OK");
    end if;
    ok:=true;
  annotation(Inline=false);
  end ejecutar;
  model Contraste
    parameter Integer inicio=7 annotation(Evaluate=false);
    parameter Integer dias=14 annotation(Evaluate=false);
    parameter Integer minutos=1440 annotation(Evaluate=false);
    parameter Integer horas=13 annotation(Evaluate=false);
    parameter Integer bins=3601 annotation(Evaluate=false);
    parameter Boolean base=true annotation(Evaluate=false);
    Real reloj(start=0,fixed=true);
    discrete Boolean ok(start=false,fixed=false);
  algorithm
    when initial() then
      ok:=ejecutar(inicio,dias,minutos,horas,bins,base);
      assert(ok,"Contraste incompleto");
    end when;
  equation
    der(reloj)=1;
  end Contraste;
  annotation(uses(Modelica(version="4.0.0")));
end CafeteriaContraste;
