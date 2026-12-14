-- Historique des mesures de qualite : UN POINT PAR EXECUTION, en AJOUT.
-- Equivalent de la table fait_qualite (quality_checks.historiser), en dbt :
-- un modele « incremental » n'efface jamais les lignes deja ecrites.
--
-- Garde-fou du pipeline d'origine conserve automatiquement : si une seule
-- regle echoue, mesure_qualite n'est pas construite, et dbt saute ce modele
-- (SKIP). Aucun point de courbe ampute ne peut donc etre ecrit.
--
-- Pour repartir de zero : dbt build --select fait_qualite --full-refresh

{{ config(materialized='incremental') }}

select
    current_timestamp::timestamp                                as execution,
    (select max(date_reference) from {{ source('raw', '_chargement') }}) as date_reference,
    m.regle,
    m.libelle,
    m.criticite,
    m.seuil,
    m.anomalies,
    m.population,
    m.pct_population,
    m.verdict
from {{ ref('mesure_qualite') }} as m
