WITH base AS (
-- Centri di accoglienza per migranti (CAS, CPA, Hotspot) — clean
-- Fonte: Centri d'Italia (ActionAid Italia + Fondazione Openpolis), CC-BY 4.0
-- Un record = un centro x convenzione in una data di rilevazione (uno snapshot
-- per anno, al 31/12); `anno` derivato da rilevazione_data. Lo stesso `centro_id`
-- compare piu' volte (piu' convenzioni/contratti con capienza e date diverse).
--
-- SELECT DISTINCT rimuove le righe esatte duplicate della fonte (206 su 47.419,
-- concentrate nel 2023-2024: stesso centro, stessa convenzione, stessi valori).

SELECT DISTINCT
    cast_int(substr(CAST("rilevazione_data" AS VARCHAR), 1, 4)) AS anno,
    normalize_string("rilevazione_data") AS rilevazione_data,
    cast_bigint("centro_id") AS centro_id,
    normalize_string("centro_denominazione") AS centro_denominazione,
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
    normalize_string("ente_gestore") AS ente_gestore,
    safe_date("data_stipula_convenzione") AS data_stipula_convenzione,
    safe_date("data_scadenza_convenzione") AS data_scadenza_convenzione,
    safe_date("data_scadenza_proroga") AS data_scadenza_proroga,
    cast_double("costo_giornaliero_per_ospite") AS costo_giornaliero_per_ospite,
    cast_bigint("presenze_giornaliere") AS presenze_giornaliere,
    cast_bigint("capienza") AS capienza,
    normalize_string("procedura_affidamento") AS procedura_affidamento,
    normalize_string("operativita") AS operativita,
    normalize_string("tipologia_centro") AS tipologia_centro,
    normalize_string("tipologia_ospiti") AS tipologia_ospiti
FROM raw_input
)
SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY anno, centro_id, data_stipula_convenzione, tipologia_ospiti
        ORDER BY centro_denominazione, comune_id, ente_gestore, data_scadenza_convenzione, data_scadenza_proroga, costo_giornaliero_per_ospite, presenze_giornaliere, capienza, procedura_affidamento, operativita, tipologia_centro
    ) AS occorrenza
FROM base
