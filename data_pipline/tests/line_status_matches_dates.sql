-- Les statuts de ligne de TPC-H sont figés à la date courante du jeu (17/06/1995) :
-- une ligne est expédiée (F) si sa date d'expédition est au plus cette date, et elle ne peut
-- être retournée ou acceptée (R / A) que si elle a été reçue avant. Un écart montre un statut
-- recalculé à une autre date ou des colonnes décalées au chargement.
-- Renvoie les lignes en écart.
select
    order_item_key,
    ship_date,
    receipt_date,
    line_status,
    return_flag
from {{ ref('stg_tpch_line_items') }}
where (line_status = 'F') <> (ship_date <= date '1995-06-17')
   or (return_flag in ('R', 'A')) <> (receipt_date <= date '1995-06-17')
