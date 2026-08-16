import React, { useEffect, useState } from "react";
import axios from "axios";

export default function Threats() {
  const [threats, setThreats] = useState([]);

  useEffect(() => {
    loadThreats();
  }, []);

  const loadThreats = async () => {
    const res = await axios.get(
      "http://127.0.0.1:8000/threats"
    );

    setThreats(res.data);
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
        Threat Intelligence Center
      </h1>

      <div
        className="kpi-card"
        style={{
          marginTop: "25px"
        }}
      >
        <h2>Threat Summary</h2>

        <table
          style={{
            width: "100%",
            borderCollapse: "collapse",
            marginTop: "20px"
          }}
        >
          <thead>
            <tr>
              <th
                style={{
                  textAlign: "left",
                  padding: "15px",
                  borderBottom:
                    "1px solid #334155"
                }}
              >
                Threat Type
              </th>

              <th
                style={{
                  textAlign: "left",
                  padding: "15px",
                  borderBottom:
                    "1px solid #334155"
                }}
              >
                Count
              </th>
            </tr>
          </thead>

          <tbody>
            {threats.map((item, index) => (
              <tr key={index}>
                <td
                  style={{
                    padding: "15px",
                    borderBottom:
                      "1px solid #1e293b"
                  }}
                >
                  {item[0]}
                </td>

                <td
                  style={{
                    padding: "15px",
                    borderBottom:
                      "1px solid #1e293b",
                    color: "#38bdf8",
                    fontWeight: "bold"
                  }}
                >
                  {item[1]}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}