-- La fonte INPS (dataset_6002.csv) e' UTF-8 valido ma con la "a accentata"
-- codificata due volte all'origine: al posto di U+00E0 compare la coppia
-- U+00C3 U+00A0 (si legge "contabilitÃ  separata"). E' l'unica sequenza non
-- ASCII del file e colpisce gestione e tgestio. Si ripristina qui, nel dato,
-- su tutte le colonne testuali (issue #984).
with base as (
    select
        cast_int("Anno_decorrenza") as anno,
        case "Trimestrale"
            when 'I trimestre' then 1
            when 'II trimestre' then 2
            when 'III trimestre' then 3
            when 'IV trimestre' then 4
            else null
        end as trimestre,
        replace(normalize_string("SESSO"), chr(195) || chr(160), chr(224)) as sesso,
        replace(normalize_string("classe_eta"), chr(195) || chr(160), chr(224)) as classe_eta,
        replace(normalize_string("classe_importo"), chr(195) || chr(160), chr(224)) as classe_importo,
        replace(normalize_string("area_geografica"), chr(195) || chr(160), chr(224)) as area_geografica,
        replace(normalize_string("gestione"), chr(195) || chr(160), chr(224)) as gestione,
        replace(normalize_string("tgestio"), chr(195) || chr(160), chr(224)) as tipo_gestione,
        replace(normalize_string("Categoria"), chr(195) || chr(160), chr(224)) as categoria,
        replace(normalize_string("Regione"), chr(195) || chr(160), chr(224)) as regione,
        cast_double("Numero_pensioni") as numero_pensioni
    from raw_input
)
select
    anno,
    trimestre,
    sesso,
    classe_eta,
    classe_importo,
    area_geografica,
    gestione,
    tipo_gestione,
    categoria,
    regione,
    numero_pensioni
from base
where anno between 2020 and 2024
  and trimestre between 1 and 4
  and regione is not null
  and regione <> ''
  and numero_pensioni is not null;
