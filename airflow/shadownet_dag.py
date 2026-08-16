from airflow import DAG
from airflow.operators.python import PythonOperator
from datetime import datetime
import psycopg2


def test_postgresql():

    conn = psycopg2.connect(
        host="host.docker.internal",
        database="shadownet_db",
        user="postgres",
        password="1525"
    )

    cursor = conn.cursor()

    cursor.execute("SELECT COUNT(*) FROM shadownet.security_alerts;")

    count = cursor.fetchone()[0]

    print(f"Total Alerts: {count}")

    cursor.close()
    conn.close()


with DAG(
    dag_id="shadownet_pipeline",
    start_date=datetime(2025, 1, 1),
    schedule="@hourly",
    catchup=False,
) as dag:

    test_task = PythonOperator(
        task_id="test_postgresql",
        python_callable=test_postgresql
    )