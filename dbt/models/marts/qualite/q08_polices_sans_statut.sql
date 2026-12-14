-- Q08 · MAJEUR · Polices sans statut (compte dans le perimetre). = v_q08_polices_sans_statut

select c.Id, c.Name, a.Name as compte, a.Statut_du_Compte__c as statut_compte
from {{ ref('stg_contract') }} as c
join {{ ref('int_compte_perimetre') }} as a on a.Id = c.Account__c
where c.Status__c is null
