{# Montant net d'une ligne : prix x (1 - remise) #}
{% macro discounted_amount(extended_price, discount, scale=2) %}
    ({{ extended_price }} * (1 - {{ discount }}))::decimal(16, {{ scale }})
{% endmacro %}
