-- Q14 · MINEUR · Polices aux dates incoherentes (debut apres fin, ou apres
-- l'echeance principale). = v_q14_dates_incoherentes
-- En SQLite, les dates etaient comparees comme du TEXTE ('2026-01-31' > ...),
-- ce qui marche tant que le format est AAAA-MM-JJ. Ici ce sont de vraies dates.

select c.Id, c.Name, c.Account__c, c.StartDate__c, c.EndDate__c, c.Echeance_principale__c,
       case when c.StartDate__c > c.EndDate__c and c.StartDate__c > c.Echeance_principale__c then 'Les deux'
            when c.StartDate__c > c.EndDate__c then 'Début après fin'
            else 'Début après échéance' end as incoherence
from {{ ref('stg_contract') }} as c
where c.Account__c is not null
  and (c.StartDate__c > c.EndDate__c or c.StartDate__c > c.Echeance_principale__c)
