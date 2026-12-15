-- Le calendrier doit contenir chaque jour exactement une fois, sans trou :
-- nombre de lignes = écart en jours entre la première et la dernière date + 1.
-- Le test renvoie une ligne (donc échoue) si ce n'est pas le cas.
with bounds as (
    select
        min(date_day) as first_day,
        max(date_day) as last_day,
        count(*) as n_days
    from {{ ref('dim_dates') }}
)

select *
from bounds
where n_days != {{ dbt.datediff('first_day', 'last_day', 'day') }} + 1
