-- Q11 · MAJEUR · Comptes entreprise sans aucun contact. = v_q11_entreprises_sans_contact

select a.Id, a.Name, a.Statut_du_Compte__c as statut
from {{ ref('int_compte_perimetre') }} as a
where coalesce(a.IsPersonAccount, false) = false
  and not exists (select 1 from {{ ref('stg_contact') }} ct where ct.AccountId = a.Id)
