-- Le cumul annuel doit repartir de zéro chaque année et ne jamais décroître :
-- il vaut le CA du mois pour le premier mois de l'année présent dans la région,
-- puis le cumul du mois précédent + le CA du mois. Renvoie les lignes fautives.
with ordered as (
    select
        month_start,
        region_name,
        revenue,
        revenue_year_to_date,
        lag(revenue_year_to_date) over (
            partition by region_name, extract(year from month_start)
            order by month_start
        ) as previous_ytd
    from {{ ref('mart_monthly_revenue') }}
)

select *
from ordered
where abs(revenue_year_to_date - (coalesce(previous_ytd, 0) + revenue)) > 0.01
