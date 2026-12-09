# Report di evaluation del catalog analyzer

Q1 baseline run UTC: 2026-12-07T11:44:18.054761+00:00

## Q1 — Catalogo RADIOAMICA

- Regole: 17; soddisfacibili: 17.
- Read-set esatti: 17.
- Implicazioni a senso unico: 2; equivalenze: 0; esclusioni: 10.
- Quesiti della recipe: 451; testimoni ottimi: 439.
- Tempo nativo: grounding 0.972602 s, solving 1.612518 s, totale 2.58512 s.
- Ground program: 208954 atomi e 870871 regole.

Confronto con i valori riportati nel paper:

| Metrica | Paper | Recipe attiva | Match |
|---|---:|---:|:---:|
| total_rules | 17 | 17 | sì |
| satisfiable_rules | 17 | 17 | sì |
| exact_readsets | 17 | 17 | sì |
| one_way_implication_pairs | 2 | 2 | sì |
| equivalent_pairs | 0 | 0 | sì |
| exclusive_pairs | 10 | 10 | sì |

## Q2 — Mutation analysis

Generati e valutati 144 mutanti; boundary suite di 358 record sintetici e 241 attivazioni sul catalogo originale. Tempo totale 294.18 s.

| Operatore | Mutanti | D1 | D2 | D3 | D1 o D2 | Qualsiasi | Errori |
|---|---:|---:|---:|---:|---:|---:|---:|
| ADDF | 17 | 17 | 0 | 0 | 17 | 17 | 0 |
| BOOL | 14 | 0 | 11 | 14 | 11 | 14 | 0 |
| CONST | 20 | 0 | 0 | 20 | 0 | 20 | 0 |
| DROPF | 26 | 26 | 0 | 0 | 26 | 26 | 0 |
| DUP | 17 | 0 | 17 | 0 | 17 | 17 | 0 |
| FLIP | 10 | 0 | 10 | 10 | 10 | 10 | 0 |
| NEG | 1 | 0 | 0 | 1 | 0 | 1 | 0 |
| SHIFT | 39 | 39 | 36 | 39 | 39 | 39 | 0 |
| TOTAL | 144 | 82 | 74 | 84 | 120 | 144 | 0 |

I conteggi del paper sono riportati come riferimento, non come test di conformità: l’evaluator esegue il codice ASP della recipe attiva, che usa metadati sintattici e domini espliciti diversi dal programma autonomo consegnato nel paper. D2 rileva 74 mutanti contro i 102 del paper: nella recipe attiva, rimuovere un alert_field non cambia le relazioni perché la località varia sui syntactic_field; inoltre D2 non distingue 3 mutanti SHIFT. D1 e D3 li coprono comunque, e l’unione dei tre detector rileva tutti i mutanti.

## Q3a — Crescita del catalogo

La recipe attiva riceve cataloghi e domini, non record clinici: questo esperimento misura quindi il numero di regole e di quesiti dell’analisi.

| Regole | Quesiti | Atomi ground | Regole ground | Ground (s) | Solve (s) | Totale (s) | Nodi grafo | Archi ridotti |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 40 | 3214 | 4322 | 0.009954 | 0.002834 | 0.012788 | 5 | 4 |
| 10 | 155 | 28869 | 42507 | 0.051718 | 0.043802 | 0.09552 | 10 | 9 |
| 20 | 610 | 152989 | 532952 | 0.544657 | 1.326675 | 1.871331 | 20 | 19 |
| 30 | 1365 | 459989 | 2489872 | 2.815802 | 14.346928 | 17.16273 | 30 | 29 |

## Q3b — Elaborazione dei record

Esecuzione delle regole ASP del catalogo attivo su record sintetici, con distribuzioni deterministiche e senza dati clinici reali.

| Record | Alert | Input ASP (byte) | Ground (s) | Solve (s) | Totale (s) | Atomi ground | Regole ground |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 100 | 204 | 43240 | 0.003226 | 0.000392 | 0.003618 | 1911 | 1911 |
| 1000 | 2111 | 432531 | 0.015996 | 0.003072 | 0.019068 | 18218 | 18218 |
| 10000 | 21074 | 4322864 | 0.164358 | 0.031126 | 0.195484 | 181181 | 181181 |
| 30000 | 62960 | 12970415 | 0.898219 | 0.167304 | 1.065523 | 543067 | 543067 |
| 100000 | 210312 | 43227202 | 2.190696 | 0.33696 | 2.527656 | 1810419 | 1810419 |

Questa misura valuta il runtime delle regole sui record e va letta separatamente da Q1/Q2 e dalla scalabilità del report catalogo. Non include la pipeline completa di statistiche/aggregazioni del paper. I conteggi di alert per le cinque taglie coincidono con quelli riportati nella tabella Q3 del paper.

## Riproducibilità e limiti

- Python 3.13.5; clingo 5.8.0; singola esecuzione per misura.
- L’evaluator usa il programma Optimize e i fatti esportati dalla recipe attiva del 7 dicembre 2026. Non misura il tempo WebAssembly nel browser.
- Q3a misura la crescita del catalog analyzer; Q3b misura solo l'esecuzione delle regole su record sintetici, non la pipeline completa né il browser.
- I risultati Q2 sono specifici per le regole del fixture RADIOAMICA; il baseline e la prova Q3 sono implementati sul formato catalogo generico della recipe.

## File di risultato

- q1_baseline.json, q1_metrics.csv, q1_paper_comparison.csv
- q1_rule_overview.csv, q1_readsets.csv, q1_relations.csv
- q1_entailments.csv, q1_exclusive_pairs.csv, q1_witnesses.csv, q1_graph.csv
- q2_mutations.csv, q2_mutation_summary.csv, q2_summary.json
- q3_catalog_scale.csv, q3_catalog_scale.json
- q3_record_scale.csv, q3_record_scale.json
