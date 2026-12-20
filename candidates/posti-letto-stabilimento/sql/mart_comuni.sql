-- Mart: Posti letto per comune e anno
-- codice_comune nel clean è VARCHAR a 6 cifre (codice ISTAT), joinabile con
-- comuni_master.codice_istat.
-- Le strutture si contano sulla chiave composita azienda|struttura|subcodice:
-- codice_struttura da solo non è univoco tra aziende.
SELECT
    ci.anno,
    ci.codice_comune AS codice_istat_comune,
    MAX(ci.comune) AS comune,
    MAX(ci.sigla_provincia) AS sigla_provincia,
    MAX(ci.codice_regione) AS codice_regione,
    MAX(ci.descrizione_regione) AS descrizione_regione,
    COUNT(DISTINCT COALESCE(CAST(ci.codice_azienda AS VARCHAR), '') || '|' || COALESCE(CAST(ci.codice_struttura AS VARCHAR), '') || '|' || COALESCE(CAST(ci.subcodice AS VARCHAR), '')) AS n_strutture,
    SUM(ci.n_reparti) AS tot_reparti,
    SUM(ci.posti_letto_degenza_ordinaria) AS tot_posti_letto_degenza_ordinaria,
    SUM(ci.posti_letto_day_hospital) AS tot_posti_letto_day_hospital,
    SUM(ci.posti_letto_day_surgery) AS tot_posti_letto_day_surgery,
    SUM(ci.posti_letto_degenza_a_pagamento) AS tot_posti_letto_degenza_a_pagamento,
    SUM(ci.totale_posti_letto) AS tot_posti_letto
FROM clean_input ci
WHERE ci.codice_comune IS NOT NULL
GROUP BY ci.anno, ci.codice_comune
ORDER BY ci.anno, codice_istat_comune
