-- La note de montant doit suivre le CA : la plus petite valeur d'un quintile
-- ne peut pas être inférieure à la plus grande du quintile précédent.
with bounds as (
    select m_score, min(lifetime_net_sales) as low, max(lifetime_net_sales) as high
    from {{ ref('mart_customer_segments') }}
    group by m_score
)

select current_q.m_score
from bounds as current_q
join bounds as previous_q
    on current_q.m_score = previous_q.m_score + 1
where current_q.low < previous_q.high
