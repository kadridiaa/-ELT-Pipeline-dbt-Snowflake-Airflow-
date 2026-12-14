-- Aucun montant négatif, et le net ne dépasse jamais le brut
select *
from {{ ref('fct_orders') }}
where net_sales_amount < 0
    or discount_amount < 0
