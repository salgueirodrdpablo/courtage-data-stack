-- Comptes lies entre eux par AccountPartner__c, dans les DEUX sens.
-- Un independant et l'entreprise a son nom sont deux comptes volontairement
-- distincts : ils ne doivent jamais etre pris pour un doublon (Q07).
-- Traduction de v_comptes_lies.

with liens as (
    select Primary_Account__c, Secondary_Account__c
    from {{ ref('stg_accountpartner') }}
    where trim(coalesce(Primary_Account__c, '')) <> ''
      and trim(coalesce(Secondary_Account__c, '')) <> ''
)

select Primary_Account__c as compte_a, Secondary_Account__c as compte_b from liens
union
select Secondary_Account__c as compte_a, Primary_Account__c as compte_b from liens
