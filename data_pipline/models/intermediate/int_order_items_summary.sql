-- Grain : une ligne par commande
select
    order_key,
    count(*) as item_count,
    sum(gross_amount) as gross_sales_amount,
    sum(net_amount) as net_sales_amount,
    sum(net_amount_with_tax) as net_sales_amount_with_tax
from {{ ref('int_order_items') }}
group by order_key
