-- Règle de TPC-H : une commande est « F » si toutes ses lignes sont expédiées, « O » si aucune
-- ne l'est, « P » (partielle) sinon. Une commande dont le statut contredit ses lignes signale
-- un chargement incomplet ou une jointure qui a mélangé des commandes.
-- Renvoie les commandes en écart.
with lines as (
    select
        order_key,
        sum(case when line_status = 'F' then 1 else 0 end) as shipped,
        count(*) as total
    from {{ ref('stg_tpch_line_items') }}
    group by order_key
)

select
    o.order_key,
    o.order_status,
    l.shipped,
    l.total
from {{ ref('stg_tpch_orders') }} as o
join lines as l
    on o.order_key = l.order_key
where o.order_status <> case
        when l.shipped = l.total then 'F'
        when l.shipped = 0 then 'O'
        else 'P'
    end
