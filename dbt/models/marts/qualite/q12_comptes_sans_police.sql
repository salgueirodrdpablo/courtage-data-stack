-- Q12 · MAJEUR · Comptes sans police, ni sur eux ni sur un compte lie,
-- HORS comptes « En negociation » (exclusion propre a la regle, pas au perimetre).
-- = v_q12_comptes_sans_police

select a.Id, a.Name, cast(a.CreatedDate as date) as creation, a.Statut_du_Compte__c as statut
from {{ ref('int_compte_perimetre_hors_negociation') }} as a
where not exists (select 1 from {{ ref('stg_contract') }} c where c.Account__c = a.Id)
  and not exists (select 1 from {{ ref('stg_accountpartner') }} ap
                  join {{ ref('stg_contract') }} c on c.Account__c = ap.Secondary_Account__c
                  where ap.Primary_Account__c = a.Id)
  and not exists (select 1 from {{ ref('stg_accountpartner') }} ap
                  join {{ ref('stg_contract') }} c on c.Account__c = ap.Primary_Account__c
                  where ap.Secondary_Account__c = a.Id)
