-- La dimension client garde chaque client de la source une seule fois, et chacun reçoit un pays et
-- une région : le left join vers les pays ne perd ni ne duplique personne, et aucune clé pays
-- inconnue ne passe inaperçue. Renvoie les clients manquants, dupliqués ou sans région.
with source as (
    select customer_key from {{ ref('stg_tpch_customers') }}
),

dim as (
    select customer_key, count(*) as n_rows, max(region_name) as region_name
    from {{ ref('dim_customers') }}
    group by customer_key
)

select
    coalesce(s.customer_key, d.customer_key) as customer_key,
    d.n_rows,
    d.region_name
from source as s
full outer join dim as d
    on s.customer_key = d.customer_key
where s.customer_key is null
   or d.customer_key is null
   or d.n_rows <> 1
   or d.region_name is null
