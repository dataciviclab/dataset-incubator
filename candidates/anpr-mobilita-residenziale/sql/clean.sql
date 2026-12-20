-- clean.sql — anpr_mobilita_residenziale
-- Flussi mensili di cambio residenza tra regioni italiane (ANPR)
-- Macro standard: cast_int per anno/mese/totale, normalize_string per
-- le regioni, pad_code per i codici ISTAT.

SELECT
    cast_int(ANNO)                                                  AS anno,
    cast_int(MESE)                                                  AS mese,
    normalize_string(PARTENZA)                                      AS partenza,
    pad_code(COD_ISTAT_REGIONE_DI_PARTENZA, 3)                      AS cod_regione_partenza,
    normalize_string(ARRIVO)                                        AS arrivo,
    pad_code(COD_ISTAT_REGIONE_DI_ARRIVO, 3)                        AS cod_regione_arrivo,
    cast_int(TOTALE)                                                AS totale

FROM raw_input
WHERE TOTALE IS NOT NULL
  AND ANNO IS NOT NULL
