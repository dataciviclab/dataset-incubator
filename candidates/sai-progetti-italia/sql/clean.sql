WITH base AS (
-- SAI Progetti (Sistema Accoglienza e Integrazione) — clean
-- Fonte: Centri d'Italia (ActionAid Italia + Fondazione Openpolis), CC-BY 4.0
-- Un record = un progetto SAI a una data di riferimento; `anno` derivato da data_riferimento.

SELECT
    CAST(substr(CAST("data_riferimento" AS VARCHAR), 1, 4) AS INTEGER) AS anno,
    trim(CAST("progetto_codice" AS VARCHAR)) AS progetto_codice,
    TRY_CAST("data_riferimento" AS DATE) AS data_riferimento,
    trim(CAST("ente_locale_progetto" AS VARCHAR)) AS ente_locale_progetto,
    trim(CAST("tipologia" AS VARCHAR)) AS tipologia,
    TRY_CAST("capienza" AS BIGINT) AS capienza,
    TRY_CAST("presenze" AS BIGINT) AS presenze,
    TRY_CAST("comune_id" AS BIGINT) AS comune_id,
    trim(CAST("comune_denominazione" AS VARCHAR)) AS comune_denominazione,
    -- Codice ISTAT del comune: codice, non numero (zeri iniziali)
    LPAD(CAST(TRY_CAST("comune_codice_istat" AS BIGINT) AS VARCHAR), 6, '0') AS comune_codice_istat,
    TRY_CAST("comune_abitanti" AS BIGINT) AS comune_abitanti,
    trim(CAST("comune_codice_catastale" AS VARCHAR)) AS comune_codice_catastale,
    TRY_CAST("provincia_cm_id" AS BIGINT) AS provincia_cm_id,
    trim(CAST("provincia_cm_denominazione" AS VARCHAR)) AS provincia_cm_denominazione,
    TRY_CAST("provincia_cm_codice_istat" AS BIGINT) AS provincia_cm_codice_istat,
    TRY_CAST("provincia_cm_abitanti" AS BIGINT) AS provincia_cm_abitanti,
    trim(CAST("provincia_cm_sigla" AS VARCHAR)) AS provincia_cm_sigla,
    TRY_CAST("regione_id" AS BIGINT) AS regione_id,
    trim(CAST("regione_denominazione" AS VARCHAR)) AS regione_denominazione,
    TRY_CAST("regione_codice_istat" AS BIGINT) AS regione_codice_istat,
    TRY_CAST("regione_abitanti" AS BIGINT) AS regione_abitanti
FROM raw_input
)
SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY anno, progetto_codice, data_riferimento
        ORDER BY ente_locale_progetto, tipologia, capienza, presenze, comune_id, comune_denominazione, comune_codice_istat, comune_abitanti, comune_codice_catastale, provincia_cm_id, provincia_cm_denominazione, provincia_cm_codice_istat, provincia_cm_abitanti, provincia_cm_sigla, regione_id, regione_denominazione, regione_codice_istat, regione_abitanti
    ) AS occorrenza
FROM base
