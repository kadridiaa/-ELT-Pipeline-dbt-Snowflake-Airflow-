select order_date
from {{ ref('fct_orders') }}
where order_date < date '1990-01-01'
    or order_date > current_date
