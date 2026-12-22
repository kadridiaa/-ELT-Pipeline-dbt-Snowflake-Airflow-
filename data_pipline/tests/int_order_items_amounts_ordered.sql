-- Cohérence des montants par ligne : la remise ne peut que baisser le montant brut,
-- la taxe ne peut que l'augmenter, et les taux restent dans les bornes TPC-H
-- (remise de 0 à 10 %, taxe de 0 à 8 %). Une ligne renvoyée signale un taux mal chargé
-- (par exemple 5 au lieu de 0.05) ou une formule de montant inversée.
select
    i.order_item_key,
    s.discount,
    s.tax_rate,
    i.gross_amount,
    i.net_amount,
    i.net_amount_with_tax
from {{ ref('int_order_items') }} as i
join {{ ref('stg_tpch_line_items') }} as s using (order_item_key)
where s.discount not between 0 and 0.10
   or s.tax_rate not between 0 and 0.08
   or i.net_amount > i.gross_amount + 0.01
   or i.net_amount_with_tax < i.net_amount - 0.01
