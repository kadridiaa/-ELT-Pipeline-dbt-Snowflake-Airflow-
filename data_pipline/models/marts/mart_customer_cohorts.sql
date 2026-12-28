-- Rétention par cohorte. Grain : une ligne par (année de première commande, année de commande).
-- Une cohorte regroupe les clients dont la première commande tombe la même année ; on suit
-- ensuite, année après année, combien d'entre eux commandent encore et ce qu'ils rapportent.
with orders as (
    select
        customer_key,
        extract(year from order_date) as order_year,
        net_sales_amount
    from {{ ref('fct_orders') }}
),

cohorts as (
    select
        customer_key,
        extract(year from first_order_date) as cohort_year
    from {{ ref('mart_customer_value') }}
),

cohort_sizes as (
    select cohort_year, count(*) as cohort_size
    from cohorts
    group by cohort_year
),

activity as (
    select
        cohorts.cohort_year,
        orders.order_year,
        count(distinct orders.customer_key) as active_customers,
        sum(orders.net_sales_amount) as net_sales
    from orders
    inner join cohorts
        on orders.customer_key = cohorts.customer_key
    group by cohorts.cohort_year, orders.order_year
)

select
    activity.cohort_year,
    activity.order_year,
    activity.order_year - activity.cohort_year as years_since_first_order,
    cohort_sizes.cohort_size,
    activity.active_customers,
    activity.active_customers * 1.0 / cohort_sizes.cohort_size as retention_rate,
    activity.net_sales,
    activity.net_sales / cohort_sizes.cohort_size as net_sales_per_cohort_customer
from activity
inner join cohort_sizes
    on activity.cohort_year = cohort_sizes.cohort_year
