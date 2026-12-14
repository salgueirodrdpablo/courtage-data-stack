{{ config(materialized='table') }}
-- Un mot du nom normalise par ligne, sans doublon, sans les particules et
-- formes juridiques (« de », « von », « SA »...). Sert au niveau 2 de Q07.
-- Traduction de calc_compte_mot : le WITH RECURSIVE de SQLite devient
-- string_split() + unnest() en DuckDB. La cle est recalculee ici
-- (et non lue dans int_compte_cle) pour eviter une dependance circulaire.

with cle as (
    select Id, {{ nom_normalise('Name') }} as nom_norm
    from {{ ref('int_compte_reel') }}
),

mots as (
    select Id, unnest(string_split(nom_norm, ' ')) as mot
    from cle
    where nom_norm <> ''
)

select distinct Id, mot
from mots
where mot <> ''
  and mot not in ('de', 'du', 'des', 'la', 'le', 'les', 'di', 'da', 'dos',
                  'del', 'della', 'von', 'van', 'der', 'den', 'et', 'y',
                  'sa', 'sarl', 'ag', 'gmbh', 'sas', 'ltd', 'cie', 'co')
