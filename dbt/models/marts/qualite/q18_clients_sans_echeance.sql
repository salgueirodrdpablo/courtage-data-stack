-- Q18 · MAJEUR · Clients du perimetre de suivi sans aucune echeance ouverte,
-- quelle que soit la voie de rattachement. = v_q18_clients_sans_echeance

select a.Id, a.Name, cast(a.CreatedDate as date) as creation, a.Statut_du_Compte__c as statut
from {{ ref('int_compte_perimetre_suivi') }} as a
where not exists (select 1 from {{ ref('int_echeance_compte') }} e where e.AccountId = a.Id)
