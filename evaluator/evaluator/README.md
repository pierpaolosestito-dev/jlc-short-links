# Evaluator del catalog analyzer ASP

Pacchetto riproducibile per misurare la recipe ASP Chef che analizza cataloghi
di regole di alert. Il fixture RADIOAMICA contiene snapshot dei tre ingredienti
che definiscono l'esperimento: catalogo, fatti in Input e programma Optimize.
Il codice Python usa clingo nativo; non misura il runtime WebAssembly del
browser ASP Chef.

## Requisiti

- Python 3.10 o successivo
- clingo 5.8.x

Installazione (PowerShell):

    python -m pip install -r requirements.txt

## Esecuzione

Da questa cartella:

    python evaluate.py --all --workers 2

È possibile eseguire una sezione alla volta:

    python evaluate.py --baseline
    python evaluate.py --mutations --workers 2
    python evaluate.py --scale --scale-sizes 5,10,20,30
    python evaluate.py --record-scale --record-sizes 100,1000,10000,30000,100000

## Esperimenti

- **Q1:** esegue il programma Optimize della recipe con il catalogo RADIOAMICA
  e i suoi fatti di Input; esporta il riepilogo, le relazioni, i read-set, i
  testimoni virtuali e il grafo ridotto. Include il confronto con i valori
  pubblicati nel paper.
- **Q2:** genera i 144 mutanti descritti nel paper (DROPF, ADDF, SHIFT, BOOL,
  FLIP, CONST, NEG, DUP), applicandoli alla divisione programma/Input della
  recipe attiva. Le tre colonne D1/D2/D3 indicano rispettivamente controlli
  catalogo, cambiamenti nel report strutturale e regressioni sulla boundary
  suite. Le letture sintattiche sono rigenerate dal programma ASP modificato.
- **Q3a:** misura cataloghi sintetici con più regole.
- **Q3b:** applica le regole del catalogo attivo a coorti sintetiche di record.
  Misura la fase degli alert, separata dall'analisi del catalogo e dalle
  aggregazioni statistiche downstream del paper.

## Risultati

I risultati sono scritti in results/. I CSV usano UTF-8 con BOM per aprirsi
correttamente in Excel; i file JSON conservano anche i dettagli e la
provenienza. catalog-evaluation.zip viene aggiornato ad ogni esecuzione.

Il pacchetto include reference/alertcheck.py, il piccolo evaluator consegnato
con il paper, e i relativi sorgenti ASP. È conservato come riferimento
indipendente; le misure principali vengono invece dal programma Optimize
esportato dalla recipe attiva.
