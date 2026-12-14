-- Aucune vente perdue ou dupliquée entre la table de faits et le rapport mensuel
with mart as (select sum(revenue) as total from {{ ref('mart_monthly_revenue') }}),
fact as (select sum(net_sales_amount) as total from {{ ref('fct_orders') }})

select mart.total as mart_total, fact.total as fact_total
from mart cross join fact
where mart.total <> fact.total
