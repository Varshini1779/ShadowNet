from kafka import KafkaProducer
import psycopg2
import json
import time
import os

producer = KafkaProducer(
    bootstrap_servers='localhost:9092',
    value_serializer=lambda v: json.dumps(v).encode('utf-8')
)



conn = psycopg2.connect(
    host=os.getenv("DB_HOST"),
    database=os.getenv("DB_NAME"),
    user=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD")
)

cursor = conn.cursor()

cursor.execute("""
    SELECT
        event_id,
        source_ip,
        destination_ip,
        port_number,
        threat_level,
        protocol,
        action_taken,
        event_timestamp
    FROM shadownet.fact_firewall_events
    ORDER BY firewall_key
""")

rows = cursor.fetchall()

print("Streaming Firewall Events...")

for row in rows:

    event = {
        "event_id": row[0],
        "source_ip": row[1],
        "destination_ip": row[2],
        "port": row[3],
        "threat_level": row[4],
        "protocol": row[5],
        "action": row[6],
        "timestamp": str(row[7])
    }

    producer.send("cyber-events", event)

    producer.flush()

    print("Sent:", event["event_id"])

    time.sleep(1)

cursor.close()
conn.close()