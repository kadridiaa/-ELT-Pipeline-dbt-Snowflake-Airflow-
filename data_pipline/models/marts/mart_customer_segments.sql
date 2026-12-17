-- Segmentation RFM. Grain : une ligne par client ayant commandé.
-- Chaque critère est noté de 1 à 5 par quintile (5 = meilleur) :
-- récence (commande récente), fréquence (nombre de commandes), montant (CA net cumulé).
with scored as (
    select
        customer_key,
        market_segment,
        region_name,
        recency_days,
        order_count,
        lifetime_net_sales,
        ntile(5) over (order by recency_days desc, customer_key) as r_score,
        ntile(5) over (order by order_count, customer_key) as f_score,
        ntile(5) over (order by lifetime_net_sales, customer_key) as m_score
    from {{ ref('mart_customer_value') }}
)

select
    *,
    case
        when r_score >= 4 and f_score >= 4 and m_score >= 4 then 'champions'
        when r_score >= 4 and f_score <= 2 then 'nouveaux ou occasionnels'
        when r_score <= 2 and (f_score >= 4 or m_score >= 4) then 'gros clients à risque'
        when r_score <= 2 then 'inactifs'
        else 'réguliers'
    end as rfm_segment
from scored
