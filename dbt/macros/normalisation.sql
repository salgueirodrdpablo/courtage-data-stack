{#
  Normalisation des noms pour la detection des doublons (Q07).
  Reproduit A L'IDENTIQUE la cle de scripts/sql/02_doublons.sql.
#}

{# Minuscules sur l'ASCII SEULEMENT, comme LOWER() de SQLite.
   lower() de DuckDB traite l'Unicode (« Ñ » -> « ñ ») : resultat different.
   translate() remplace lettre par lettre A-Z par a-z, et ne touche a rien d'autre. #}
{% macro lower_ascii(expr) -%}
    translate({{ expr }}, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'abcdefghijklmnopqrstuvwxyz')
{%- endmacro %}

{# Repliement des accents : la MEME liste que les 28 UPDATE du fichier SQLite.
   Ici, une boucle Jinja genere les replace() imbriques : DuckDB n'a pas la
   limite de profondeur d'analyse qui avait oblige SQLite a passer par des UPDATE. #}
{% macro replier_accents(expr) -%}
    {%- set remplacements = [
        ('é','e'),('É','e'),('è','e'),('È','e'),('ê','e'),('Ê','e'),('ë','e'),('Ë','e'),
        ('à','a'),('À','a'),('â','a'),('Â','a'),('ä','a'),('Ä','a'),
        ('î','i'),('Î','i'),('ï','i'),('Ï','i'),
        ('ô','o'),('Ô','o'),('ö','o'),('Ö','o'),
        ('ù','u'),('Ù','u'),('û','u'),('Û','u'),('ü','u'),('Ü','u'),
        ('ç','c'),('Ç','c')
    ] -%}
    {%- set ns = namespace(sql=expr) -%}
    {%- for avant, apres in remplacements -%}
        {%- set ns.sql = "replace(" ~ ns.sql ~ ", '" ~ avant ~ "', '" ~ apres ~ "')" -%}
    {%- endfor -%}
    {{ ns.sql }}
{%- endmacro %}

{# Cle de nom complete, dans le meme ordre que le fichier SQLite :
   trim -> accents -> minuscules ASCII -> ponctuation en espaces -> espaces reduits -> trim #}
{% macro nom_normalise(colonne) -%}
    {%- set s = "trim(coalesce(" ~ colonne ~ ", ''))" -%}
    {%- set s = replier_accents(s) -%}
    {%- set s = lower_ascii(s) -%}
    {%- for car in ['-', '.', "''", ','] -%}
        {%- set s = "replace(" ~ s ~ ", '" ~ car ~ "', ' ')" -%}
    {%- endfor -%}
    {%- for espaces in ['    ', '   ', '  ', '  '] -%}
        {%- set s = "replace(" ~ s ~ ", '" ~ espaces ~ "', ' ')" -%}
    {%- endfor -%}
    trim({{ s }})
{%- endmacro %}
