from kafka import KafkaConsumer
import psycopg2
from datetime import datetime
import os

consumer = KafkaConsumer(
    'cyber-events',
    bootstrap_servers='localhost:9092',
    auto_offset_reset='latest'
)



conn = psycopg2.connect(
    host=os.getenv("DB_HOST"),
    database=os.getenv("DB_NAME"),
    user=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD")
)
cursor = conn.cursor()

print("Listening...")

for message in consumer:

    event = message.value.decode('utf-8')

    print("Received:", event)

    cursor.execute("""
        INSERT INTO shadownet.security_alerts
        (alert_type, alert_message, created_at)
        VALUES (%s,%s,%s)
    """,
    (
        "Kafka Alert",
        event,
        datetime.now()
    ))

    conn.commit()