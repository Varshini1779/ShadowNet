import {
  PieChart,
  Pie,
  Cell,
  Tooltip,
  ResponsiveContainer
} from "recharts";

const COLORS = [
  "#ef4444",
  "#f97316",
  "#22c55e",
  "#38bdf8",
  "#a855f7",
  "#eab308"
];

export default function ThreatPieChart() {

  const data = [
    { name: "Kafka", value: 16 },
    { name: "Malware", value: 1 },
    { name: "Phishing", value: 1 },
    { name: "DDoS", value: 1 },
    { name: "Cloud", value: 1 },
    { name: "Brute Force", value: 1 }
  ];

  return (
    <ResponsiveContainer width="100%" height={250}>
      <PieChart>
        <Pie
          data={data}
          dataKey="value"
          outerRadius={90}
          label
        >
          {data.map((entry, index) => (
            <Cell
              key={index}
              fill={COLORS[index % COLORS.length]}
            />
          ))}
        </Pie>

        <Tooltip />
      </PieChart>
    </ResponsiveContainer>
  );
}