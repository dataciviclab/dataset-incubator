# istat-bes-territorio

**BES dei territori (BesT): 67 indicatori di benessere per 139 territori, serie 2004-2024** — ISTAT, edizione 2025, via **DBnomics**.

## Domanda civica

Quanto pesa il luogo di nascita sul benessere di una persona? Il BES misura la qualità della vita su 12 dimensioni (salute, istruzione, lavoro, reddito, relazioni, politica, sicurezza, ambiente, servizi…) e il **BesT** le porta a livello provinciale. È la base per rispondere a domande che nessun indicatore singolo copre: *quali territori accumulano svantaggi su più dimensioni? il divario Nord-Sud è uniforme o cambia per dominio? la spesa pubblica di un territorio si vede nei suoi indicatori?*

La tensione: il dibattito pubblico misura lo sviluppo col PIL (nazionale, senza geografia), mentre il benessere che le persone vivono è **locale e multidimensionale** — e i 107 territori non si muovono insieme.

## Fonte

- **Ente**: ISTAT — "BES dei territori", edizione 2025 (67 indicatori provinciali, serie 2004-2024)
- **Canale**: **DBnomics** (`type: dbnomics`, provider `ISTAT`, dataset `DF_BES_TERRIT_0`, unione dei dataflow per dominio `DF_BES_TERRIT_1..12`)
- **Perché non SDMX**: l'endpoint `esploradati` è rate-limited (5 req/min, ban 1–2 giorni per IP) e il flusso BesT espone ~195k osservazioni. Il mirror serve le stesse **14.253 serie** (67 indicatori × 139 territori × sesso) in un fetch unico.
- **Etichette**: `codelists/istat_territori.csv` (condiviso) + `codelists/istat_bes_indicatori.csv` (generato dalle tavole ufficiali BesT, `scripts/build_codelist.py`)

## Copertura (misurata sul run)

| Dimensione | Valore |
|---|---|
| Indicatori | **67** (11 domini; Benessere soggettivo assente a livello territoriale) |
| Territori | **139** = Italia + 5 ripartizioni + 19 regioni + 111 province + **3 aggregati** (`ITCD` Nord, `ITFG` Mezzogiorno, `ITDA` Trentino AA) |
| Anni | **2004-2024**, 168.204 osservazioni |
| Sesso | 3 valori per **19** indicatori (M/F/T), solo totale per **48** |
| Serie con almeno un valore | **14.231** su 14.253 (22 serie vuote nella fonte) |
| Freschezza | solo **19** indicatori arrivano al 2024; **21** si fermano al 2022 o prima |

## Perché vale la pena

- **Unicità**: nessun altro dataset del Lab copre 67 indicatori sociali/ambientali alla granularità **provinciale**. Eurostat e gli altri flussi ISTAT in Lab coprono singoli temi (occupazione, pendolarismo, ASIA, Gini).
- **Join pronti**: le chiavi sono **codici NUTS/ISTAT** (`IT`, `ITC1`, `ITC45`, `IT108`…), le stesse di `istat_occupazione_provinciale`, `istat_pendolarismo_od`, `istat_gini_regionale`, `istat_asia_ul`, `istat_elenco_comuni`.
- **Misura la disuguaglianza territoriale, non la media nazionale**: nel 2024 la speranza di vita va da **81,4 anni (Napoli)** a **84,9 (Lecco, Treviso)** — 3,5 anni tra province dello stesso Paese.

## Output

- `mart_bes_territorio` — forma lunga: anno × territorio × indicatore × sesso, con `dominio`, `indicatore`, `unita_misura`, `livello`, `valore` (168.204 righe)
- `mart_bes_ultimo` — per ogni serie: `n_anni`, primo/ultimo anno osservato, `valore_ultimo`, `variazione` (14.231 righe). Serve a non mescolare anni diversi in mappe e ranking.

## Perimetro v0

- **Tutti i livelli territoriali convivono** nella stessa tabella, marcati in `livello`: `nazionale`, `ripartizione`, `regione`, `provincia`, `aggregato`.
  - Province: `livello = 'provincia'` (111 codici; **107** con dato al 2024)
  - Regioni: `livello = 'regione'` (19 — **il Trentino-Alto Adige compare come `aggregato` `ITDA`, con le PA `ITD10`/`ITD20` a livello provincia**)
  - Aggregati: `livello = 'aggregato'` (3 — `ITDA` Trentino AA, **`ITCD` Nord e `ITFG` Mezzogiorno**). `ITCD` e `ITFG` sono **macro-aree**, non ripartizioni: si sovrappongono alle 5 ripartizioni NUTS1 (Nord = Nord-ovest + Nord-est, Mezzogiorno = Sud + Isole) e quindi anche a regioni e province.
  - ⚠️ **Non sommare righe di livelli diversi**: Italia + ripartizioni + regioni + province + macro-aree si sovrappongono.
- `ITG2A`/`ITG2B`/`ITG2C` (Ogliastra, Medio Campidano, Carbonia-Iglesias) sono **province soppresse nel 2016**: hanno serie storiche ma nessun dato corrente.
- Il valore è nella **unità dell'indicatore** (`unita_misura`): non confrontare valori tra indicatori diversi; `variazione` in `mart_bes_ultimo` è assoluta (per gli indicatori in % è una differenza in punti percentuali).
- **Serie mono-anno**: 244 serie hanno una sola osservazione (`n_anni = 1`), per loro `variazione` è **NULL**, non 0 — una sola osservazione non è "nessun cambiamento".
- L'**edizione** è nel campo `edizione` (oggi `2025`): ISTAT riscrive le serie a ogni edizione, non le accoda.

## Criterio di promozione

- Allineare alla prossima edizione (2026: 76 indicatori, dati al 2025) quando il mirror o una call SDMX mirata la espongono
- Scheda Explorer: un dataset multi-indicatore richiede `series_by` (dominio/indicatore) e una vista "ultimo anno"
- Un join dimostrativo con un dataset già pubblicato (es. occupazione provinciale o spesa/bilancio) prima di dichiarare il valore analitico

## Stato

`candidate` — run verificato 2026-12-12: clean **168.204** righe, mart **182.435** righe, **readiness ready (6/8 ok, 0 fail)**.

## Note tecniche

- Canale DBnomics: un fetch unico paginato (15 pagine × 1.000 serie); ~3 minuti end-to-end.
- Il clean filtra `EDITION = max(EDITION)` per non duplicare righe quando il mirror passerà all'edizione 2026 mantenendo la 2025.
- Etichette indicatori: se ISTAT aggiunge codici, il clean **non perde righe** (tiene il codice) ma va rigenerata la codelist: `python scripts/build_codelist.py --out ../../codelists/istat_bes_indicatori.csv`.
