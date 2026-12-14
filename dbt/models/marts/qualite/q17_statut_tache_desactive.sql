-- Q17 · MAJEUR · Taches portant une valeur de statut desactivee.
-- Sur TOUTES les taches : « Termine » est desactive ET clos. = v_q17_statut_tache_desactive

select t.Id as tache_id, trim(coalesce(t.Status, '')) as statut,
       case trim(coalesce(t.Status, ''))
            when 'Non démarré' then 'Not Started'
            when 'Terminé'     then 'Completed'
            when 'In Progress' then 'Open'
            else '(inconnu)' end as valeur_cible,
       cast(t.CreatedDate as date) as cree_le, t.Subject as objet,
       t.OwnerId as proprietaire_id, t.AccountId as compte_id
from {{ ref('stg_task') }} as t
where trim(coalesce(t.Status, '')) in ('Non démarré', 'In Progress', 'Terminé')
