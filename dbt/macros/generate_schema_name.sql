{#
  Par defaut dbt nomme les schemas "main_staging", "main_marts"...
  Ici on veut des noms simples : staging, intermediate, marts.
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}{{ target.schema }}{%- else -%}{{ custom_schema_name | trim }}{%- endif -%}
{%- endmacro %}
