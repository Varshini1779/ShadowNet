from fastapi import APIRouter
from database import get_connection

router = APIRouter()


@router.get("/analytics/threat-distribution")
def threat_distribution():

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


@router.get("/analytics/daily-alerts")
def daily_alerts():

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT
            CAST(created_at AS DATE) as alert_date,
            COUNT(*) as total_alerts
        FROM shadownet.security_alerts
        GROUP BY CAST(created_at AS DATE)
        ORDER BY alert_date
    """)

    data = cursor.fetchall()

    cursor.close()
    conn.close()

    return data


@router.get("/analytics/severity-summary")
def severity_summary():

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT
            CASE
                WHEN alert_message::text ILIKE '%Critical%' THEN 'Critical'
                WHEN alert_message::text ILIKE '%High%' THEN 'High'
                WHEN alert_message::text ILIKE '%Medium%' THEN 'Medium'
                ELSE 'Low'
            END as severity,
            COUNT(*)
        FROM shadownet.security_alerts
        GROUP BY severity
        ORDER BY COUNT(*) DESC
    """)

    data = cursor.fetchall()

    cursor.close()
    conn.close()

    return data