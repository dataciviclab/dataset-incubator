-- Mart: Centri di accoglienza per comune e anno
-- Un centro attivo = una riga: capienza/presenze sono il MAX tra le righe della
-- fonte (più convenzioni/categorie con valori diversi, non additivi).
WITH centri AS (
    SELECT
        anno,
        centro_id,
        MAX(comune_codice_istat) AS comune_codice_istat,
        MAX(comune_denominazione) AS comune_denominazione,
        MAX(regione_codice_istat) AS regione_codice_istat,
        MAX(regione_denominazione) AS regione_denominazione,
        MAX(capienza) AS capienza,
        MAX(presenze_giornaliere) AS presenze,
        AVG(costo_giornaliero_per_ospite) AS costo_giornaliero_per_ospite
    FROM clean_input
    WHERE operativita = 'ATTIVO'
      AND comune_codice_istat IS NOT NULL
    GROUP BY anno, centro_id
)
SELECT
    anno,
    comune_codice_istat AS codice_istat_comune,
    MAX(comune_denominazione) AS comune,
    MAX(regione_codice_istat) AS regione_codice_istat,
    MAX(regione_denominazione) AS regione_denominazione,
    COUNT(*) AS numero_centri,
    SUM(capienza) AS capienza_totale,
    SUM(presenze) AS presenze_totali,
    AVG(costo_giornaliero_per_ospite) AS costo_medio_giornaliero,
    SUM(presenze) / NULLIF(SUM(capienza), 0) * 100 AS tasso_occupazione_pct
FROM centri
GROUP BY anno, comune_codice_istat
ORDER BY anno, codice_istat_comune
