import { Card, CardContent, Typography } from "@mui/material";

export default function CriticalAlerts() {

  return (
    <Card
      sx={{
        background:"#111827",
        color:"white",
        borderRadius:3
      }}
    >
      <CardContent>

        <Typography
          variant="h6"
          color="error"
          gutterBottom
        >
          Critical Alerts
        </Typography>

        <Typography>
          Unauthorized Access Detected
        </Typography>

        <Typography>
          Firewall Attack Identified
        </Typography>

        <Typography>
          High Risk Malware Activity
        </Typography>

      </CardContent>
    </Card>
  );
}