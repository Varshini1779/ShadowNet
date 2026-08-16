import { Link, useLocation } from "react-router-dom";

export default function Sidebar() {
  const location = useLocation();

  const menuStyle = (path) => ({
    display: "block",
    padding: "14px",
    marginBottom: "10px",
    borderRadius: "10px",
    textDecoration: "none",
    color: "white",
    background:
      location.pathname === path
        ? "#1e40af"
        : "transparent"
  });

  return (
    <div
      style={{
        width: "240px",
        background: "#0f172a",
        height: "100vh",
        position: "fixed",
        padding: "20px",
        borderRight: "1px solid #1e293b"
      }}
    >
      <h1
        style={{
          color: "#38bdf8",
          textAlign: "center"
        }}
      >
        ShadowNet
      </h1>

      <div style={{ marginTop: "40px" }}>
        <Link to="/" style={menuStyle("/")}>
          Dashboard
        </Link>

        <Link
          to="/threats"
          style={menuStyle("/threats")}
        >
          Threats
        </Link>

        <Link
          to="/incidents"
          style={menuStyle("/incidents")}
        >
          Incidents
        </Link>

        <Link
          to="/analytics"
          style={menuStyle("/analytics")}
        >
          Analytics
        </Link>
      </div>
    </div>
  );
}