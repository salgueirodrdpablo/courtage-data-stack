{{ config(materialized='table') }}
-- Paires qui ne sont JAMAIS des doublons (regles metier du 23.11.2026),
-- stockees dans les deux sens. Traduction de calc_q07_exclusion :
--   comptes lies + R1 Etude Exemple + R2 Regie Exemple + R3 mineur -> parent -> entreprise.

with attr as (
    select
        c.Id, c.nom_norm, c.mail, c.npa, c.naissance, c.est_personne,
        trim(coalesce(a.Name, '')) as nom_exact,
        {{ lower_ascii("trim(coalesce(nullif(trim(a.BillingStreet), ''), a.PersonMailingStreet, ''))") }}
          || '|' || {{ lower_ascii("trim(coalesce(nullif(trim(a.BillingPostalCode), ''), a.PersonMailingPostalCode, ''))") }}
          || '|' || {{ lower_ascii("trim(coalesce(nullif(trim(a.BillingCity), ''), a.PersonMailingCity, ''))") }}
          as adresse_exacte,
        -- LIKE sur une chaine deja en minuscules ASCII, comme dans SQLite.
        -- ATTENTION (constat de la traduction) : « Étude » garde son « É » apres
        -- LOWER() en SQLite, et ne correspond donc PAS a '%etude%'. R1 ne se
        -- declenche que si la civilite est saisie sans accent.
        case when {{ lower_ascii("coalesce(a.Salutation, '')") }} like '%etude%exemple%'
             then 1 else 0 end as etude_ex,
        case when c.nom_norm like 'regie exemple%' then 1 else 0 end as regie
    from {{ ref('int_compte_cle') }} as c
    join {{ ref('stg_account') }} as a on a.Id = c.Id
),

lies as (
    select compte_a, compte_b, 'comptes liés' as motif
    from {{ ref('int_comptes_lies') }}
),

r1 as (
    select x.Id as compte_a, y.Id as compte_b, 'R1 Étude Exemple & Associés, nom différent' as motif
    from attr x
    join attr y on y.Id <> x.Id and (y.mail = x.mail or y.npa = x.npa)
    where x.etude_ex = 1 and x.nom_norm <> y.nom_norm
),

r2 as (
    select x.Id as compte_a, y.Id as compte_b, 'R2 Régie Exemple' as motif
    from attr x
    join attr y on y.Id <> x.Id and (y.mail = x.mail or y.npa = x.npa or y.nom_norm = x.nom_norm)
    where x.regie = 1
      and not (x.nom_exact = y.nom_exact and x.adresse_exacte = y.adresse_exacte
               and x.adresse_exacte <> '||')
),

r3 as (
    -- Mineur : ne(e) apres « aujourd'hui moins 18 ans ». Comme l'original,
    -- on prend la date du JOUR (date('now') en SQLite), pas la date de reference.
    select distinct m.Id as compte_a, e.Id as compte_b, 'R3 mineur → parent → entreprise' as motif
    from attr m
    join {{ ref('int_comptes_lies') }} l1 on l1.compte_a = m.Id
    join {{ ref('int_comptes_lies') }} l2 on l2.compte_a = l1.compte_b and l2.compte_b <> m.Id
    join attr e on e.Id = l2.compte_b and e.est_personne = false
    where m.est_personne = true
      and m.naissance is not null
      and m.naissance > current_date - interval 18 year
)

-- UNION ALL comme les INSERT successifs de SQLite (doublons de paires possibles,
-- sans effet sur les NOT EXISTS qui lisent cette table).
select * from lies
union all select * from r1
union all select compte_b, compte_a, motif from r1
union all select * from r2
union all select compte_b, compte_a, motif from r2
union all select * from r3
union all select compte_b, compte_a, motif from r3
