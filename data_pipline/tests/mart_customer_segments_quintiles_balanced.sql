-- Les notes RFM sont des quintiles : pour chaque critère, les cinq notes regroupent
-- le même nombre de clients, à un client près (ntile répartit le reste sur les premières notes).
with counts as (
    select 'r_score' as criterion, r_score as score, count(*) as n
    from {{ ref('mart_customer_segments') }} group by r_score
    union all
    select 'f_score', f_score, count(*)
    from {{ ref('mart_customer_segments') }} group by f_score
    union all
    select 'm_score', m_score, count(*)
    from {{ ref('mart_customer_segments') }} group by m_score
)

select criterion, count(*) as nb_scores, min(n) as smallest, max(n) as largest
from counts
group by criterion
having count(*) <> 5 or max(n) - min(n) > 1
