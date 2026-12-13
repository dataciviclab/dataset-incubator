-- clean.sql: BES dei territori (BesT) — ISTAT via DBnomics (DF_BES_TERRIT_0)
--
-- Grano: anno x territorio x indicatore x sesso.
-- `RAW`: serie_code, provider, dataset, FREQ, REF_AREA, DOMAIN, DATA_TYPE,
--        SEX, EDITION, TIME_PERIOD, OBS_VALUE (plugin dbnomics).
--
-- Edizione: DBnomics serve **una sola edizione** per volta (oggi 2025) ma
-- quando ne pubblica una nuova la sostituisce; il filtro su EDITION = max
-- evita righe doppie se per un periodo convivono due edizioni.
--
-- Etichette: codelist condivisi. Se un codice non è in codelist il clean
-- NON perde la riga: `coalesce` tiene il codice (drift visibile, non
-- silenzioso). Quando ISTAT aggiunge indicatori va rigenerata
-- `codelists/istat_bes_indicatori.csv` (scripts/build_codelist.py).

with src as (
    select *
    from raw_input
    where normalize_string(FREQ) = 'A'
      and cast_int(TIME_PERIOD) is not null
      and cast_double(OBS_VALUE) is not null
),
ed as (
    select max(normalize_string(EDITION)) as edizione
    from src
)
select
    cast_int(r.TIME_PERIOD) as anno,
    ed.edizione as edizione,
    normalize_string(r.REF_AREA) as territorio_codice,
    coalesce(t.nome, normalize_string(r.REF_AREA)) as territorio,
    coalesce(t.livello, 'non_classificato') as livello,
    normalize_string(r.DOMAIN) as dominio_codice,
    coalesce(i.dominio, normalize_string(r.DOMAIN)) as dominio,
    normalize_string(r.DATA_TYPE) as indicatore_codice,
    coalesce(i.indicatore, normalize_string(r.DATA_TYPE)) as indicatore,
    coalesce(i.unita_misura, '') as unita_misura,
    normalize_string(r.SEX) as sesso_codice,
    case normalize_string(r.SEX)
        when 'M' then 'maschi'
        when 'F' then 'femmine'
        when 'T' then 'totale'
        else normalize_string(r.SEX)
    end as sesso,
    round(cast_double(r.OBS_VALUE), 4) as valore
from src r
cross join ed
left join read_csv('{support.territori.path}', auto_detect=true, header=true) t
    on t.ref_area = normalize_string(r.REF_AREA)
left join read_csv('{support.indicatori.path}', auto_detect=true, header=true) i
    on i.codice = normalize_string(r.DATA_TYPE)
where normalize_string(r.EDITION) = ed.edizione
