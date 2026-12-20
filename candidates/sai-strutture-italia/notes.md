## Tecnico

- File unico CSV multi-anno (2018-2024)
- 46.299 righe, 26 colonne clean
- Encoding: UTF-8, delim: virgola
- Quote/escape configurati
- `comune_codice_istat` è VARCHAR a 6 cifre; `data_fine` è DATE (era VARCHAR)

## Analitico

- 83% delle strutture sono APPARTAMENTO (capienza media ~6 posti)
- Capienza/presenze solo per ultima rilevazione di ogni struttura

## Cautele

- Capienza e presenze sono **NULL per interi anni** (2018, 2019, 2021): in quegli
  anni è valido solo il conteggio delle strutture. Il mart non filtra su
  `capienza` (altrimenti perderebbe quegli anni) — `SUM` ignora i NULL.
- Nel **2022** l'ultimo snapshot (dicembre) ha `presenze_giornaliere` NULL per
  tutte le 5.165 righe.
- La **capienza SAI** qui (strutture, ultimo snapshot) è più bassa di quella dei
  progetti (`sai-progetti-italia`): nel 2022 34.114 vs 44.511. Non è un errore di
  somma: il dizionario fonte definisce qui `capienza` come capienza della struttura
  (alla cessazione o, se attiva, alla rilevazione), mentre nei progetti è la
  capienza delle strutture ammessa al finanziamento.
- `presenze_giornaliere` è valorizzato solo se la struttura è attiva alla data di
  rilevazione (dizionario fonte): i NULL per anno sono attesi. Dizionario completo: `METADATI.md`.
- `sai_struttura_id` è univoco per rilevazione annuale, non nel file intero
  (9.907 strutture ricorrono in più anni).
- La fonte ha **due snapshot** per il 2022 (lug/dic) e il 2023 (set/dic): i mart
  usano l'ultimo per anno. Prima del fix il 2022 risultava 69.178 invece di 34.114.

## Mart (2026-12-20)

- `strutture_regione`: regione × anno × tipologie, ultimo snapshot per anno.
- `mart_comuni`: comune × anno, ultimo snapshot; `codice_istat_comune` joinabile
  con `comuni_master.codice_istat`.
