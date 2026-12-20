## Tecnico

- File unico CSV multi-anno (2018-2024)
- ~6.100 righe, 21 colonne clean
- Encoding: UTF-8, delim: virgola
- Quote/escape configurati

## Analitico

- ORD: ~4.400 progetti, media ~50 posti
- MSNA: ~1.300 progetti, media ~28 posti
- DM-DS: ~300 progetti, media ~17 posti

## Cautele

- Ogni progetto ha più rilevazioni (una per anno)
- `ente_locale_progetto` può essere un comune o un consorzio
- Alcuni nomi di ente hanno virgole interne (quote/escape fixes it)

## Chiave clean e `occorrenza`

`clean.validate.primary_key`: `[anno, progetto_codice, data_riferimento, occorrenza]`.
I progetti con codice/data mancanti sono raggruppati dalla chiave e distinti da
`occorrenza` = `ROW_NUMBER()`, identificativo tecnico di riga, non un ranking;
tutte le righe sono preservate.
