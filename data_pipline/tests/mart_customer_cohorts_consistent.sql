-- Cohérence des cohortes : aucune commande avant la première commande, 100 % de clients
-- actifs l'année de la cohorte, jamais plus de clients actifs que la taille de la cohorte,
-- et des tailles de cohorte qui couvrent exactement les clients de mart_customer_value.
with cohorts as (
    select * from {{ ref('mart_customer_cohorts') }}
),

first_year as (
    select * from cohorts where years_since_first_order = 0
),

total as (
    select
        (select sum(cohort_size) from first_year) as covered,
        (select count(*) from {{ ref('mart_customer_value') }}) as expected
)

select 'ligne avant la cohorte' as issue, cohort_year, order_year from cohorts where years_since_first_order < 0
union all
select 'trop de clients actifs', cohort_year, order_year from cohorts where active_customers > cohort_size
union all
select 'première année incomplète', cohort_year, order_year from first_year where active_customers <> cohort_size
union all
select 'clients non couverts', null, null from total where covered <> expected
