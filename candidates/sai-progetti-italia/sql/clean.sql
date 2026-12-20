WITH base AS (
-- SAI Progetti (Sistema Accoglienza e Integrazione) — clean
-- Fonte: Centri d'Italia (ActionAid Italia + Fondazione Openpolis), CC-BY 4.0
-- Un record = un progetto SAI a una data di riferimento; `anno` derivato da data_riferimento.

SELECT
    cast_int(substr(CAST("data_riferimento" AS VARCHAR), 1, 4)) AS anno,
    normalize_string("progetto_codice") AS progetto_codice,
    safe_date("data_riferimento") AS data_riferimento,
    normalize_string("ente_locale_progetto") AS ente_locale_progetto,
    normalize_string("tipologia") AS tipologia,
    cast_bigint("capienza") AS capienza,
    cast_bigint("presenze") AS presenze,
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
    cast_bigint("regione_abitanti") AS regione_abitanti
FROM raw_input
)
SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY anno, progetto_codice, data_riferimento
        ORDER BY ente_locale_progetto, tipologia, capienza, presenze, comune_id, comune_denominazione, comune_codice_istat, comune_abitanti, comune_codice_catastale, provincia_cm_id, provincia_cm_denominazione, provincia_cm_codice_istat, provincia_cm_abitanti, provincia_cm_sigla, regione_id, regione_denominazione, regione_codice_istat, regione_abitanti
    ) AS occorrenza
FROM base
