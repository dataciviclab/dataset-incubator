-- clean.sql — reparti-ricovero (raw-faithful)
-- Nota: num_dimessi e giornate_degenza hanno separatore migliaia (es. "2.433")
--       → restano VARCHAR per non perdere informazione

SELECT
    cast_int(anno) AS anno,
    normalize_string(codice_regione) AS codice_regione,
    normalize_string(regione) AS regione,
    normalize_string(codice_asl) AS codice_asl,
    normalize_string(asl) AS asl,
    normalize_string(codice_struttura) AS codice_struttura,
    normalize_string(struttura) AS struttura,
    normalize_string(indirizzo) AS indirizzo,
    cast_int(codice_tipo_struttura) AS codice_tipo_struttura,
    cast_int(sottotipo_struttura) AS sottotipo_struttura,
    normalize_string(tipo_struttura) AS tipo_struttura,
    normalize_string(comune) AS comune,
    normalize_string(sigla_provincia) AS sigla_provincia,
    normalize_string(codice_disciplina) AS codice_disciplina,
    normalize_string(disciplina) AS disciplina,
    cast_int(posti_letto_day_hospital) AS posti_letto_day_hospital,
    cast_int(posti_letto_day_surgery) AS posti_letto_day_surgery,
    cast_int(posti_letto_degenza_ordinaria) AS posti_letto_degenza_ordinaria,
    cast_int(posti_letto_utilizzati) AS posti_letto_utilizzati,
    CAST(num_dimessi AS VARCHAR) AS num_dimessi,
    CAST(giornate_degenza AS VARCHAR) AS giornate_degenza,
    cast_double(giornate_disponibili) AS giornate_disponibili,
    cast_double(degenza_media_ordinaria) AS degenza_media_ordinaria,
    cast_double(icm) AS icm,
    cast_double(tasso_utilizzo) AS tasso_utilizzo
FROM raw_input
WHERE cast_int(anno) = {year}
