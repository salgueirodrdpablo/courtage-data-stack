-- E-mails : typage uniquement.
-- Aucune ligne filtree, aucune valeur corrigee, noms de colonnes Salesforce conserves
-- (les regles metier vivent dans intermediate/ et marts/).
-- Colonnes non citees ci-dessous : restent en texte (VARCHAR).

select * replace (
    {{ sf_datetime('MessageDate') }} as MessageDate,
    {{ sf_datetime('CreatedDate') }} as CreatedDate,
    {{ sf_bool('Incoming') }} as Incoming
)
from {{ source('raw', 'emailmessage') }}
