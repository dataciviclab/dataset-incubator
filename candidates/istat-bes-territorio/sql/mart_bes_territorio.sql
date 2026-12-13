-- mart_bes_territorio: BES dei territori in forma lunga, con etichette.
--
-- Grano: anno x territorio x indicatore x sesso (stesso grano del clean,
-- proiezione analitica: niente codici tecnici della fonte, ordine stabile).
--
-- ⚠️ `livello` serve a NON sommare livelli diversi: Italia, ripartizioni,
-- regioni, province e aggregati convivono nella stessa tabella. Per le
-- province: `livello = 'provincia'`. Per le regioni: `livello = 'regione'`.

select
    anno,
    edizione,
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
    valore
from clean_input
where valore is not null
order by dominio_codice, indicatore_codice, sesso_codice, territorio_codice, anno
