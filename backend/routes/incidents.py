from fastapi import APIRouter
from database import get_connection

router = APIRouter()

@router.get("/incidents")

def get_incidents():

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT *
        FROM shadownet.security_alerts
        ORDER BY created_at DESC
        LIMIT 10
    """)

    data = cursor.fetchall()

    cursor.close()
    conn.close()

    return data