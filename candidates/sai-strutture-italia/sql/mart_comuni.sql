-- Mart: Strutture SAI per comune e anno (ultimo snapshot dell'anno)
WITH ultimo AS (
    SELECT
        *,
        MAX(data_rilevazione) OVER (PARTITION BY anno) AS max_data_rilevazione
    FROM clean_input
)
SELECT
    a.anno,
    a.comune_codice_istat AS codice_istat_comune,
    MAX(a.comune_denominazione) AS comune,
    MAX(a.regione_denominazione) AS regione_denominazione,
    COUNT(DISTINCT a.sai_struttura_id) AS strutture,
    SUM(a.capienza) AS capienza_totale,
    SUM(a.presenze_giornaliere) AS presenze_totali
FROM ultimo a
WHERE a.data_rilevazione = a.max_data_rilevazione
  AND a.comune_codice_istat IS NOT NULL
GROUP BY a.anno, a.comune_codice_istat
ORDER BY a.anno, codice_istat_comune
