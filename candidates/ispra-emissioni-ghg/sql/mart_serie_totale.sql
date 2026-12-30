-- mart_serie_totale — Serie storica delle emissioni GHG totali (processi energetici)
--
-- 1 riga = 1 anno. Totale nazionale in Mt CO2 equivalente (somma dei 4 settori).
-- Serve per KPI e serie del totale nazionale senza includere il totale nella
-- tabella long dei settori (dove composition/series_by lo sommerebbero).
--
-- PK: (anno)

SELECT
    anno,
    ROUND(totale, 2) AS emissioni_mt
FROM clean_input
WHERE totale IS NOT NULL
ORDER BY anno
