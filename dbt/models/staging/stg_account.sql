-- Comptes (personnes et entreprises) : typage uniquement.
-- Aucune ligne filtree, aucune valeur corrigee, noms de colonnes Salesforce conserves
-- (les regles metier vivent dans intermediate/ et marts/).
-- Colonnes non citees ci-dessous : restent en texte (VARCHAR).

select * replace (
    {{ sf_date('PersonBirthdate') }} as PersonBirthdate,
    {{ sf_date('Date_debut_assistanat__c') }} as Date_debut_assistanat__c,
    {{ sf_date('Date_debut_assistanat__pc') }} as Date_debut_assistanat__pc,
    {{ sf_datetime('CreatedDate') }} as CreatedDate,
    {{ sf_datetime('LastModifiedDate') }} as LastModifiedDate,
    {{ sf_bool('IsPersonAccount') }} as IsPersonAccount,
    {{ sf_bool('Decede__pc') }} as Decede__pc
)
from {{ source('raw', 'account') }}
