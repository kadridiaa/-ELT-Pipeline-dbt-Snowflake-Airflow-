-- Mise en place Snowflake : warehouse, base et rôles (RBAC). À lancer une seule fois.
-- dbt_role construit les tables ; reporting_role ne fait que les lire (Power BI, finance).

use role accountadmin;

create warehouse if not exists dbt_wh
    warehouse_size = 'XSMALL'
    auto_suspend = 60          -- s'arrête après 60 s sans requête, pour limiter le coût
    auto_resume = true
    initially_suspended = true;

create database if not exists dbt_db;
create role if not exists dbt_role;
create role if not exists reporting_role;

-- Les deux rôles remontent à sysadmin : bonne pratique de hiérarchie
grant role dbt_role to role sysadmin;
grant role reporting_role to role sysadmin;

-- Rôle de transformation
grant usage on warehouse dbt_wh to role dbt_role;
grant usage, create schema on database dbt_db to role dbt_role;
grant imported privileges on database snowflake_sample_data to role dbt_role;

use role dbt_role;
create schema if not exists dbt_db.dbt_schema;

-- Rôle de lecture : seulement les tables, donc les marts (staging et intermediate sont des vues)
use role accountadmin;
grant usage on warehouse dbt_wh to role reporting_role;
grant usage on database dbt_db to role reporting_role;
grant usage on schema dbt_db.dbt_schema to role reporting_role;
grant select on all tables in schema dbt_db.dbt_schema to role reporting_role;
grant select on future tables in schema dbt_db.dbt_schema to role reporting_role;

-- Donner le rôle à l'utilisateur qui lance dbt :
-- grant role dbt_role to user <utilisateur>;
