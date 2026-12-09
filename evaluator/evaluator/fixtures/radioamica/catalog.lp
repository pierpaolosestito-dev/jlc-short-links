catalog_program_id("radioamica-v1").

% CATALOG ASP — sostituire questo blocco per analizzare un altro catalogo.

% Interfaccia richiesta: alert(ID, Codice), alert_rule/1 e il costruttore

% del record virtuale generato per lo schema del catalogo.

valido_sede_istologia(S, I) :- snc_standard(I),
    S = ("Corteccia cerebrale" ; "Emisfero cerebrale destro" ; "Emisfero cerebrale sinistro" ;
         "Lobulo cerebrale frontale" ; "Lobulo cerebrale parietale" ; "Lobulo cerebrale temporale" ;
         "Lobulo cerebrale occipitale" ; "Talamo" ; "Ipotalamo" ; "Midollo allungato (bulbo)" ;
         "Ponte" ; "Cervelletto" ; "Regioni sottocorticali" ; "Sostanza bianca cerebrale").

valido_sede_istologia(S, I) :-
    S = ("Ghiandola pineale" ; "Ghiandole pineali"),
    I = ("Tessuto epiteliale" ; "Tessuto nervoso" ; "Tessuto connettivo" ; "Sangue").

valido_sede_istologia("Meningi", I) :-
    I = ("Tessuto connettivo" ; "Tessuto connettivo lasso" ; "Tessuto connettivo denso" ; "Tessuto epiteliale" ; "Sangue").

valido_sede_istologia("Fosse craniche anteriori, medie e posteriori", I) :-
    I = ("Tessuto osseo" ; "Tessuto osseo compatto" ; "Tessuto osseo spugnoso" ; "Tessuto cartilagineo" ; "Tessuto cartilagineo ialino" ; "Tessuto cartilagineo elastico" ; "Tessuto cartilagineo fibroso" ; "Tessuto connettivo" ; "Tessuto connettivo denso" ; "Tessuto connettivo lasso" ; "Tessuto muscolare" ; "Tessuto nervoso" ; "Sangue").

valido_sede_istologia("Nervi cranici", I) :-
    I = ("Tessuto nervoso" ; "Tessuto connettivo" ; "Tessuto connettivo lasso" ; "Tessuto connettivo denso" ; "Sangue").

alert(ID, "SEDE_ISTOLOGIA_NON_COMPATIBILI") :-
    patient(ID, _, Sede, Istologia, _, _, _, _, _, _, _, _, _, _),
    not valido_sede_istologia(Sede, Istologia).

alert(ID, "MISMATCH_T2_FALSE") :- patient(ID, _, _, _, false, _, true, _, _, _, _, _, _, _).

alert(ID, "MISMATCH_FLAIR_TRUE") :- patient(ID, _, _, _, _, true, true, _, _, _, _, _, _, _).

alert(ID, "IDH1_IDH2_ENTRAMBE_PRESENTI") :- patient(ID, _, _, _, _, _, _, _, _, _, true, true, _, _).

alert(ID, "IDH1_PRESENTE_ETA_MINORE_3") :- patient(ID, Eta, _, _, _, _, _, _, _, _, true, _, _, _), Eta < 3.

alert(ID, "IDH2_PRESENTE_ETA_MINORE_3") :- patient(ID, Eta, _, _, _, _, _, _, _, _, _, true, _, _), Eta < 3.

alert(ID, "ETA_MAGGIORE_120") :- patient(ID, Eta, _, _, _, _, _, _, _, _, _, _, _, _), Eta > 120.

alert(ID, "ETA_MINORE_0") :- patient(ID, Eta, _, _, _, _, _, _, _, _, _, _, _, _), Eta < 0.

alert(ID, "DIFFUSIONE_MAGGIORE_10") :- patient(ID, _, _, _, _, _, _, Diffusione, _, _, _, _, _, _), Diffusione > 10.

alert(ID, "DIFFUSIONE_MINORE_MENO_10") :- patient(ID, _, _, _, _, _, _, Diffusione, _, _, _, _, _, _), Diffusione < -10.

alert(ID, "PERFUSIONE_MAGGIORE_100") :- patient(ID, _, _, _, _, _, _, _, Perfusione, _, _, _, _, _), Perfusione > 100.

alert(ID, "PERFUSIONE_MINORE_MENO_100") :- patient(ID, _, _, _, _, _, _, _, Perfusione, _, _, _, _, _), Perfusione < -100.

alert(ID, "PERFUSIONE_MAGGIORE_50") :- patient(ID, _, _, _, _, _, _, _, Perfusione, _, _, _, _, _), Perfusione > 50.

alert(ID, "DIFFUSIONE_MINORE_0") :- patient(ID, _, _, _, _, _, _, Diffusione, _, _, _, _, _, _), Diffusione < 0.

alert(ID, "MISMATCH_IDH1_FALSE") :- patient(ID, _, _, _, _, _, true, _, _, _, false, _, _, _).

alert(ID, "MISMATCH_ATRX_FALSE") :- patient(ID, _, _, _, _, _, true, _, _, _, _, _, false, _).

alert(ID, "ATRX_TRUE_P53_FALSE") :- patient(ID, _, _, _, _, _, _, _, _, _, _, _, true, false).

patient(P, V1, V2, V3, V4, V5, V6, V7, V8, V9, V10, V11, V12, V13) :- vp(P), val(P,"eta",V1), val(P,"sede",V2), val(P,"istologia",V3), val(P,"t2",V4), val(P,"flair",V5), val(P,"mismatch",V6), val(P,"diffusione",V7), val(P,"perfusione",V8), val(P,"mgmt",V9), val(P,"idh1",V10), val(P,"idh2",V11), val(P,"atrx",V12), val(P,"p53",V13).
