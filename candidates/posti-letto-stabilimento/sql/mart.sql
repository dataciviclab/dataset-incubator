-- Mart: Posti letto per regione, disciplina e anno
SELECT
    ci.anno,
    ci.descrizione_regione,
    ci.codice_regione,
    ci.descrizione_disciplina,
    ci.codice_disciplina,
    ci.tipo_di_disciplina,
    -- codice_struttura non è univoco tra aziende e subcodice è spesso NULL:
    -- identità = azienda|struttura|subcodice con COALESCE (|| con NULL darebbe NULL)
    COUNT(DISTINCT COALESCE(CAST(ci.codice_azienda AS VARCHAR), '') || '|' || COALESCE(CAST(ci.codice_struttura AS VARCHAR), '') || '|' || COALESCE(CAST(ci.subcodice AS VARCHAR), '')) AS strutture_con_reparto,
    SUM(ci.posti_letto_degenza_ordinaria) AS tot_posti_letto_degenza_ordinaria,
    SUM(ci.posti_letto_day_hospital) AS tot_posti_letto_day_hospital,
    SUM(ci.posti_letto_day_surgery) AS tot_posti_letto_day_surgery,
    SUM(ci.totale_posti_letto) AS tot_posti_letto,
    SUM(ci.n_reparti) AS tot_reparti
FROM clean_input ci
GROUP BY ci.anno, ci.descrizione_regione, ci.codice_regione,
         ci.descrizione_disciplina, ci.codice_disciplina, ci.tipo_di_disciplina
ORDER BY ci.anno, ci.descrizione_regione, ci.descrizione_disciplina
