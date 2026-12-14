-- Suivi mensuel pour la finance. Grain : une ligne par mois et par région
with monthly as (
    select
        dates.month_start,
        dates.year_number,
        customers.region_name,
        count(*) as order_count,
        sum(orders.net_sales_amount) as revenue
    from {{ ref('fct_orders') }} as orders
    join {{ ref('dim_dates') }} as dates
        on orders.order_date = dates.date_day
    join {{ ref('dim_customers') }} as customers
        on orders.customer_key = customers.customer_key
    group by dates.month_start, dates.year_number, customers.region_name
),

compared as (
    select
        *,
        lag(revenue) over (partition by region_name order by month_start) as previous_revenue,
        sum(revenue) over (
            partition by region_name, year_number
            order by month_start
            rows between unbounded preceding and current row
        ) as revenue_year_to_date
    from monthly
)

select
    month_start,
    region_name,
    order_count,
    revenue,
    previous_revenue,
    round(100.0 * (revenue - previous_revenue) / nullif(previous_revenue, 0), 1) as growth_pct,
    revenue_year_to_date
from compared
