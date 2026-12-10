-- Contacts rattaches aux comptes : typage uniquement.
-- Aucune ligne filtree, aucune valeur corrigee, noms de colonnes Salesforce conserves
-- (les regles metier vivent dans intermediate/ et marts/).
-- Colonnes non citees ci-dessous : restent en texte (VARCHAR).

select * replace (
    {{ sf_date('Birthdate') }} as Birthdate,
    {{ sf_datetime('CreatedDate') }} as CreatedDate,
    {{ sf_datetime('LastModifiedDate') }} as LastModifiedDate,
    {{ sf_bool('Decede__c') }} as Decede__c
)
from {{ source('raw', 'contact') }}
