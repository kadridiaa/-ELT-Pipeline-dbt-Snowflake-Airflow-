-- Calendrier. Grain : une ligne par jour. Les commandes TPC-H vont de 1992 à 1998
with days as (
    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('1992-01-01' as date)",
        end_date="cast('1999-01-01' as date)"
    ) }}
)

select
    cast(date_day as date) as date_day,
    cast(date_trunc('month', date_day) as date) as month_start,
    extract(year from date_day) as year_number,
    extract(quarter from date_day) as quarter_number,
    extract(month from date_day) as month_number,
    -- 0 = dimanche, 6 = samedi (même convention dans Snowflake et DuckDB)
    extract(dayofweek from date_day) as day_of_week_number,
    extract(dayofweek from date_day) in (0, 6) as is_weekend
from days
