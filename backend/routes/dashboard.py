from fastapi import APIRouter
from database import get_connection

router = APIRouter()

@router.get("/dashboard")
def dashboard_summary():

    conn = get_connection()
    cursor = conn.cursor()

    # Total Alerts
    cursor.execute("""
        SELECT COUNT(*)
        FROM shadownet.security_alerts
    """)
    total_alerts = cursor.fetchone()[0]

    # Threat Types
    cursor.execute("""
        SELECT COUNT(DISTINCT alert_type)
        FROM shadownet.security_alerts
    """)
    threat_types = cursor.fetchone()[0]

    # Kafka Alerts
    cursor.execute("""
        SELECT COUNT(*)
        FROM shadownet.security_alerts
        WHERE alert_type = 'Kafka Alert'
    """)
    kafka_alerts = cursor.fetchone()[0]

    # Dynamic Monitoring Status
    if kafka_alerts > 0:
        monitoring = "ACTIVE"
    else:
        monitoring = "OFFLINE"

    # Critical Alerts
    cursor.execute("""
        SELECT COUNT(*)
        FROM shadownet.security_alerts
        WHERE alert_message::text ILIKE '%Critical%'
    """)
    critical_alerts = cursor.fetchone()[0]

    # Today's Alerts
    cursor.execute("""
        SELECT COUNT(*)
        FROM shadownet.security_alerts
        WHERE DATE(created_at) = CURRENT_DATE
    """)
    today_alerts = cursor.fetchone()[0]

    # Latest Incident
    cursor.execute("""
        SELECT
            alert_type,
            alert_message,
            created_at
        FROM shadownet.security_alerts
        ORDER BY created_at DESC
        LIMIT 1
    """)
    latest_incident = cursor.fetchone()

    cursor.close()
    conn.close()

    return {
        "total_alerts": total_alerts,
        "threat_types": threat_types,
        "kafka_alerts": kafka_alerts,
        "critical_alerts": critical_alerts,
        "today_alerts": today_alerts,
        "monitoring": monitoring,
        "latest_incident": latest_incident
    }