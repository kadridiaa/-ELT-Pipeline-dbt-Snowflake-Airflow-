select
    {{ dbt_utils.generate_surrogate_key(['l_orderkey', 'l_linenumber']) }} as order_item_key,
    l_orderkey as order_key,
    l_partkey as part_key,
    l_suppkey as supp_key,
    l_linenumber as line_number,
    l_quantity as quantity,
    l_extendedprice as extended_price,
    l_discount as discount,
    l_tax as tax_rate,
    l_shipdate as ship_date,
    l_commitdate as commit_date,
    l_receiptdate as receipt_date,
    l_shipmode as ship_mode,
    l_linestatus as line_status,
    l_returnflag as return_flag
from {{ source('tpch', 'lineitem') }}
