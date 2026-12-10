{#
  Conversion des valeurs texte de Salesforce (couche raw) en vrais types.
  Une valeur au format inattendu fait ECHOUER le modele (fonction error()) :
  une date mal lue ne doit jamais devenir NULL en silence.
#}

{# Date-heure : 2026-10-07T09:00:00.000+0000 -> TIMESTAMP (UTC).
   Equivalent du substr() de SQLite, mais on VERIFIE que le fuseau est bien +0000
   avant de l'ignorer. #}
{% macro sf_datetime(colonne) -%}
    case
        when {{ colonne }} is null then null
        when regexp_full_match({{ colonne }}, '\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}\+0000')
            then cast(substr({{ colonne }}, 1, 23) as timestamp)
        else error('Date-heure Salesforce inattendue dans {{ colonne }} : ' || {{ colonne }})
    end
{%- endmacro %}

{# Date : 2026-10-07 -> DATE #}
{% macro sf_date(colonne) -%}
    case
        when {{ colonne }} is null then null
        when regexp_full_match({{ colonne }}, '\d{4}-\d{2}-\d{2}')
            then cast({{ colonne }} as date)
        else error('Date Salesforce inattendue dans {{ colonne }} : ' || {{ colonne }})
    end
{%- endmacro %}

{# Case a cocher : 'true' / 'false' -> BOOLEAN #}
{% macro sf_bool(colonne) -%}
    case
        when {{ colonne }} is null then null
        when lower({{ colonne }}) in ('true', '1') then true
        when lower({{ colonne }}) in ('false', '0') then false
        else error('Booleen Salesforce inattendu dans {{ colonne }} : ' || {{ colonne }})
    end
{%- endmacro %}
