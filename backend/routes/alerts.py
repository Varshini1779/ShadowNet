from fastapi import APIRouter
from database import get_connection

router = APIRouter()

@router.get("/alerts")

def get_alerts():

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT alert_type,
               alert_message,
               created_at
        FROM shadownet.security_alerts
        ORDER BY created_at DESC
        LIMIT 20
    """)

    data = cursor.fetchall()

    cursor.close()
    conn.close()

    return data