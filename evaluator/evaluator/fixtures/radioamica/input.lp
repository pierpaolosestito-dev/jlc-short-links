snc_standard("Tessuto nervoso").
snc_standard("Tessuto connettivo").
snc_standard("Tessuto connettivo lasso").
snc_standard("Tessuto connettivo denso").
snc_standard("Sangue").
alert_rule("SEDE_ISTOLOGIA_NON_COMPATIBILI").
alert_rule("MISMATCH_T2_FALSE").
alert_rule("MISMATCH_FLAIR_TRUE").
alert_rule("IDH1_IDH2_ENTRAMBE_PRESENTI").
alert_rule("IDH1_PRESENTE_ETA_MINORE_3").
alert_rule("IDH2_PRESENTE_ETA_MINORE_3").
alert_rule("ETA_MAGGIORE_120").
alert_rule("ETA_MINORE_0").
alert_rule("DIFFUSIONE_MAGGIORE_10").
alert_rule("DIFFUSIONE_MINORE_MENO_10").
alert_rule("PERFUSIONE_MAGGIORE_100").
alert_rule("PERFUSIONE_MINORE_MENO_100").
alert_rule("PERFUSIONE_MAGGIORE_50").
alert_rule("DIFFUSIONE_MINORE_0").
alert_rule("MISMATCH_IDH1_FALSE").
alert_rule("MISMATCH_ATRX_FALSE").
alert_rule("ATRX_TRUE_P53_FALSE").
alert_field("SEDE_ISTOLOGIA_NON_COMPATIBILI", "sede").
alert_field("SEDE_ISTOLOGIA_NON_COMPATIBILI", "istologia").
alert_field("MISMATCH_T2_FALSE", "t2").
alert_field("MISMATCH_T2_FALSE", "mismatch").
alert_field("MISMATCH_FLAIR_TRUE", "flair").
alert_field("MISMATCH_FLAIR_TRUE", "mismatch").
alert_field("IDH1_IDH2_ENTRAMBE_PRESENTI", "idh1").
alert_field("IDH1_IDH2_ENTRAMBE_PRESENTI", "idh2").
alert_field("IDH1_PRESENTE_ETA_MINORE_3", "eta").
alert_field("IDH1_PRESENTE_ETA_MINORE_3", "idh1").
alert_field("IDH2_PRESENTE_ETA_MINORE_3", "eta").
alert_field("IDH2_PRESENTE_ETA_MINORE_3", "idh2").
alert_field("ETA_MAGGIORE_120", "eta").
alert_field("ETA_MINORE_0", "eta").
alert_field("DIFFUSIONE_MAGGIORE_10", "diffusione").
alert_field("DIFFUSIONE_MINORE_MENO_10", "diffusione").
alert_field("PERFUSIONE_MAGGIORE_100", "perfusione").
alert_field("PERFUSIONE_MINORE_MENO_100", "perfusione").
alert_field("PERFUSIONE_MAGGIORE_50", "perfusione").
alert_field("DIFFUSIONE_MINORE_0", "diffusione").
alert_field("MISMATCH_IDH1_FALSE", "mismatch").
alert_field("MISMATCH_IDH1_FALSE", "idh1").
alert_field("MISMATCH_ATRX_FALSE", "mismatch").
alert_field("MISMATCH_ATRX_FALSE", "atrx").
alert_field("ATRX_TRUE_P53_FALSE", "atrx").
alert_field("ATRX_TRUE_P53_FALSE", "p53").
field("eta").
field("sede").
field("istologia").
field("t2").
field("flair").
field("mismatch").
field("diffusione").
field("perfusione").
field("mgmt").
field("idh1").
field("idh2").
field("atrx").
field("p53").
syntactic_field("SEDE_ISTOLOGIA_NON_COMPATIBILI","istologia").
syntactic_field("SEDE_ISTOLOGIA_NON_COMPATIBILI","sede").
syntactic_field("MISMATCH_T2_FALSE","mismatch").
syntactic_field("MISMATCH_T2_FALSE","t2").
syntactic_field("MISMATCH_FLAIR_TRUE","flair").
syntactic_field("MISMATCH_FLAIR_TRUE","mismatch").
syntactic_field("IDH1_IDH2_ENTRAMBE_PRESENTI","idh1").
syntactic_field("IDH1_IDH2_ENTRAMBE_PRESENTI","idh2").
syntactic_field("IDH1_PRESENTE_ETA_MINORE_3","eta").
syntactic_field("IDH1_PRESENTE_ETA_MINORE_3","idh1").
syntactic_field("IDH2_PRESENTE_ETA_MINORE_3","eta").
syntactic_field("IDH2_PRESENTE_ETA_MINORE_3","idh2").
syntactic_field("ETA_MAGGIORE_120","eta").
syntactic_field("ETA_MINORE_0","eta").
syntactic_field("DIFFUSIONE_MAGGIORE_10","diffusione").
syntactic_field("DIFFUSIONE_MINORE_MENO_10","diffusione").
syntactic_field("PERFUSIONE_MAGGIORE_100","perfusione").
syntactic_field("PERFUSIONE_MINORE_MENO_100","perfusione").
syntactic_field("PERFUSIONE_MAGGIORE_50","perfusione").
syntactic_field("DIFFUSIONE_MINORE_0","diffusione").
syntactic_field("MISMATCH_IDH1_FALSE","idh1").
syntactic_field("MISMATCH_IDH1_FALSE","mismatch").
syntactic_field("MISMATCH_ATRX_FALSE","atrx").
syntactic_field("MISMATCH_ATRX_FALSE","mismatch").
syntactic_field("ATRX_TRUE_P53_FALSE","atrx").
syntactic_field("ATRX_TRUE_P53_FALSE","p53").
dom("eta",-1).
dom("eta",0).
dom("eta",1).
dom("eta",119).
dom("eta",120).
dom("eta",121).
dom("eta",2).
dom("eta",3).
dom("eta",4).
dom("sede","Cervelletto").
dom("sede","Corteccia cerebrale").
dom("sede","Emisfero cerebrale destro").
dom("sede","Emisfero cerebrale sinistro").
dom("sede","Fosse craniche anteriori, medie e posteriori").
dom("sede","Ghiandola pineale").
dom("sede","Ghiandole pineali").
dom("sede","Ipotalamo").
dom("sede","Lobulo cerebrale frontale").
dom("sede","Lobulo cerebrale occipitale").
dom("sede","Lobulo cerebrale parietale").
dom("sede","Lobulo cerebrale temporale").
dom("sede","Meningi").
dom("sede","Midollo allungato (bulbo)").
dom("sede","Nervi cranici").
dom("sede","Ponte").
dom("sede","Regioni sottocorticali").
dom("sede","Sostanza bianca cerebrale").
dom("sede","Talamo").
dom("sede",fresh).
dom("istologia","Sangue").
dom("istologia","Tessuto cartilagineo elastico").
dom("istologia","Tessuto cartilagineo fibroso").
dom("istologia","Tessuto cartilagineo ialino").
dom("istologia","Tessuto cartilagineo").
dom("istologia","Tessuto connettivo denso").
dom("istologia","Tessuto connettivo lasso").
dom("istologia","Tessuto connettivo").
dom("istologia","Tessuto epiteliale").
dom("istologia","Tessuto muscolare").
dom("istologia","Tessuto nervoso").
dom("istologia","Tessuto osseo compatto").
dom("istologia","Tessuto osseo spugnoso").
dom("istologia","Tessuto osseo").
dom("istologia",fresh).
dom("t2",false).
dom("t2",true).
dom("flair",false).
dom("flair",true).
dom("mismatch",false).
dom("mismatch",true).
dom("diffusione",-1).
dom("diffusione",-10).
dom("diffusione",-11).
dom("diffusione",-9).
dom("diffusione",0).
dom("diffusione",1).
dom("diffusione",10).
dom("diffusione",11).
dom("diffusione",9).
dom("perfusione",-100).
dom("perfusione",-101).
dom("perfusione",-99).
dom("perfusione",100).
dom("perfusione",101).
dom("perfusione",49).
dom("perfusione",50).
dom("perfusione",51).
dom("perfusione",99).
dom("mgmt",false).
dom("mgmt",true).
dom("idh1",false).
dom("idh1",true).
dom("idh2",false).
dom("idh2",true).
dom("atrx",false).
dom("atrx",true).
dom("p53",false).
dom("p53",true).
analysis_provenance("alertcheck.py").
catalog_check("syntactic_assumptions","satisfied").
catalog_check("readset_soundness","satisfied").
catalog_input_id("radioamica-v1").
catalog_check_id("radioamica-v1").

