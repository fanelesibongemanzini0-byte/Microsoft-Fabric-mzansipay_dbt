{% macro extract_sa_vat(amount_colomn, vat = 0.15) %}
    CAST( {{amount_colomn}}*{{vat}}/(1 + {{vat}}) AS DECIMAL(12,2))
{% endmacro %}