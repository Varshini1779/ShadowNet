import "./App.css";
import { BrowserRouter, Routes, Route } from "react-router-dom";

import Sidebar from "./components/Sidebar";

import Dashboard from "./pages/Dashboard";
import Threats from "./pages/Threats";
import Incidents from "./pages/Incidents";
import Analytics from "./pages/Analytics";

function App() {
  return (
    <BrowserRouter>
      <div
        style={{
          display: "flex",
          background: "#020617",
          minHeight: "100vh",
        }}
      >
        <Sidebar />

        <div
          style={{
            marginLeft: "250px",
            width: "100%",
            padding: "20px",
          }}
        >
          <Routes>
            <Route path="/" element={<Dashboard />} />
            <Route path="/threats" element={<Threats />} />
            <Route path="/incidents" element={<Incidents />} />
            <Route path="/analytics" element={<Analytics />} />
          </Routes>
        </div>
      </div>
    </BrowserRouter>
  );
}

export default App;