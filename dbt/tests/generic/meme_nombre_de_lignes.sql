{#
  Reconciliation niveau 2 : le modele a exactement autant de lignes que sa source.
  Le test renvoie une ligne (donc ECHOUE) si les deux comptages different.
#}
{% test meme_nombre_de_lignes(model, comparer_a) %}
with comptes as (
    select
        (select count(*) from {{ model }})      as lignes_modele,
        (select count(*) from {{ comparer_a }}) as lignes_source
)
select *
from comptes
where lignes_modele <> lignes_source
{% endtest %}
