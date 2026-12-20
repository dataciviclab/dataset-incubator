-- Mart: Progetti SAI per comune e anno
-- Esclude le righe senza progetto_codice (non aggregabili a un progetto) e
-- quelle senza codice comune (non joinabili).
SELECT
    a.anno,
    a.comune_codice_istat AS codice_istat_comune,
    MAX(a.comune_denominazione) AS comune,
    MAX(a.regione_denominazione) AS regione_denominazione,
    COUNT(DISTINCT a.progetto_codice) AS progetti,
    SUM(a.capienza) AS capienza_totale,
    SUM(a.presenze) AS presenze_totali
FROM clean_input a
WHERE a.progetto_codice IS NOT NULL
  AND a.comune_codice_istat IS NOT NULL
GROUP BY a.anno, a.comune_codice_istat
ORDER BY a.anno, codice_istat_comune
