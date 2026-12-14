"""Lance le pipeline dbt chaque jour : contrôle des sources, transformations, puis tests.

Variables d'environnement attendues sur le worker Airflow :
- DBT_PROJECT_DIR : dossier data_pipline
- DBT_TARGET : snowflake ou local
- SNOWFLAKE_ACCOUNT, SNOWFLAKE_USER, SNOWFLAKE_PASSWORD pour la cible snowflake
"""
from datetime import datetime, timedelta

from airflow.providers.standard.operators.bash import BashOperator
from airflow.sdk import DAG

DBT = 'cd "$DBT_PROJECT_DIR" && dbt {} --profiles-dir profiles'

with DAG(
    dag_id="dbt_tpch_daily",
    schedule="0 6 * * *",
    start_date=datetime(2026, 12, 1),
    catchup=False,
    max_active_runs=1,
    default_args={"retries": 2, "retry_delay": timedelta(minutes=5)},
    tags=["dbt", "snowflake"],
) as dag:
    install_packages = BashOperator(task_id="install_packages", bash_command=DBT.format("deps"))
    test_sources = BashOperator(
        task_id="test_sources", bash_command=DBT.format('test --select "source:*"'))
    run_models = BashOperator(task_id="run_models", bash_command=DBT.format("run"))
    test_models = BashOperator(
        task_id="test_models", bash_command=DBT.format('test --exclude "source:*"'))

    # Si les sources sont mauvaises, on s'arrête avant de recalculer les tables
    install_packages >> test_sources >> run_models >> test_models
