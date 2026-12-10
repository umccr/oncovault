{#-
    Date of a portal run, from the first eight characters of its ID (yyyyMMdd).
    Uses date_parse (MySQL-style specifiers: %m is month), not parse_datetime (Joda: mm is minute).
-#}
{% macro portal_run_date(column) %}
    cast(date_parse(substr({{ column }}, 1, 8), '%Y%m%d') as date)
{%- endmacro %}
