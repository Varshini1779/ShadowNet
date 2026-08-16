import React, { useEffect, useState } from "react";
import axios from "axios";

export default function Incidents() {

  const [incidents, setIncidents] = useState([]);

  useEffect(() => {
    loadIncidents();
  }, []);

  const loadIncidents = async () => {
    const res = await axios.get(
      "http://127.0.0.1:8000/incidents"
    );

    setIncidents(res.data);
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
          fontSize: "42px"
        }}
      >
        Incident Management Center
      </h1>

      <div
        className="kpi-card"
        style={{
          marginTop: "25px"
        }}
      >
        <h2>Recent Security Incidents</h2>

        <table
          style={{
            width: "100%",
            borderCollapse: "collapse",
            marginTop: "20px"
          }}
        >
          <thead>
            <tr>
              <th style={headerStyle}>Alert Type</th>
              <th style={headerStyle}>Message</th>
              <th style={headerStyle}>Timestamp</th>
            </tr>
          </thead>

          <tbody>
            {incidents.map((incident, index) => (
              <tr key={index}>
                <td style={cellStyle}>
                  {incident[1]}
                </td>

                <td style={cellStyle}>
                  {incident[2]}
                </td>

                <td style={cellStyle}>
                  {incident[3]}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}

const headerStyle = {
  textAlign: "left",
  padding: "15px",
  borderBottom: "1px solid #334155"
};

const cellStyle = {
  padding: "15px",
  borderBottom: "1px solid #1e293b"
};