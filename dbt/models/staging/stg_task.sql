-- Taches (echeances, appels, clotures) : typage uniquement.
-- Aucune ligne filtree, aucune valeur corrigee, noms de colonnes Salesforce conserves
-- (les regles metier vivent dans intermediate/ et marts/).
-- Colonnes non citees ci-dessous : restent en texte (VARCHAR).

select * replace (
    {{ sf_date('ActivityDate') }} as ActivityDate,
    {{ sf_datetime('CompletedDateTime') }} as CompletedDateTime,
    {{ sf_datetime('CreatedDate') }} as CreatedDate,
    {{ sf_datetime('LastModifiedDate') }} as LastModifiedDate,
    {{ sf_bool('IsClosed') }} as IsClosed,
    {{ sf_bool('IsArchived') }} as IsArchived,
    {{ sf_bool('IsHighPriority') }} as IsHighPriority,
    {{ sf_bool('IsReminderSet') }} as IsReminderSet,
    cast(CallDurationInSeconds as integer) as CallDurationInSeconds,
    cast(WhoCount as integer) as WhoCount,
    cast(WhatCount as integer) as WhatCount
)
from {{ source('raw', 'task') }}
