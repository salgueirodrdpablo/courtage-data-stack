-- Q01 · BLOQUANT · Comptes sans aucun moyen de contact, a 3 niveaux :
-- ni sur le compte, ni sur un contact rattache, ni sur un compte lie
-- (dans les deux sens). Population : perimetre de travail. = v_q01_injoignables

{% set moyens = "Phone, Telephone_Mobile_2__c, PersonHomePhone, PersonMobilePhone, Adresse_e_mail_secondaire__c, Business_Email__c, PersonEmail" %}

select a.Id, a.Name, cast(a.CreatedDate as date) as creation, a.Statut_du_Compte__c as statut
from {{ ref('int_compte_perimetre') }} as a
where (a.Correspondance__c is null or a.Correspondance__c = 'E-mail')
  and coalesce({{ moyens }}) is null
  and not exists (
      select 1 from {{ ref('stg_contact') }} c
      where c.AccountId = a.Id
        and coalesce(c.Phone, c.HomePhone, c.MobilePhone, c.Email) is not null
  )
  and not exists (   -- compte lie joignable, le compte courant est le principal
      select 1 from {{ ref('stg_accountpartner') }} ap
      join {{ ref('stg_account') }} a2 on a2.Id = ap.Secondary_Account__c
      where ap.Primary_Account__c = a.Id
        and ((a2.Correspondance__c is not null and a2.Correspondance__c <> 'E-mail')
             or coalesce(a2.Phone, a2.Telephone_Mobile_2__c, a2.PersonHomePhone, a2.PersonMobilePhone,
                         a2.Adresse_e_mail_secondaire__c, a2.Business_Email__c, a2.PersonEmail) is not null)
  )
  and not exists (   -- compte lie joignable, le compte courant est le secondaire
      select 1 from {{ ref('stg_accountpartner') }} ap
      join {{ ref('stg_account') }} a2 on a2.Id = ap.Primary_Account__c
      where ap.Secondary_Account__c = a.Id
        and ((a2.Correspondance__c is not null and a2.Correspondance__c <> 'E-mail')
             or coalesce(a2.Phone, a2.Telephone_Mobile_2__c, a2.PersonHomePhone, a2.PersonMobilePhone,
                         a2.Adresse_e_mail_secondaire__c, a2.Business_Email__c, a2.PersonEmail) is not null)
  )
