-- Valeur client (type RFM). Grain : une ligne par client ayant au moins une commande.
-- La récence est calculée par rapport à la dernière commande du jeu de données,
-- pour que le résultat ne dépende pas du jour où le modèle est exécuté.
with orders as (
    select * from {{ ref('fct_orders') }}
),

last_day as (
    select max(order_date) as max_order_date from orders
),

per_customer as (
    select
        customer_key,
        count(*) as order_count,
        min(order_date) as first_order_date,
        max(order_date) as last_order_date,
        sum(net_sales_amount) as lifetime_net_sales
    from orders
    group by customer_key
)

select
    per_customer.customer_key,
    customers.market_segment,
    customers.region_name,
    per_customer.order_count,
    per_customer.first_order_date,
    per_customer.last_order_date,
    {{ dbt.datediff('per_customer.last_order_date', 'last_day.max_order_date', 'day') }} as recency_days,
    per_customer.lifetime_net_sales,
    per_customer.lifetime_net_sales / per_customer.order_count as avg_order_net_sales
from per_customer
cross join last_day
left join {{ ref('dim_customers') }} as customers
    on per_customer.customer_key = customers.customer_key
