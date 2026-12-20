WITH base AS (
SELECT
    cast_int(cast_bigint(anno)) AS anno,
    budget::VARCHAR AS budget,
    rif_impegno_giuridico::VARCHAR AS rif_impegno_giuridico,
    rif_bilancio::VARCHAR AS rif_bilancio,
    beneficiario_nome::VARCHAR AS beneficiario_nome,
    beneficiario_partita_iva::VARCHAR AS beneficiario_partita_iva,
    flag_no_profit::VARCHAR AS flag_no_profit,
    flag_ong::VARCHAR AS flag_ong,
    flag_coordinatore::VARCHAR AS flag_coordinatore,
    beneficiario_indirizzo::VARCHAR AS beneficiario_indirizzo,
    beneficiario_citta::VARCHAR AS beneficiario_citta,
    beneficiario_cap::VARCHAR AS beneficiario_cap,
    paese_beneficiario::VARCHAR AS paese_beneficiario,
    nuts2::VARCHAR AS nuts2,
    zona_geografica::VARCHAR AS zona_geografica,
    luogo_azione::VARCHAR AS luogo_azione,
    cast_double(importo_contrattato) AS importo_contrattato,
    cast_double(importo_contrattato_stimato) AS importo_contrattato_stimato,
    cast_double(importo_consumato_stimato) AS importo_consumato_stimato,
    cast_double(impegno_importo_a) AS impegno_importo_a,
    cast_double(importo_aggiuntivo_ridotto_b) AS importo_aggiuntivo_ridotto_b,
    cast_double(impegno_totale_a_plus_b) AS impegno_totale_a_plus_b,
    cast_double(impegno_consumato) AS impegno_consumato,
    fonte_dettaglio::VARCHAR AS fonte_dettaglio,
    tipo_spesa::VARCHAR AS tipo_spesa,
    oggetto_contributo::VARCHAR AS oggetto_contributo,
    dipartimento_responsabile::VARCHAR AS dipartimento_responsabile,
    linea_bilancio_codice::VARCHAR AS linea_bilancio_codice,
    linea_bilancio_nome::VARCHAR AS linea_bilancio_nome,
    nome_programma::VARCHAR AS nome_programma,
    -- Flag RRF (Recovery and Resilience Facility): trasferimenti di bilancio
    -- UE→Stato, NON grant analitici — distorcono trend e classifiche (2023:
    -- 23,9 mld su 27,9 = 86%). Tenuto nel clean (dato completo), escluso
    -- dalle mart analitiche. Decisione di progetto 2026-08-03.
    CASE WHEN UPPER(nome_programma::VARCHAR) LIKE '%RECOVERY%' THEN 'SI' ELSE 'NO' END AS is_rrf,
    tipo_finanziamento::VARCHAR AS tipo_finanziamento,
    codice_gruppo_beneficiario::VARCHAR AS codice_gruppo_beneficiario,
    tipo_beneficiario::VARCHAR AS tipo_beneficiario,
    TRY_CAST(normalize_string(data_inizio_progetto) AS DATE) AS data_inizio_progetto,
    TRY_CAST(normalize_string(data_fine_progetto) AS DATE) AS data_fine_progetto,
    tipo_contratto::VARCHAR AS tipo_contratto,
    tipo_gestione::VARCHAR AS tipo_gestione,
    paese_beneficiante::VARCHAR AS paese_beneficiante,
    -- Catena con SEDIA/F&T Portal: chiavi opzionali.
    -- "N/A - Not applicable" e "-" normalizzati a NULL (2021-2024 sono tutti N/A;
    -- solo 2025 ha call_id reali).
    CASE
        WHEN normalize_string(call_id) IS NULL THEN NULL
        WHEN normalize_string(call_id) LIKE 'N/A%' THEN NULL
        WHEN normalize_string(call_id) = '-' THEN NULL
        ELSE normalize_string(call_id)
    END AS call_id,
    CASE
        WHEN normalize_string(project_id) IS NULL THEN NULL
        WHEN normalize_string(project_id) LIKE 'N/A%' THEN NULL
        WHEN normalize_string(project_id) = '-' THEN NULL
        ELSE normalize_string(project_id)
    END AS project_id
FROM raw_input
WHERE UPPER(paese_beneficiario::VARCHAR) = 'ITALY'
)
SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY anno, rif_impegno_giuridico, beneficiario_nome, beneficiario_partita_iva, nome_programma, importo_contrattato, oggetto_contributo, data_inizio_progetto, data_fine_progetto
        ORDER BY budget, rif_bilancio, flag_no_profit, flag_ong, flag_coordinatore, beneficiario_indirizzo, beneficiario_citta, beneficiario_cap, paese_beneficiario, nuts2, zona_geografica, luogo_azione, importo_contrattato_stimato, importo_consumato_stimato, impegno_importo_a, importo_aggiuntivo_ridotto_b, impegno_totale_a_plus_b, impegno_consumato, fonte_dettaglio, tipo_spesa, dipartimento_responsabile, linea_bilancio_codice, linea_bilancio_nome, is_rrf, tipo_finanziamento, codice_gruppo_beneficiario, tipo_beneficiario, tipo_contratto, tipo_gestione, paese_beneficiante, call_id, project_id
    ) AS occorrenza
FROM base
