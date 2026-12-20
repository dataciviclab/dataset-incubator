WITH base AS (
SELECT
    cast_bigint(ID_NOTICE_CN) AS id_notice_cn,
    TED_NOTICE_URL AS ted_notice_url,
    cast_int(YEAR) AS anno_pubblicazione,
    cast_int(ID_TYPE) AS id_tipo_notice,
    safe_date(DT_DISPATCH) AS data_invio,
    XSD_VERSION AS xsd_version,
    decode_flag(CANCELLED, '1') AS flag_cancellato,
    cast_int(CORRECTIONS) AS n_correzioni,
    cast_bigint(FUTURE_CAN_ID) AS future_can_id,
    decode_flag(FUTURE_CAN_ID_ESTIMATED, '1') AS flag_future_can_estimated,
    -- Flag Y/N: TRY_CAST e non decode_flag. decode_flag mappa a FALSE anche
    -- la stringa vuota, che qui significa "sconosciuto": la perdita di NULL
    -- falserebbe le distribuzioni.
    TRY_CAST(B_MULTIPLE_CAE AS BOOLEAN) AS flag_multipla_stazione,
    CAE_NAME AS stazione_appaltante_nome,
    CAE_NATIONALID AS stazione_appaltante_codice_nazionale,
    CAE_ADDRESS AS stazione_appaltante_indirizzo,
    CAE_TOWN AS stazione_appaltante_citta,
    CAE_POSTAL_CODE AS stazione_appaltante_cap,
    ISO_COUNTRY_CODE AS paese,
    TRY_CAST(B_MULTIPLE_COUNTRY AS BOOLEAN) AS flag_multi_paese,
    ISO_COUNTRY_CODE_ALL AS paesi_coinvolti,
    cast_int(CAE_TYPE) AS tipo_stazione_appaltante,
    EU_INST_CODE AS codice_istituzione_ue,
    MAIN_ACTIVITY AS attivita_principale,
    TRY_CAST(B_ON_BEHALF AS BOOLEAN) AS flag_per_conto_terzi,
    TRY_CAST(B_INVOLVES_JOINT_PROCUREMENT AS BOOLEAN) AS flag_appalto_congiunto,
    TRY_CAST(B_AWARDED_BY_CENTRAL_BODY AS BOOLEAN) AS flag_aggiudicato_centrale,
    TYPE_OF_CONTRACT AS tipo_contratto,
    TAL_LOCATION_NUTS AS nuts_luogo_esecuzione,
    TRY_CAST(B_FRA_AGREEMENT AS BOOLEAN) AS flag_accordo_quadro,
    cast_double(FRA_ESTIMATED) AS accordo_quadro_stima,
    TRY_CAST(B_FRA_SINGLE_OPERATOR AS BOOLEAN) AS flag_operatore_unico,
    cast_int(FRA_NUMBER_OPERATORS) AS n_operatori_accordo,
    cast_int(FRA_NUMBER_MAX_OPERATORS) AS n_max_operatori_accordo,
    TRY_CAST(B_DYN_PURCH_SYST AS BOOLEAN) AS flag_sistema_dinamico,
    CPV AS cpv_codice,
    ID_LOT AS id_lotto,
    ADDITIONAL_CPVS AS cpv_codici_aggiuntivi,
    TRY_CAST(B_GPA AS BOOLEAN) AS flag_gpa,
    cast_int(LOTS_NUMBER) AS n_lotti,
    LOTS_SUBMISSION AS lotti_presentati,
    TRY_CAST(B_VARIANTS AS BOOLEAN) AS flag_varianti,
    -- Importi: il sorgente TED usa il punto decimale (`595041.32`), quindi
    -- cast_double e NON normalize_italian_number, che interpreterebbe il
    -- punto come separatore di migliaia (×100).
    cast_double(VALUE_EURO) AS valore_euro,
    cast_double(VALUE_EURO_FIN_1) AS valore_euro_fin_1,
    cast_double(VALUE_EURO_FIN_2) AS valore_euro_fin_2,
    TRY_CAST(B_OPTIONS AS BOOLEAN) AS flag_opzioni,
    TRY_CAST(B_EU_FUNDS AS BOOLEAN) AS flag_fondi_ue,
    TRY_CAST(B_RENEWALS AS BOOLEAN) AS flag_rinnovo,
    cast_double(DURATION) AS durata_mesi,
    safe_date(CONTRACT_START) AS data_inizio_contratto,
    safe_date(CONTRACT_COMPLETION) AS data_fine_contratto,
    TOP_TYPE AS tipo_procedura,
    TRY_CAST(B_ACCELERATED AS BOOLEAN) AS flag_accelerata,
    cast_int(ENV_OPERATORS) AS n_operatori_inviati,
    cast_int(ENV_MIN_OPERATORS) AS n_min_operatori,
    cast_int(ENV_MAX_OPERATORS) AS n_max_operatori,
    CRIT_CODE AS codice_criterio_aggiudicazione,
    cast_double(CRIT_PRICE_WEIGHT) AS peso_prezzo,
    CRIT_CRITERIA AS criteri_qualitativi,
    CRIT_WEIGHTS AS pesi_criteri,
    TRY_CAST(B_ELECTRONIC_AUCTION AS BOOLEAN) AS flag_asta_elettronica,
    safe_date(DT_APPLICATIONS) AS data_scadenza_offerte,
    TRY_CAST(B_LANGUAGE_ANY_EC AS BOOLEAN) AS flag_lingua_qualsiasi_ce,
    ADMIN_LANGUAGES_TENDER AS lingue_ammesse,
    ADMIN_OTHER_LANGUAGES_TENDER AS altre_lingue_ammesse,
    TRY_CAST(B_RECURRENT_PROCUREMENT AS BOOLEAN) AS flag_appalto_ricorrente
FROM raw_input
WHERE ISO_COUNTRY_CODE = 'IT'
)
SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY id_notice_cn, id_lotto
        ORDER BY future_can_id, id_tipo_notice, data_invio, ted_notice_url, xsd_version, flag_cancellato, n_correzioni, flag_future_can_estimated, flag_multipla_stazione, stazione_appaltante_nome, stazione_appaltante_codice_nazionale, stazione_appaltante_indirizzo, stazione_appaltante_citta, stazione_appaltante_cap, paese, flag_multi_paese, paesi_coinvolti, tipo_stazione_appaltante, codice_istituzione_ue, attivita_principale, flag_per_conto_terzi, flag_appalto_congiunto, flag_aggiudicato_centrale, tipo_contratto, nuts_luogo_esecuzione, flag_accordo_quadro, accordo_quadro_stima, flag_operatore_unico, n_operatori_accordo, n_max_operatori_accordo, flag_sistema_dinamico, cpv_codice, cpv_codici_aggiuntivi, flag_gpa, n_lotti, lotti_presentati, flag_varianti, valore_euro, valore_euro_fin_1, valore_euro_fin_2, flag_opzioni, flag_fondi_ue, flag_rinnovo, durata_mesi, data_inizio_contratto, data_fine_contratto, tipo_procedura, flag_accelerata, n_operatori_inviati, n_min_operatori, n_max_operatori, codice_criterio_aggiudicazione, peso_prezzo, criteri_qualitativi, pesi_criteri, flag_asta_elettronica, data_scadenza_offerte, flag_lingua_qualsiasi_ce, lingue_ammesse, altre_lingue_ammesse, flag_appalto_ricorrente
    ) AS occorrenza
FROM base
