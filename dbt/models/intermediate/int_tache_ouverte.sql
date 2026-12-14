-- Taches ouvertes : DEFINITION CANONIQUE de la cloture.
-- Liste d'EXCLUSION volontaire : un statut nouveau ou inconnu reste OUVERT,
-- donc visible, au lieu de disparaitre des comptages.
-- « Termine » est un libelle desactive porte par zero enregistrement :
-- un filtre Status <> 'Terminé' seul n'exclurait rien.
-- Traduction de v_tache_ouverte (scripts/sql/03_vues_complement.sql).

select t.*
from {{ ref('stg_task') }} as t
where trim(coalesce(t.Status, '')) not in ('Completed', 'Terminé', 'Terminée', 'Closed')
