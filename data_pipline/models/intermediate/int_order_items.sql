-- Grain : une ligne par ligne de commande
select
    order_item_key,
    order_key,
    quantity,
    extended_price as gross_amount,
    {{ discounted_amount('extended_price', 'discount') }} as net_amount,
    (extended_price * (1 - discount) * (1 + tax_rate))::decimal(16, 2) as net_amount_with_tax
from {{ ref('stg_tpch_line_items') }}
