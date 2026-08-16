import React, { useEffect, useState } from "react";
import axios from "axios";

import {
  PieChart,
  Pie,
  Cell,
  Tooltip,
  ResponsiveContainer,
  Legend,
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  BarChart,
  Bar
} from "recharts";

const COLORS = [
  "#38bdf8",
  "#22c55e",
  "#ef4444",
  "#f59e0b",
  "#a855f7",
  "#14b8a6"
];

export default function Analytics() {

  const [threatData, setThreatData] = useState([]);
  const [dailyData, setDailyData] = useState([]);
  const [severityData, setSeverityData] = useState([]);

  useEffect(() => {
    loadAnalytics();
  }, []);

  const loadAnalytics = async () => {

    const threatRes = await axios.get(
      "http://127.0.0.1:8000/analytics/threat-distribution"
    );

    const dailyRes = await axios.get(
      "http://127.0.0.1:8000/analytics/daily-alerts"
    );

    const severityRes = await axios.get(
      "http://127.0.0.1:8000/analytics/severity-summary"
    );

    const formattedThreats =
      threatRes.data.map(item => ({
        name: item[0],
        value: item[1]
      }));

    const formattedDaily =
      dailyRes.data.map(item => ({
        date: item[0],
        alerts: item[1]
      }));

    const formattedSeverity =
      severityRes.data.map(item => ({
        severity: item[0],
        count: item[1]
      }));

    setThreatData(formattedThreats);
    setDailyData(formattedDaily);
    setSeverityData(formattedSeverity);
  };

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
          fontSize: "42px",
          marginBottom: "30px"
        }}
      >
        Security Analytics Center
      </h1>

      {/* KPI CARDS */}

      <div
        style={{
          display: "grid",
          gridTemplateColumns:
            "repeat(auto-fit,minmax(250px,1fr))",
          gap: "20px",
          marginBottom: "25px"
        }}
      >
        <div className="kpi-card">
          <h3>Total Threat Types</h3>
          <h1 style={{ color: "#22c55e" }}>
            {threatData.length}
          </h1>
        </div>

        <div className="kpi-card">
          <h3>Total Threat Events</h3>
          <h1 style={{ color: "#38bdf8" }}>
            {threatData.reduce(
              (sum, item) => sum + item.value,
              0
            )}
          </h1>
        </div>

        <div className="kpi-card">
          <h3>Top Threat</h3>
          <h1 style={{ color: "#ef4444" }}>
            {threatData.length > 0
              ? threatData[0].name
              : "-"}
          </h1>
        </div>
      </div>

      {/* CHARTS ROW 1 */}

      <div
        style={{
          display: "grid",
          gridTemplateColumns:
            "repeat(auto-fit,minmax(500px,1fr))",
          gap: "25px"
        }}
      >
        <div className="kpi-card">
          <h2>Threat Distribution</h2>

          <ResponsiveContainer
            width="100%"
            height={400}
          >
            <PieChart>
              <Pie
                data={threatData}
                dataKey="value"
                nameKey="name"
                outerRadius={140}
                label
              >
                {threatData.map((entry, index) => (
                  <Cell
                    key={index}
                    fill={
                      COLORS[index % COLORS.length]
                    }
                  />
                ))}
              </Pie>

              <Tooltip />
              <Legend />
            </PieChart>
          </ResponsiveContainer>
        </div>

        <div className="kpi-card">
          <h2>Daily Alert Trend</h2>

          <ResponsiveContainer
            width="100%"
            height={400}
          >
            <LineChart data={dailyData}>
              <CartesianGrid stroke="#334155" />

              <XAxis dataKey="date" />

              <YAxis />

              <Tooltip />

              <Line
                type="monotone"
                dataKey="alerts"
                stroke="#38bdf8"
                strokeWidth={3}
              />
            </LineChart>
          </ResponsiveContainer>
        </div>
      </div>

      {/* CHARTS ROW 2 */}

      <div
        style={{
          marginTop: "25px"
        }}
      >
        <div className="kpi-card">
          <h2>Severity Analysis</h2>

          <ResponsiveContainer
            width="100%"
            height={350}
          >
            <BarChart data={severityData}>
              <CartesianGrid stroke="#334155" />

              <XAxis dataKey="severity" />

              <YAxis />

              <Tooltip />

              <Bar
                dataKey="count"
                fill="#ef4444"
              />
            </BarChart>
          </ResponsiveContainer>
        </div>
      </div>

      {/* THREAT TABLE */}

      <div
        className="kpi-card"
        style={{
          marginTop: "25px"
        }}
      >
        <h2>Threat Count Summary</h2>

        <table
          style={{
            width: "100%",
            borderCollapse: "collapse"
          }}
        >
          <thead>
            <tr>
              <th
                style={{
                  textAlign: "left",
                  padding: "15px"
                }}
              >
                Threat Type
              </th>

              <th
                style={{
                  textAlign: "left",
                  padding: "15px"
                }}
              >
                Count
              </th>
            </tr>
          </thead>

          <tbody>
            {threatData.map((item, index) => (
              <tr key={index}>
                <td style={{ padding: "15px" }}>
                  {item.name}
                </td>

                <td
                  style={{
                    padding: "15px",
                    color: "#38bdf8",
                    fontWeight: "bold"
                  }}
                >
                  {item.value}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

    </div>
  );
}