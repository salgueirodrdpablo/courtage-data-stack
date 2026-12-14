{{ config(materialized='table') }}
-- Cle de rapprochement des comptes pour Q07 (doublons).
-- Traduction de v_compte_norm + calc_compte_cle (scripts/sql/02_doublons.sql).
-- Perimetre : comptes REELS, pas le perimetre de travail (un doublon a souvent
-- un exemplaire Actif et un exemplaire sans statut).
-- Materialise en table : relu par plusieurs modeles (mots, paires, niveaux).

with norm as (
    select
        a.Id,
        a.Name,
        coalesce(a.IsPersonAccount, false)            as est_personne,
        a.Statut_du_Compte__c                         as statut,
        cast(a.CreatedDate as date)                   as creation,
        a.PersonBirthdate                             as naissance,
        {{ lower_ascii("trim(coalesce(nullif(trim(a.PersonEmail), ''), nullif(trim(a.Business_Email__c), ''), nullif(trim(a.Adresse_e_mail_secondaire__c), '')))") }} as mail,
        coalesce(nullif(trim(a.BillingPostalCode), ''),
                 nullif(trim(a.PersonMailingPostalCode), ''))  as npa,
        (select count(*) from {{ ref('stg_contract') }} c where c.Account__c = a.Id) as nb_polices,
        (select count(*) from {{ ref('stg_contact') }} ct where ct.AccountId = a.Id) as nb_contacts,
        case when coalesce(a.Phone, a.Telephone_Mobile_2__c, a.PersonHomePhone,
                           a.PersonMobilePhone, a.Adresse_e_mail_secondaire__c,
                           a.Business_Email__c, a.PersonEmail) is not null
             then 1 else 0 end                        as joignable,
        {{ nom_normalise('a.Name') }}                 as nom_norm
    from {{ ref('int_compte_reel') }} as a
)

select
    n.*,
    (select count(*) from {{ ref('int_compte_mot') }} w where w.Id = n.Id) as nb_mots
from norm as n
