from fastapi import APIRouter
from database import get_connection

router = APIRouter()

@router.get("/threats")

def get_threats():

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT alert_type,
               COUNT(*)
        FROM shadownet.security_alerts
        GROUP BY alert_type
        ORDER BY COUNT(*) DESC
    """)

    data = cursor.fetchall()

    cursor.close()
    conn.close()

    return data