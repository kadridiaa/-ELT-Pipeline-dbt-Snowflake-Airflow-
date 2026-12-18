-- La synthèse couvre tous les clients segmentés, et les parts (clients, CA) font 100 %
-- à l'arrondi près. Renvoie une ligne en cas d'écart.
with totals as (
    select
        sum(customer_count) as customers,
        sum(customer_share_pct) as customer_pct,
        sum(revenue_share_pct) as revenue_pct
    from {{ ref('mart_segment_summary') }}
)

select *
from totals
where customers <> (select count(*) from {{ ref('mart_customer_segments') }})
   or abs(customer_pct - 100) > 0.05
   or abs(revenue_pct - 100) > 0.05
