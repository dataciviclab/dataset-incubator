-- SAI Strutture (Sistema Accoglienza e Integrazione) — clean
-- Fonte: Centri d'Italia (ActionAid Italia + Fondazione Openpolis), CC-BY 4.0
-- Un record = una struttura SAI a una data di rilevazione; `anno` derivato da data_rilevazione.

SELECT
    cast_int(substr(CAST("data_rilevazione" AS VARCHAR), 1, 4)) AS anno,
    cast_bigint("sai_struttura_id") AS sai_struttura_id,
    normalize_string("sai_struttura_denominazione") AS sai_struttura_denominazione,
    cast_bigint("comune_id") AS comune_id,
    normalize_string("comune_denominazione") AS comune_denominazione,
    -- Codice ISTAT del comune: codice, non numero (zeri iniziali)
    pad_code("comune_codice_istat", 6) AS comune_codice_istat,
    cast_bigint("comune_abitanti") AS comune_abitanti,
    normalize_string("comune_codice_catastale") AS comune_codice_catastale,
    cast_bigint("provincia_cm_id") AS provincia_cm_id,
    normalize_string("provincia_cm_denominazione") AS provincia_cm_denominazione,
    cast_bigint("provincia_cm_codice_istat") AS provincia_cm_codice_istat,
    cast_bigint("provincia_cm_abitanti") AS provincia_cm_abitanti,
    normalize_string("provincia_cm_sigla") AS provincia_cm_sigla,
    cast_bigint("regione_id") AS regione_id,
    normalize_string("regione_denominazione") AS regione_denominazione,
    cast_bigint("regione_codice_istat") AS regione_codice_istat,
    cast_bigint("regione_abitanti") AS regione_abitanti,
    normalize_string("sai_struttura_tipologia") AS sai_struttura_tipologia,
    normalize_string("sai_progetto_codice") AS sai_progetto_codice,
    normalize_string("sai_progetto_denominazione") AS sai_progetto_denominazione,
    normalize_string("sai_progetto_tipologia") AS sai_progetto_tipologia,
    safe_date("data_inizio") AS data_inizio,
    safe_date("data_fine") AS data_fine,
    safe_date("data_rilevazione") AS data_rilevazione,
    cast_bigint("capienza") AS capienza,
    cast_bigint("presenze_giornaliere") AS presenze_giornaliere
FROM raw_input
