-- Bareme des commissions : typage uniquement.
-- Aucune ligne filtree, aucune valeur corrigee, noms de colonnes Salesforce conserves
-- (les regles metier vivent dans intermediate/ et marts/).
-- Colonnes non citees ci-dessous : restent en texte (VARCHAR).

select * replace (
    {{ sf_datetime('CreatedDate') }} as CreatedDate,
    {{ sf_datetime('LastModifiedDate') }} as LastModifiedDate,
    {{ sf_bool('Active__c') }} as Active__c
)
from {{ source('raw', 'commission_price_book__c') }}
