-- Cohérence temporelle de la valeur client : première commande avant (ou le même jour que)
-- la dernière, récence positive et égale à l'écart avec la dernière commande du jeu de données,
-- panier moyen compris entre 0 et le chiffre d'affaires total du client.
with mart as (
    select * from {{ ref('mart_customer_value') }}
),

last_day as (
    select max(order_date) as max_order_date from {{ ref('fct_orders') }}
)

select mart.*
from mart
cross join last_day
where mart.first_order_date > mart.last_order_date
   or mart.recency_days < 0
   or mart.recency_days <> {{ dbt.datediff('mart.last_order_date', 'last_day.max_order_date', 'day') }}
   or mart.avg_order_net_sales < 0
   or mart.avg_order_net_sales > mart.lifetime_net_sales + 0.01
