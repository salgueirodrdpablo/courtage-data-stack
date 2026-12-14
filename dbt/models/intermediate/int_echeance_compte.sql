-- Rattachement des echeances ouvertes aux comptes (revision du 03.12.2026).
-- Une echeance compte pour un compte si elle lui est rattachee par :
--   - AccountId ;
--   - la police, l'opportunite ou le devis pose en WhatId ;
--   - son contact principal (WhoId) appartenant a ce compte ;
--   - un contact AJOUTE a la tache (TaskRelation, IsWhat faux).
-- Marqueurs : une tache datee 2090 ou apres est une consigne, jamais une echeance.
-- Grain : une ligne par (tache, compte, voie de rattachement). UNION dedoublonne.
-- Traduction de v_q18_echeance_compte.

with ech as (
    select t.Id as TaskId, t.AccountId, t.WhatId, t.WhoId
    from {{ ref('int_tache_ouverte') }} as t
    where t.ActivityDate is null
       or t.ActivityDate < date '2090-01-01'     -- substr(ActivityDate, 1, 4) < '2090'
)

select TaskId, AccountId, 'compte' as via
from ech
where AccountId is not null and trim(AccountId) <> ''

union

select e.TaskId, c.Account__c, 'police'
from ech as e
inner join {{ ref('stg_contract') }} as c on c.Id = e.WhatId
where c.Account__c is not null

union

select e.TaskId, o.AccountId, 'opportunité'
from ech as e
inner join {{ ref('stg_opportunity') }} as o on o.Id = e.WhatId
where o.AccountId is not null

union

select e.TaskId, q.AccountId, 'devis'
from ech as e
inner join {{ ref('stg_quote') }} as q on q.Id = e.WhatId
where q.AccountId is not null

union

select e.TaskId, ct.AccountId, 'contact (WhoId)'
from ech as e
inner join {{ ref('stg_contact') }} as ct on ct.Id = e.WhoId
where ct.AccountId is not null

union

select e.TaskId, ct.AccountId, 'contact ajouté (TaskRelation)'
from ech as e
inner join {{ ref('stg_taskrelation') }} as tr
    on tr.TaskId = e.TaskId and tr.IsWhat = false
inner join {{ ref('stg_contact') }} as ct on ct.Id = tr.RelationId
where ct.AccountId is not null
