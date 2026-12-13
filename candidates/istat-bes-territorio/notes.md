# Notes — istat-bes-territorio

## Stato

Candidate — run **ready** (6/8 check ok, 0 fail) del 2026-12-12.
Edizione BesT **2025** (67 indicatori provinciali), serie 2004-2024.

| Layer | Righe |
|---|---|
| raw (serie DBnomics) | 14.253 serie → 168.204 osservazioni |
| clean | 168.204 × 13 colonne |
| `mart_bes_territorio` | 168.204 |
| `mart_bes_ultimo` | 14.231 (67 indicatori × 139 territori × sesso, meno 22 serie vuote) |

`mart_bes_ultimo` espone `n_anni`: **244 serie sono mono-anno** (`n_anni = 1`) e per
loro `variazione` è NULL, non 0. Le serie con `variazione = 0` e più di un anno
sono 483: cambiamenti reali nulli, non assenza di storia.

## Canale: perché DBnomics e non SDMX

- `esploradati.istat.it` limita a **~5 req/min per IP con ban 1–2 giorni** (documentato in `toolkit/docs/dbnomics-source.md`). Il flusso `DF_BES_TERRIT` espone ~195k osservazioni: un fetch unico è fuori budget.
- Durante il lavoro l'IP è stato effettivamente bloccato dopo una raffica di probe: `curl` su `dataflow` in timeout per >20s. Non è un problema del flusso, è il rate limit.
- Il mirror DBnomics espone **le stesse 14.253 serie** dell'edizione 2025 (67 indicatori × 139 territori × sesso), con codici NUTS in chiaro. Fetch completo: 15 pagine, ~3 min.
- `opensdmx` (CLI già in venv) **non è una cache dei dati**: mette in cache solo dataflow/codelist/constraints. Non risolve il rate limit sulle osservazioni.

## Freschezza: 2025 vs 2026

- **Edizione 2025** (questa): 67 indicatori, dati al 2024. Tavole ufficiali `.zip` + DBnomics allineati (verificato: 14.253 righe in entrambi).
- **Edizione 2026** (solo SDMX, `DF_BES_TERRIT` ed. 2026): **76 indicatori, 139 territori, 2004-2025**, 194.865 osservazioni. Nove indicatori in più, un anno in più.
- Le tavole xlsx dell'edizione 2026 **non sono ancora pubblicate** sulla pagina "Il Bes dei territori" (ultima diffusione "Dati": 1 luglio 2025).
- Aggiornamento: 1–2 call SDMX mirate (`data/IT1,DF_BES_TERRIT,1.0/A.....2026?format=csv`, 21 MB) quando il rate limit lo consente, oppure attendere il mirror. Il clean è già pronto (`EDITION = max`).

## Etichette (codelist)

- `codelists/istat_territori.csv` — condiviso: `ref_area, nome, livello`. Copre **139/139** codici BesT.
  - **Correzione applicata (2026-12-12)**: 9 province erano marcate `aggregato` dalla regola sulla forma del codice (`IT[C-G][1-9][1-9]`): `ITC20` (Aosta), `ITC4A` (Cremona), `ITC4B` (Mantova), `ITD10` (Bolzano), `ITD20` (Trento), `ITE1A` (Grosseto), `ITG2A/2B/2C` (Sardegna, province soppresse 2016). Ora `provincia`. Nessun consumer filtra `livello='provincia'`, ma il flag `aggregato` di `istat-cittadinanze`/`istat-migrazioni`/`istat-permessi`/`istat-stranieri-residenti` cambia per quei codici.
- `codelists/istat_bes_indicatori.csv` — `codice,dominio_codice,dominio,indicatore,unita_misura,fonte` (67 righe), generato da `scripts/build_codelist.py` sulle **tavole ufficiali**, non dal foglio `Metadati`:
  - il foglio Metadati raggruppa per blocco con celle sparse e classifica `12SER002` ("Bambini che hanno usufruito dei servizi comunali per l'infanzia") sotto *Istruzione e formazione*;
  - il file dati assegna il dominio per riga: il clean usa **quello** (e `DOMAIN` di DBnomics concorda).
  - I codici provinciali hanno suffissi propri (`P`, `-N22`, `-N25`) che **non** sono varianti del codice nazionale: `04BEC002` è "disuguaglianza del reddito netto", `04BEC002P` è "retribuzione media annua". Da qui la codelist dedicata: i nomi non si ricavano dal metadata nazionale.

## Cautele

- **Non sommare i livelli**: `livello` distingue nazionale/ripartizione/regione/provincia/aggregato. Trentino-Alto Adige esiste solo come `aggregato` (`ITDA`); le due PA sono `provincia`. Gli altri due aggregati sono **macro-aree**: `ITCD` (Nord) e `ITFG` (Mezzogiorno), che si sovrappongono alle ripartizioni.
- **Anni diversi per indicatore**: solo 19 indicatori arrivano al 2024, 21 si fermano al 2022 o prima. Usare `mart_bes_ultimo` (con `anno_ultimo`) per mappe e classifiche; non assumere "2024" come anno comune.
- **Unità diverse**: 34 unità di misura (percentuali, euro, per 100.000 abitanti, µg/m³…). Nessun confronto tra indicatori senza normalizzazione esplicita.
- **Sesso solo per 19 indicatori**: gli altri 48 hanno la sola riga `T`. Non trattare `T` come somma di M+F in quei casi (non ci sono M e F).
- **Edizione, non serie append**: ISTAT riscrive le revisioni a ogni edizione; confronti 2025 vs 2026 vanno fatti a parità di edizione o dichiarando la revisione.
- **Niente indici compositi "BES" nostri**: il rapporto ISTAT standardizza (z-score) per la propria sintesi. Un indice costruito in Lab va etichettato come elaborazione nostra, non come indicatore BES.

## Run

```bash
cd candidates/istat-bes-territorio   # o dalla root del repo con -c
toolkit run preflight -c dataset.yml
toolkit run -c dataset.yml --year 2024      # raw+clean+mart, ~3 min
toolkit inspect -c dataset.yml -y 2024      # readiness
toolkit inspect config -c dataset.yml -l mart -m sql --mart-name mart_bes_ultimo \
  --sql "SELECT dominio, count(DISTINCT indicatore_codice) FROM data GROUP BY 1 ORDER BY 2 DESC"
```

## Numeri di controllo (verificati sul mart)

| Indicatore | Italia |
|---|---|
| Speranza di vita (01SAL001, totale) | 83,4 (2024) |
| Tasso di occupazione 20-64 (03LAV001-N22) | 67,1 (2024) |
| Retribuzione media annua (04BEC002P) | 23.630 € (2023) |
| Denunce furto in abitazione (07SIC004P) | 250,3 per 100k (2023) |
| Raccolta differenziata (10AMB017) | 66,6% (2023) |

Speranza di vita 2024 per provincia: **81,4** (Napoli) → **84,9** (Lecco, Treviso), 107 province con dato.
