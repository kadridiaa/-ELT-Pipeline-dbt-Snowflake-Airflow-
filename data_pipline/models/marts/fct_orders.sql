-- Table de faits. Grain : une ligne par commande
select
    orders.order_key,
    orders.customer_key,
    orders.order_date,
    orders.order_status,
    orders.total_price,
    coalesce(items.item_count, 0) as item_count,
    coalesce(items.gross_sales_amount, 0) as gross_sales_amount,
    coalesce(items.gross_sales_amount - items.net_sales_amount, 0) as discount_amount,
    coalesce(items.net_sales_amount, 0) as net_sales_amount,
    coalesce(items.net_sales_amount_with_tax, 0) as net_sales_amount_with_tax
from {{ ref('stg_tpch_orders') }} as orders
-- left join : une commande sans ligne reste visible, avec des montants à 0
left join {{ ref('int_order_items_summary') }} as items
    on orders.order_key = items.order_key
