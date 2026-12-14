{{ config(materialized='table') }}
-- Paires de comptes qui partagent une adresse e-mail, avec la concordance
-- de leurs noms. noms_concordants : au moins least(2, mots A, mots B) mots
-- en commun (« Jean Dupont » / « Dupont Jean » oui ; « Marie Dupont » /
-- « Jean Dupont » non : c'est le cas typique du couple).
-- Traduction de calc_paire_mail. Logique a trois valeurs conservee :
-- meme_naissance vaut NULL (et non faux) si une date manque, comme en SQLite.

with paires as (
    select
        a.Id as id_a,
        b.Id as id_b,
        a.mail,
        (select count(*)
           from {{ ref('int_compte_mot') }} wa
           join {{ ref('int_compte_mot') }} wb on wb.mot = wa.mot and wb.Id = b.Id
          where wa.Id = a.Id)                                   as mots_communs,
        a.nb_mots as mots_a,
        b.nb_mots as mots_b,
        (a.naissance is not null and a.naissance = b.naissance) as meme_naissance,
        exists (select 1 from {{ ref('int_comptes_lies') }} l
                 where l.compte_a = a.Id and l.compte_b = b.Id)  as lies
    from {{ ref('int_compte_cle') }} as a
    join {{ ref('int_compte_cle') }} as b
      on b.mail = a.mail and b.Id <> a.Id
    where a.mail is not null and a.mail <> ''
)

select
    *,
    (mots_a > 0 and mots_b > 0 and mots_communs >= least(2, mots_a, mots_b)) as noms_concordants
from paires
