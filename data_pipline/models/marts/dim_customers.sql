-- Dimension client, dénormalisée (schéma en étoile). Grain : une ligne par client
select
    customers.customer_key,
    customers.customer_name,
    customers.market_segment,
    nations.nation_name,
    nations.region_name
from {{ ref('stg_tpch_customers') }} as customers
left join {{ ref('stg_tpch_nations') }} as nations
    on customers.nation_key = nations.nation_key
