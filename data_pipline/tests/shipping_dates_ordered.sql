-- Chronologie d'une ligne de commande : commandée, puis expédiée, puis reçue. Une ligne expédiée
-- avant sa commande ou reçue avant son expédition trahit une erreur de chargement ou de jointure.
-- Renvoie les lignes hors chronologie.
select
    l.order_item_key,
    o.order_date,
    l.ship_date,
    l.receipt_date
from {{ ref('stg_tpch_line_items') }} as l
inner join {{ ref('stg_tpch_orders') }} as o
    on l.order_key = o.order_key
where l.ship_date < o.order_date
   or l.receipt_date < l.ship_date
