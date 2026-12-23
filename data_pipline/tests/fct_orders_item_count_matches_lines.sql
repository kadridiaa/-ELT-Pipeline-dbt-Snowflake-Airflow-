-- Chaque commande de la table de faits compte exactement ses lignes de la source : aucune ligne
-- perdue ou dupliquée entre le staging, l'agrégat intermédiaire et la jointure finale.
-- Renvoie les commandes en écart, et les lignes rattachées à une commande absente des faits.
with lines as (
    select order_key, count(*) as source_items
    from {{ ref('stg_tpch_line_items') }}
    group by order_key
)

select
    coalesce(f.order_key, l.order_key) as order_key,
    f.item_count,
    l.source_items
from {{ ref('fct_orders') }} as f
full outer join lines as l
    on f.order_key = l.order_key
where f.order_key is null
   or coalesce(l.source_items, 0) <> f.item_count
