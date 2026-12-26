-- Grain : une ligne par mode d'expédition
-- Une ligne de commande est en retard si elle est reçue après la date promise (commit_date).
with lines as (
    select
        l.ship_mode,
        l.ship_date,
        l.commit_date,
        l.receipt_date,
        o.order_date
    from {{ ref('stg_tpch_line_items') }} as l
    inner join {{ ref('stg_tpch_orders') }} as o
        on l.order_key = o.order_key
)

select
    ship_mode,
    count(*) as n_lines,
    sum(case when receipt_date > commit_date then 1 else 0 end) as late_lines,
    round(avg(case when receipt_date > commit_date then 1.0 else 0.0 end), 4) as late_share,
    round(avg(datediff('day', ship_date, receipt_date)), 2) as avg_transit_days,
    round(avg(datediff('day', order_date, ship_date)), 2) as avg_days_to_ship
from lines
group by ship_mode
