-- Comptes reels : hors compagnies partenaires, hors jeux d'essai,
-- crees apres la mise en service (01.09.2023), personnes vivantes.
-- Traduction de v_compte_reel (scripts/sql/00_vues.sql).
--
-- PIEGE SQLite -> DuckDB : LIKE ignore la casse en SQLite (sur l'ASCII),
-- mais la respecte en DuckDB. Pour retrouver exactement le meme perimetre,
-- les filtres de nom utilisent ILIKE (insensible a la casse).
-- Le filtre sur l'Id reste en LIKE : un Id Salesforce est sensible a la casse.

select a.*
from {{ ref('stg_account') }} as a
where a.Id not like '001CIE0000%'
  and a.Name not ilike '%SAMPLE%'
  and a.Name not ilike '%test%'
  and a.Name not ilike '%inacti%'
  and a.CreatedDate >= timestamp '2023-09-01'   -- substr(CreatedDate, 1, 10) >= '2023-09-01'
  and coalesce(a.Decede__pc, false) = false
