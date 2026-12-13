-- mart_bes_ultimo: primo e ultimo dato disponibile per territorio x
-- indicatore x sesso, con variazione assoluta.
--
-- A cosa serve: gli indicatori BesT non sono aggiornati tutti allo stesso
-- anno (nel 2024 alcuni si fermano al 2023, altri al 2022). Questa tabella
-- dà, per ogni serie, l'ultimo valore realmente osservato — così una mappa
-- o un ranking non mescola anni diversi senza dichiararlo.
--
-- `n_anni` = numero di osservazioni della serie. Se è 1 la serie è mono-anno:
-- `variazione` è NULL (non 0), perché "una sola osservazione" non è
-- "nessun cambiamento". `anno_primo`/`anno_ultimo` restano valorizzati.
--
-- ⚠️ `variazione` è nella stessa unità dell'indicatore: per gli indicatori
-- in % è una differenza in punti percentuali, non una variazione relativa.

with base as (
    select
        territorio_codice,
        territorio,
        livello,
        dominio_codice,
        dominio,
        indicatore_codice,
        indicatore,
        unita_misura,
        sesso_codice,
        sesso,
        anno,
        valore
    from clean_input
    where valore is not null
),
ordinata as (
    select
        *,
        count(*) over (
            partition by territorio_codice, indicatore_codice, sesso_codice
        ) as n_anni,
        row_number() over (
            partition by territorio_codice, indicatore_codice, sesso_codice
            order by anno
        ) as pos_primo,
        row_number() over (
            partition by territorio_codice, indicatore_codice, sesso_codice
            order by anno desc
        ) as pos_ultimo
    from base
),
primo as (
    select * from ordinata where pos_primo = 1
),
ultimo as (
    select * from ordinata where pos_ultimo = 1
)
select
    u.territorio_codice,
    u.territorio,
    u.livello,
    u.dominio_codice,
    u.dominio,
    u.indicatore_codice,
    u.indicatore,
    u.unita_misura,
    u.sesso_codice,
    u.sesso,
    u.n_anni,
    p.anno as anno_primo,
    p.valore as valore_primo,
    u.anno as anno_ultimo,
    u.valore as valore_ultimo,
    case
        when p.anno <> u.anno then round(u.valore - p.valore, 4)
    end as variazione
from ultimo u
inner join primo p
    on p.territorio_codice = u.territorio_codice
   and p.indicatore_codice = u.indicatore_codice
   and p.sesso_codice = u.sesso_codice
