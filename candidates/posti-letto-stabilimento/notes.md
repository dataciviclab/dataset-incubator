## Tecnico
- Encoding: latin-1 (tutti e 4 i file)
- Delimiter: ";"
- Header: identico su tutti e 4 gli anni (23 colonne)
- File 2020 e 2021 in `/sites/default/files/imported/`
- File 2022 e 2023 in `/sites/default/files/YYYY-MM/`
- Dimensione: ~2,8 MB/anno, cumulativo ~11 MB

## Analitico
- Domanda guida: trend posti letto Terapia Intensiva e altre discipline chiave
- Possibile analisi: confronto Nord/Sud, distribuzione per tipo struttura

## Cautele
- La serie storica è omogenea su tutti gli anni? ✅ header identico verificato su 2020, 2021, 2023
- Ci sono discontinuità dichiarate dalla fonte? Da verificare nei dizionari PDF
- I valori nulli sono zero reale o dato mancante? Da verificare
- File 2020 e 2021 sono "imported" — verificare encoding esatto
- Separatore delle migliaia? I numeri sembrano senza separatore (es. 108 è 108)

## Mart (2026-12-20)
- `mart_comuni`: grano `anno × codice_istat_comune` (2.955 righe su 4 anni), posti letto per degenza, `n_strutture`, `tot_reparti`. Pensato per join con `comuni_master.codice_istat`.
- `codice_comune`: corretto alla fonte (2026-12-20) da INTEGER a VARCHAR a 6 cifre zero-padded; prima perdeva gli zeri iniziali. Consumer DE verificato: non usa la colonna.
- `codice_struttura` non è univoco tra aziende e `subcodice` è NULL nel 64% delle righe: identità struttura = `azienda|struttura|subcodice` con `COALESCE` (1.281 strutture nel 2020 vs 1.048 codici struttura distinti). Conteggio corretto in `mart_regioni_disciplina` e usato in `mart_comuni`.
- Verifica run 2026-12-20: 4/4 anni `validate=passed`; `mart_comuni` con PK unica e totali identici al clean (2023: 736 comuni, 212.768 posti letto); `codice_comune` sempre a 6 cifre.
