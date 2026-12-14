-- Q09 · MAJEUR · Polices en cours sans compagnie. = v_q09_polices_sans_compagnie

select c.Id, c.Name, a.Name as compte, a.Statut_du_Compte__c as statut_compte
from {{ ref('stg_contract') }} as c
join {{ ref('int_compte_perimetre') }} as a on a.Id = c.Account__c
where c.Supplier__c is null
  and (c.Status__c = 'Active' or c.Status__c = 'Contrôle Réception' or c.Status__c is null)
