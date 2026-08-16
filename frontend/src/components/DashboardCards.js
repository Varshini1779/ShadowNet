import { Grid, Card, CardContent, Typography } from "@mui/material";

export default function DashboardCards({ dashboard, threats }) {
  return (
    <Grid container spacing={2}>
      <Grid item xs={12} md={3}>
        <Card sx={{ background:"#111827", color:"white", borderRadius:3 }}>
          <CardContent>
            <Typography>Total Alerts</Typography>
            <Typography variant="h3" color="error">
              {dashboard.total_alerts}
            </Typography>
          </CardContent>
        </Card>
      </Grid>

      <Grid item xs={12} md={3}>
        <Card sx={{ background:"#111827", color:"white", borderRadius:3 }}>
          <CardContent>
            <Typography>Threat Types</Typography>
            <Typography variant="h3" color="success.main">
              {threats.length}
            </Typography>
          </CardContent>
        </Card>
      </Grid>

      <Grid item xs={12} md={3}>
        <Card sx={{ background:"#111827", color:"white", borderRadius:3 }}>
          <CardContent>
            <Typography>Critical Status</Typography>
            <Typography variant="h4" color="warning.main">
              ACTIVE
            </Typography>
          </CardContent>
        </Card>
      </Grid>

      <Grid item xs={12} md={3}>
        <Card sx={{ background:"#111827", color:"white", borderRadius:3 }}>
          <CardContent>
            <Typography>Monitoring</Typography>
            <Typography variant="h4" color="info.main">
              24/7
            </Typography>
          </CardContent>
        </Card>
      </Grid>
    </Grid>
  );
}