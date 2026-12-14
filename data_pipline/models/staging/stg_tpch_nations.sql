-- Pays et région réunis : deux petites tables de référence
select
    nation.n_nationkey as nation_key,
    nation.n_name as nation_name,
    region.r_name as region_name
from {{ source('tpch', 'nation') }} as nation
join {{ source('tpch', 'region') }} as region
    on nation.n_regionkey = region.r_regionkey
