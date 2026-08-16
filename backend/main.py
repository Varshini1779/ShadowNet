from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from routes.alerts import router as alerts_router
from routes.threats import router as threats_router
from routes.incidents import router as incidents_router
from routes.dashboard import router as dashboard_router
from routes.critical import router as critical_router
from routes.analytics import router as analytics_router


app = FastAPI(
    title="ShadowNet Security API",
    version="1.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
def home():
    return {
        "message": "ShadowNet API Running Successfully"
    }

app.include_router(alerts_router)
app.include_router(threats_router)
app.include_router(incidents_router)
app.include_router(dashboard_router)
app.include_router(critical_router)
app.include_router(analytics_router)