"""
E-Commerce ETL DAG
Orchestrates the complete data pipeline
"""
from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator
import sys
import os

sys.path.append('/opt/airflow/src')

default_args = {
    'owner': 'data_engineering',
    'depends_on_past': False,
    'start_date': datetime(2024, 1, 1),
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 2,
    'retry_delay': timedelta(minutes=5),
}

dag = DAG(
    'ecommerce_etl_pipeline',
    default_args=default_args,
    description='E-Commerce End-to-End ETL Pipeline',
    schedule_interval='@daily',
    catchup=False,
    tags=['ecommerce', 'etl', 'data_engineering'],
)


def generate_data():
    """Generate e-commerce data"""
    from data_generator import EcommerceDataGenerator
    generator = EcommerceDataGenerator(output_dir='/opt/airflow/data/generated')
    generator.generate_all(n_customers=10000, n_products=1000, n_orders=50000)


def load_raw_data():
    """Load data to raw layer"""
    from ingestion.data_loader import DataLoader
    loader = DataLoader(data_dir='/opt/airflow/data/generated')
    loader.load_all(truncate_first=True)


def clean_and_stage_data():
    """Clean data and load to staging layer"""
    from transformation.data_cleaner import DataCleaner
    cleaner = DataCleaner()
    cleaner.clean_all()


def validate_data_quality():
    """Run data quality checks"""
    from ingestion.db_connection import DatabaseConnection
    from sqlalchemy import text
    
    db = DatabaseConnection()
    
    checks = []
    
    with db.get_connection() as conn:
        # Check for negative prices
        result = conn.execute(text("SELECT COUNT(*) FROM staging.products WHERE price < 0"))
        negative_prices = result.fetchone()[0]
        checks.append(('Negative Prices', negative_prices == 0, negative_prices))
        
        # Check for orphan orders
        result = conn.execute(text("""
            SELECT COUNT(*) FROM staging.orders o 
            LEFT JOIN staging.customers c ON o.customer_id = c.customer_id
            WHERE c.customer_id IS NULL
        """))
        orphan_orders = result.fetchone()[0]
        checks.append(('Orphan Orders', orphan_orders == 0, orphan_orders))
        
        # Check for duplicate customer IDs
        result = conn.execute(text("""
            SELECT COUNT(*) FROM (
                SELECT customer_id, COUNT(*) as cnt 
                FROM staging.customers 
                GROUP BY customer_id 
                HAVING COUNT(*) > 1
            ) dup
        """))
        duplicate_customers = result.fetchone()[0]
        checks.append(('Duplicate Customers', duplicate_customers == 0, duplicate_customers))
    
    for check_name, passed, value in checks:
        status = "PASSED" if passed else "FAILED"
        print(f"Data Quality Check [{check_name}]: {status} (Value: {value})")
        
        if not passed:
            raise ValueError(f"Data quality check failed: {check_name}")
    
    print("All data quality checks passed!")


# Define tasks
task_generate_data = PythonOperator(
    task_id='generate_data',
    python_callable=generate_data,
    dag=dag,
)

task_load_raw = PythonOperator(
    task_id='load_raw_data',
    python_callable=load_raw_data,
    dag=dag,
)

task_clean_stage = PythonOperator(
    task_id='clean_and_stage_data',
    python_callable=clean_and_stage_data,
    dag=dag,
)

task_dbt_run = BashOperator(
    task_id='run_dbt_models',
    bash_command='cd /opt/airflow/dbt && dbt run --profiles-dir .',
    dag=dag,
)

task_dbt_test = BashOperator(
    task_id='run_dbt_tests',
    bash_command='cd /opt/airflow/dbt && dbt test --profiles-dir .',
    dag=dag,
)

task_data_quality = PythonOperator(
    task_id='validate_data_quality',
    python_callable=validate_data_quality,
    dag=dag,
)

# Set task dependencies
task_generate_data >> task_load_raw >> task_clean_stage >> task_data_quality >> task_dbt_run >> task_dbt_test
