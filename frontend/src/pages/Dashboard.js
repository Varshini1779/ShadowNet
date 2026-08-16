import React, { useEffect, useState } from "react";
import axios from "axios";

export default function Dashboard() {
  const [data, setData] = useState(null);

  useEffect(() => {
    loadDashboard();
  }, []);

  const loadDashboard = async () => {
    const res = await axios.get(
      "http://127.0.0.1:8000/dashboard"
    );

    setData(res.data);
  };

  if (!data)
    return (
      <h2 style={{ color: "white" }}>
        Loading Dashboard...
      </h2>
    );

  return (
    <div
      style={{
        padding: "30px",
        color: "white"
      }}
    >
      <h1
        style={{
          color: "#38bdf8",
          fontSize: "42px"
        }}
      >
        ShadowNet Cyber Intelligence Platform
      </h1>

      <p
        style={{
          color: "#94a3b8",
          marginBottom: "30px"
        }}
      >
        Real-Time Threat Monitoring & Analysis
      </p>

      {/* KPI Cards */}

      <div
        style={{
          display: "grid",
          gridTemplateColumns:
            "repeat(auto-fit,minmax(220px,1fr))",
          gap: "20px"
        }}
      >
        <div className="kpi-card">
          <h3>Total Alerts</h3>
          <h1 style={{ color: "#38bdf8" }}>
            {data.total_alerts}
          </h1>
        </div>

        <div className="kpi-card">
          <h3>Critical Alerts</h3>
          <h1 style={{ color: "#ef4444" }}>
            {data.critical_alerts}
          </h1>
        </div>

        <div className="kpi-card">
          <h3>Today's Alerts</h3>
          <h1 style={{ color: "#f59e0b" }}>
            {data.today_alerts}
          </h1>
        </div>

        <div className="kpi-card">
          <h3>Threat Types</h3>
          <h1 style={{ color: "#22c55e" }}>
            {data.threat_types}
          </h1>
        </div>

        <div className="kpi-card">
          <h3>Kafka Alerts</h3>
          <h1 style={{ color: "#a855f7" }}>
            {data.kafka_alerts}
          </h1>
        </div>

        <div className="kpi-card">
          <h3>Monitoring</h3>
          
          <h1 style={{ color: "#22c55e" }}>
            {data.monitoring}
          </h1>
        </div>
      </div>

      {/* Bottom Section */}

      <div
        style={{
          marginTop: "30px"
        }}
      >

        <div className="kpi-card">
          <h2>Latest Security Incident</h2>

          <p>
            <strong>Type:</strong>
            {" "}
            {data.latest_incident?.[0]}
          </p>

          <p>
            <strong>Message:</strong>
            {" "}
            {data.latest_incident?.[1]}
          </p>

          <p>
            <strong>Time:</strong>
            {" "}
            {data.latest_incident?.[2]}
          </p>
        </div>



      </div>

      <div
        style={{
          marginTop: "30px",
          color: "#94a3b8",
          textAlign: "center"
        }}
      >
        Powered by Kafka • PostgreSQL • FastAPI • Airflow
      </div>
    </div>
  );
}