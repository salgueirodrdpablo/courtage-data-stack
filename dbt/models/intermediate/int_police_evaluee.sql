-- Polices evaluables par les controles qui joignent le compte :
-- celles dont le compte est dans le perimetre. Traduction de v_police_evaluee.

select c.*
from {{ ref('stg_contract') }} as c
inner join {{ ref('int_compte_perimetre') }} as a
    on a.Id = c.Account__c
