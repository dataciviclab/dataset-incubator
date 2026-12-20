-- Clean: Posti letto per stabilimento ospedaliero e disciplina
-- Fonte: Ministero della Salute — Open Data
-- Periodo: 2020-2023

SELECT
    cast_int("Anno") AS anno,
    cast_int("Codice Regione") AS codice_regione,
    normalize_string("Descrizione Regione") AS descrizione_regione,
    cast_int("Codice Azienda") AS codice_azienda,
    cast_int("Tipo Azienda") AS tipo_azienda,
    cast_int("Codice struttura") AS codice_struttura,
    cast_int("Subcodice") AS subcodice,
    normalize_string("Denominazione Struttura/Stabilimento") AS denominazione_struttura_stabilimento,
    normalize_string("Indirizzo") AS indirizzo,
    -- Codice ISTAT del comune: resta un codice, non un numero (zeri iniziali)
    pad_code("Codice Comune", 6) AS codice_comune,
    normalize_string("Comune") AS comune,
    normalize_string("Sigla Provincia") AS sigla_provincia,
    cast_double("Codice tipo struttura") AS codice_tipo_struttura,
    normalize_string("Descrizione tipo struttura") AS descrizione_tipo_struttura,
    cast_int("Codice disciplina") AS codice_disciplina,
    normalize_string("Descrizione disciplina") AS descrizione_disciplina,
    normalize_string("Tipo di Disciplina") AS tipo_di_disciplina,
    cast_int("N° Reparti") AS n_reparti,
    cast_bigint("Posti letto degenza ordinaria") AS posti_letto_degenza_ordinaria,
    cast_bigint("Posti letto degenza a pagamento") AS posti_letto_degenza_a_pagamento,
    cast_bigint("Posti letto Day Hospital") AS posti_letto_day_hospital,
    cast_bigint("Posti letto Day Surgery") AS posti_letto_day_surgery,
    cast_bigint("Totale posti letto") AS totale_posti_letto
FROM raw_input
WHERE cast_int("Anno") IS NOT NULL
  AND cast_bigint("Totale posti letto") IS NOT NULL
