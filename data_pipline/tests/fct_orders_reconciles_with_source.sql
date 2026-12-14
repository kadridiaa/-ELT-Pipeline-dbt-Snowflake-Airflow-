-- Rapprochement : le montant recalculé à partir des lignes doit retrouver le total de la commande source.
-- TPC-H tronque au centime à deux étapes par ligne (remise, puis taxe) alors qu'on arrondit :
-- l'écart normal est donc d'au plus 2 centimes par ligne.
select
    order_key,
    item_count,
    total_price,
    net_sales_amount_with_tax
from {{ ref('fct_orders') }}
where abs(total_price - net_sales_amount_with_tax) > 0.02 * item_count
