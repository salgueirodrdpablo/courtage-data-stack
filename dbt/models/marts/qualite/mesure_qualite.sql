-- Mesure ACTUELLE des 13 regles : anomalies, population de reference,
-- pourcentage et verdict. Meme calcul que quality_checks.executer().
-- La population de reference est propre a chaque regle (voir quality_checks.REGLES).

with comptages as (
    {%- set regles = [
        ('Q01', 'q01_injoignables',               "select count(*) from " ~ ref('int_compte_perimetre')),
        ('Q02', 'q02_polices_sans_numero',        "select count(*) from " ~ ref('int_police_evaluee')),
        ('Q03', 'q03_polices_sans_compte',        "select count(*) from " ~ ref('stg_contract')),
        ('Q05', 'q05_comptes_sans_statut',        "select count(*) from " ~ ref('int_compte_reel')),
        ('Q07', 'q07_doublons_resume',            "select count(*) from " ~ ref('int_compte_reel')),
        ('Q08', 'q08_polices_sans_statut',        "select count(*) from " ~ ref('int_police_evaluee')),
        ('Q09', 'q09_polices_sans_compagnie',     "select count(*) from " ~ ref('int_police_evaluee')),
        ('Q11', 'q11_entreprises_sans_contact',   "select count(*) from " ~ ref('int_compte_perimetre') ~ " where coalesce(IsPersonAccount, false) = false"),
        ('Q12', 'q12_comptes_sans_police',        "select count(*) from " ~ ref('int_compte_perimetre_hors_negociation')),
        ('Q14', 'q14_dates_incoherentes',         "select count(*) from " ~ ref('stg_contract')),
        ('Q16', 'q16_taches_proprietaire_inactif', "select count(*) from " ~ ref('int_tache_ouverte')),
        ('Q17', 'q17_statut_tache_desactive',     "select count(*) from " ~ ref('stg_task')),
        ('Q18', 'q18_clients_sans_echeance',      "select count(*) from " ~ ref('int_compte_perimetre_suivi')),
    ] -%}
    {%- for id, modele, population in regles %}
    select '{{ id }}' as regle,
           (select count(*) from {{ ref(modele) }}) as anomalies,
           ({{ population }}) as population
    {%- if not loop.last %}
    union all
    {%- endif %}
    {%- endfor %}
)

select
    r.regle,
    r.libelle,
    r.criticite,
    r.ordre_criticite,
    case when r.seuil_abs is not null then '> ' || r.seuil_abs
         else '> ' || r.seuil_pct || ' %' end                        as seuil,
    c.anomalies,
    c.population,
    case when c.population > 0
         then round(100.0 * c.anomalies / c.population, 2) end       as pct_population,
    case when r.seuil_abs is not null then
             case when c.anomalies > r.seuil_abs then 'ALERTE' else 'OK' end
         when c.population > 0 and round(100.0 * c.anomalies / c.population, 2) > r.seuil_pct
             then 'ALERTE'
         else 'OK' end                                               as verdict
from {{ ref('regles_qualite') }} as r
join comptages as c using (regle)
order by r.ordre_criticite, r.regle
