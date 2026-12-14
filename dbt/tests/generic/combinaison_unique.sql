{#
  Plusieurs colonnes ensemble ne se repetent jamais (equivalent de
  dbt_utils.unique_combination_of_columns, sans dependance externe).
#}
{% test combinaison_unique(model, colonnes) %}
select {{ colonnes | join(', ') }}, count(*) as occurrences
from {{ model }}
group by {{ colonnes | join(', ') }}
having count(*) > 1
{% endtest %}
