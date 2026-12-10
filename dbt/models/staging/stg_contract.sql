-- Polices d'assurance : typage uniquement.
-- Aucune ligne filtree, aucune valeur corrigee, noms de colonnes Salesforce conserves
-- (les regles metier vivent dans intermediate/ et marts/).
-- Colonnes non citees ci-dessous : restent en texte (VARCHAR).

select * replace (
    {{ sf_date('StartDate__c') }} as StartDate__c,
    {{ sf_date('EndDate__c') }} as EndDate__c,
    {{ sf_date('Echeance_principale__c') }} as Echeance_principale__c,
    {{ sf_date('Date_de_resiliation__c') }} as Date_de_resiliation__c,
    {{ sf_datetime('CreatedDate') }} as CreatedDate,
    {{ sf_datetime('LastModifiedDate') }} as LastModifiedDate
)
from {{ source('raw', 'contract__c') }}
