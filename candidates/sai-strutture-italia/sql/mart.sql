-- SAI Strutture: aggregazione per regione × anno × tipologia struttura
-- La fonte ha due snapshot per il 2022 (lug/dic) e il 2023 (set/dic): si usa
-- l'ultimo per anno, altrimenti capienza e presenze vengono sommate due volte.
WITH ultimo AS (
    SELECT
        *,
        MAX(data_rilevazione) OVER (PARTITION BY anno) AS max_data_rilevazione
    FROM clean_input
)
SELECT
    a.anno,
    a.regione_codice_istat,
    a.regione_denominazione,
    a.sai_struttura_tipologia,
    a.sai_progetto_tipologia,
    COUNT(DISTINCT a.sai_struttura_id) AS strutture,
    SUM(a.capienza) AS capienza_totale,
    SUM(a.presenze_giornaliere) AS presenze_totali
FROM ultimo a
WHERE a.data_rilevazione = a.max_data_rilevazione
GROUP BY a.anno, a.regione_codice_istat, a.regione_denominazione,
         a.sai_struttura_tipologia, a.sai_progetto_tipologia
ORDER BY a.anno, a.regione_denominazione
