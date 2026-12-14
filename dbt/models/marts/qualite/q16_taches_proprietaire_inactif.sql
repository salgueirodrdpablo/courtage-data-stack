-- Q16 · MAJEUR · Echeances OUVERTES detenues par un utilisateur inactif.
-- = v_q16_taches_proprietaire_inactif

select t.Id as tache_id, t.Subject as objet, trim(coalesce(t.Status, '')) as statut,
       t.ActivityDate as echeance, cast(t.CreatedDate as date) as cree_le,
       t.OwnerId as proprietaire_id, u.Name as proprietaire,
       t.AccountId as compte_id, t.WhatId as enregistrement_lie
from {{ ref('int_tache_ouverte') }} as t
join {{ ref('stg_user') }} as u on u.Id = t.OwnerId
where coalesce(u.IsActive, true) = false
