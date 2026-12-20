SELECT
    cast_int(ANNO) AS anno,
    CAST(settore AS VARCHAR) AS settore,
    normalize_string(REGIONE) AS regione,
    normalize_string("DIREZIONE REGIONALE") AS direzione_regionale,
    -- Normalizza 1.410 e 1410 -> 1410 (stesso capitolo di bilancio)
    cast_bigint(replace("CODICE CAPITOLO", '.', '')) AS codice_capitolo,
    cast_bigint("CODICE ARTICOLO") AS codice_articolo,
    normalize_string("DESCRIZIONE TIPO TRIBUTO") AS descrizione_tributo,
    normalize_string("DESCRIZIONE ACCISE") AS descrizione_accisa,
    normalize_italian_number("ACCERTATO") AS accertato
FROM raw_input
WHERE cast_int(ANNO) IS NOT NULL
  AND normalize_string(REGIONE) IS NOT NULL
  AND normalize_string("ACCERTATO") IS NOT NULL
