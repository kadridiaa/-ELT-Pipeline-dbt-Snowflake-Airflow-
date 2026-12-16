-- Le chiffre d'affaires et le nombre de commandes par client doivent retomber exactement sur fct_orders.
with mart as (
    select sum(lifetime_net_sales) as sales, sum(order_count) as orders from {{ ref('mart_customer_value') }}
),

facts as (
    select sum(net_sales_amount) as sales, count(*) as orders from {{ ref('fct_orders') }}
)

select *
from mart
cross join facts
where abs(mart.sales - facts.sales) > 0.01 or mart.orders <> facts.orders
