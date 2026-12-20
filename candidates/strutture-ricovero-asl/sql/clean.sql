-- clean.sql — strutture-ricovero-asl (raw-faithful)
-- Il CSV usa "." come separatore migliaia — gestito da DuckDB
-- tramite read.decimal (",") + read.thousands (".") nel dataset.yml

SELECT
    anno,
    normalize_string(codice_struttura) AS codice_struttura,
    normalize_string(denominazione_struttura) AS denominazione_struttura,
    normalize_string(comune) AS comune,
    normalize_string(sigla_provincia_struttura) AS sigla_provincia_struttura,
    posti_letto_previsti,
    posti_letto_utilizzati,
    personale_uomini,
    personale_donne,
    totale_personale,
    medici_uomini,
    medici_donne,
    medici,
    infermieri_uomini,
    infermieri_donne,
    infermieri,
    ricoveri,
    giornate_degenza,
    giornate_disponibili,
    codice_tipo_struttura,
    cast_int("Sottotipo struttura") AS sottotipo_struttura,
    normalize_string("Tipo struttura") AS tipo_struttura,
    normalize_string(codice_regione) AS codice_regione,
    normalize_string("Regione") AS regione,
    codice_asl,
    normalize_string(asl) AS asl
FROM raw_input
WHERE anno = {year}
