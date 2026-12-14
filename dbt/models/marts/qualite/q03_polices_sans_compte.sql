-- Q03 · BLOQUANT · Polices sans compte rattache (aucun filtre de perimetre). = v_q03_polices_sans_compte

select c.Id, c.Name, c.N_de_Police__c, c.Status__c, c.Supplier__c
from {{ ref('stg_contract') }} as c
left join {{ ref('stg_account') }} as a on a.Id = c.Account__c
where a.Id is null
