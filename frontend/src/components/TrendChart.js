import {
  LineChart,
  Line,
  CartesianGrid,
  XAxis,
  YAxis,
  Tooltip,
  ResponsiveContainer
} from "recharts";

export default function TrendChart() {

  const data = [
    { day: "Mon", alerts: 5 },
    { day: "Tue", alerts: 8 },
    { day: "Wed", alerts: 4 },
    { day: "Thu", alerts: 12 },
    { day: "Fri", alerts: 9 },
    { day: "Sat", alerts: 15 },
    { day: "Sun", alerts: 11 }
  ];

  return (
    <ResponsiveContainer width="100%" height={250}>
      <LineChart data={data}>
        <CartesianGrid stroke="#334155" />
        <XAxis dataKey="day" stroke="#94a3b8" />
        <YAxis stroke="#94a3b8" />
        <Tooltip />
        <Line
          type="monotone"
          dataKey="alerts"
          stroke="#38bdf8"
          strokeWidth={3}
        />
      </LineChart>
    </ResponsiveContainer>
  );
}