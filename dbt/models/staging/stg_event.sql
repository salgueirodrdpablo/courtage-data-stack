-- Rendez-vous : typage uniquement.
-- Aucune ligne filtree, aucune valeur corrigee, noms de colonnes Salesforce conserves
-- (les regles metier vivent dans intermediate/ et marts/).
-- Colonnes non citees ci-dessous : restent en texte (VARCHAR).

select * replace (
    {{ sf_date('ActivityDate') }} as ActivityDate,
    {{ sf_date('EndDate') }} as EndDate,
    {{ sf_datetime('ActivityDateTime') }} as ActivityDateTime,
    {{ sf_datetime('StartDateTime') }} as StartDateTime,
    {{ sf_datetime('EndDateTime') }} as EndDateTime,
    {{ sf_datetime('ReminderDateTime') }} as ReminderDateTime,
    {{ sf_datetime('CreatedDate') }} as CreatedDate,
    {{ sf_datetime('LastModifiedDate') }} as LastModifiedDate,
    {{ sf_bool('IsAllDayEvent') }} as IsAllDayEvent,
    {{ sf_bool('IsReminderSet') }} as IsReminderSet,
    cast(DurationInMinutes as integer) as DurationInMinutes,
    cast(WhoCount as integer) as WhoCount,
    cast(WhatCount as integer) as WhatCount
)
from {{ source('raw', 'event') }}
