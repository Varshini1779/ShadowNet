from fastapi import APIRouter
from database import get_connection

router = APIRouter()

@router.get("/critical-alerts")
def critical_alerts():

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT
            alert_type,
            alert_message,
            created_at
        FROM shadownet.security_alerts
        WHERE alert_message::text ILIKE '%Critical%'
        ORDER BY created_at DESC
        LIMIT 10
    """)

    data = cursor.fetchall()

    cursor.close()
    conn.close()

    return data