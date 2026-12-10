-- Devis : typage uniquement.
-- Aucune ligne filtree, aucune valeur corrigee, noms de colonnes Salesforce conserves
-- (les regles metier vivent dans intermediate/ et marts/).
-- Colonnes non citees ci-dessous : restent en texte (VARCHAR).

select * replace (
    {{ sf_date('ExpirationDate') }} as ExpirationDate,
    {{ sf_datetime('CreatedDate') }} as CreatedDate,
    {{ sf_datetime('LastModifiedDate') }} as LastModifiedDate,
    cast(Montant_total__c as double) as Montant_total__c,
    cast(TotalPrice as double) as TotalPrice,
    cast(GrandTotal as double) as GrandTotal
)
from {{ source('raw', 'quote') }}
