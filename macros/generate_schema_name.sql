{% macro generate_schema_name(custom_schema_name, node) -%}
    {# Cieľové schémy sú presne 'staging', 'analytics' a 'reporting',
       nie ich spojenie s predvolenou schémou profilu. #}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}

