-- Pistes : typage uniquement.
-- Aucune ligne filtree, aucune valeur corrigee, noms de colonnes Salesforce conserves
-- (les regles metier vivent dans intermediate/ et marts/).
-- Colonnes non citees ci-dessous : restent en texte (VARCHAR).

select * replace (
    {{ sf_date('Date_de_naissance__c') }} as Date_de_naissance__c,
    {{ sf_datetime('CreatedDate') }} as CreatedDate,
    {{ sf_datetime('LastModifiedDate') }} as LastModifiedDate
)
from {{ source('raw', 'lead') }}
