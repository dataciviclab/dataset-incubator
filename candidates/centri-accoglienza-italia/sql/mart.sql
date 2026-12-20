-- Centri accoglienza: aggregazione per regione × anno × tipologia
-- Base: un centro attivo per anno. Lo stesso centro compare su più righe della
-- fonte (più convenzioni/categorie di ospiti con capienze diverse): capienza e
-- presenze del centro sono il MAX tra le righe, non la somma (che gonfia).
WITH centri AS (
    SELECT
        anno,
        centro_id,
        MAX(regione_codice_istat) AS regione_codice_istat,
        MAX(regione_denominazione) AS regione_denominazione,
        -- se il centro ha più tipologie nello stesso anno, etichetta esplicita
        -- invece di sceglierne una arbitrariamente
        CASE WHEN COUNT(DISTINCT tipologia_centro) > 1 THEN 'MULTIPLA'
             ELSE MAX(tipologia_centro) END AS tipologia_centro,
        MAX(capienza) AS capienza,
        MAX(presenze_giornaliere) AS presenze,
        AVG(costo_giornaliero_per_ospite) AS costo_giornaliero_per_ospite
    FROM clean_input
    WHERE operativita = 'ATTIVO'
    GROUP BY anno, centro_id
)
SELECT
    anno,
    regione_codice_istat,
    regione_denominazione,
    tipologia_centro,
    COUNT(*) AS numero_centri,
    SUM(capienza) AS capienza_totale,
    SUM(presenze) AS presenze_totali,
    AVG(costo_giornaliero_per_ospite) AS costo_medio_giornaliero,
    SUM(presenze) / NULLIF(SUM(capienza), 0) * 100 AS tasso_occupazione_pct
FROM centri
GROUP BY anno, regione_codice_istat, regione_denominazione, tipologia_centro
ORDER BY anno, regione_denominazione, tipologia_centro
