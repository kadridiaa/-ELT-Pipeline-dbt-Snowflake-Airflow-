-- Synthèse de la segmentation RFM pour le marketing. Grain : une ligne par segment.
-- Montre le poids de chaque segment dans la clientèle et dans le chiffre d'affaires,
-- par exemple la part du CA portée par les « gros clients à risque ».
with by_segment as (
    select
        rfm_segment,
        count(*) as customer_count,
        sum(lifetime_net_sales) as revenue,
        avg(order_count) as avg_order_count,
        avg(recency_days) as avg_recency_days
    from {{ ref('mart_customer_segments') }}
    group by rfm_segment
)

select
    rfm_segment,
    customer_count,
    round(100.0 * customer_count / sum(customer_count) over (), 2) as customer_share_pct,
    revenue,
    round(100.0 * revenue / sum(revenue) over (), 2) as revenue_share_pct,
    round(avg_order_count, 2) as avg_order_count,
    round(avg_recency_days, 1) as avg_recency_days
from by_segment
