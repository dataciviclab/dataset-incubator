## Tecnico

- File unico CSV multi-anno (2018-2024)
- ~6.100 righe, 21 colonne clean
- Encoding: UTF-8, delim: virgola
- Quote/escape configurati
- `comune_codice_istat` è VARCHAR a 6 cifre (codice ISTAT, non numero)

## Analitico

- ORD: ~4.400 progetti, media ~50 posti
- MSNA: ~1.300 progetti, media ~28 posti
- DM-DS: ~300 progetti, media ~17 posti

## Cautele

- Ogni progetto ha più rilevazioni (una per anno)
- `ente_locale_progetto` può essere un comune o un consorzio
- Alcuni nomi di ente hanno virgole interne (quote/escape fixes it)
- Righe con `progetto_codice` NULL: 67 (2018), 37 (2019), 10 (2020), 78 (2021),
  121 (2022), 41 (2023), 9 (2024). Escluse dai mart: non aggregabili a un progetto.

## Chiave clean e `occorrenza`

`clean.validate.primary_key`: `[anno, progetto_codice, data_riferimento, occorrenza]`.
I progetti con codice/data mancanti sono raggruppati dalla chiave e distinti da
`occorrenza` = `ROW_NUMBER()`, identificativo tecnico di riga, non un ranking;
tutte le righe sono preservate.

## Mart (2026-12-20)

- `progetti_regione`: regione × anno × tipologia; esclude le righe senza progetto.
- `mart_comuni`: comune × anno; `codice_istat_comune` joinabile con
  `comuni_master.codice_istat`.
- `capienza` deriva da `posti_ammessi_al_finanziamento`: per il dizionario fonte è
  la capienza di tutte le strutture del progetto (posti ammessi al finanziamento),
  non la capienza effettiva alla rilevazione. Dizionario completo: `METADATI.md`.
