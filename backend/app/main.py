from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional

app = FastAPI(
    title="SIGAP Dashboard API",
    description="Backend API untuk Sistem Integrasi Gerak Armada Pintar (SIGAP) Dinas Lingkungan Hidup DKI Jakarta",
    version="1.0.0"
)

# Enable CORS for Next.js Frontend & Mobile
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Mengizinkan semua origin agar web/mobile bisa akses bebas
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Pydantic Schemas for API documentation
class Truck(BaseModel):
    id: str
    truckId: str
    driver: str
    status: str  # VIOLATION, IDLE, ON_ROUTE, OFFLINE
    lng: float
    lat: float
    speed: float
    weight: float
    route: str
    violationDetail: Optional[str] = None

class Alert(BaseModel):
    id: str
    truckId: str
    time: str
    type: str  # VIOLATION, WARNING, INFO
    message: str

# Mock Data (based on useFleetData hook in frontend)
MOCK_TRUCKS = [
    {
        "id": "1",
        "truckId": "B-1234-DLH",
        "driver": "Bambang Pamungkas",
        "status": "VIOLATION",
        "lng": 106.8272,
        "lat": -6.1751,
        "speed": 0,
        "weight": 8.5,
        "route": "Zone A -> TPA Bantar Gebang",
        "violationDetail": "Route Deviation: Keluar dari Jl. M.H. Thamrin ke jalur lambat"
    },
    {
        "id": "2",
        "truckId": "B-9988-DLH",
        "driver": "Budi Sudarsono",
        "status": "IDLE",
        "lng": 106.8483,
        "lat": -6.1915,
        "speed": 0,
        "weight": 4.2,
        "route": "Zone B -> TPS Menteng",
        "violationDetail": "Berhenti > 35 Menit tanpa konfirmasi"
    },
    {
        "id": "3",
        "truckId": "B-5566-DLH",
        "driver": "Eko Purjianto",
        "status": "ON_ROUTE",
        "lng": 106.8060,
        "lat": -6.2297,
        "speed": 45,
        "weight": 6.8,
        "route": "Zone C -> TPA Bantar Gebang"
    },
    {
        "id": "4",
        "truckId": "B-8833-DLH",
        "driver": "Kurniawan Dwi Y.",
        "status": "ON_ROUTE",
        "lng": 106.8326,
        "lat": -6.1432,
        "speed": 38,
        "weight": 7.1,
        "route": "Zone D -> TPS Ancol"
    },
    {
        "id": "5",
        "truckId": "B-7722-DLH",
        "driver": "Gendut Doni",
        "status": "VIOLATION",
        "lng": 106.7972,
        "lat": -6.1995,
        "speed": 85,
        "weight": 9.0,
        "route": "Zone E -> TPA Bantar Gebang",
        "violationDetail": "Batas Kecepatan Terlampaui (85 km/h di area Tol Kota)"
    }
]

MOCK_ALERTS = [
    {
        "id": "1",
        "truckId": "B-1234-DLH",
        "time": "10:42 AM",
        "type": "VIOLATION",
        "message": "Route Deviation - Sudirman Axis"
    },
    {
        "id": "2",
        "truckId": "B-9988-DLH",
        "time": "10:35 AM",
        "type": "WARNING",
        "message": "Idle for > 30 mins - Menteng Area"
    },
    {
        "id": "3",
        "truckId": "B-5566-DLH",
        "time": "10:15 AM",
        "type": "INFO",
        "message": "Regular Maintenance Completed"
    },
    {
        "id": "4",
        "truckId": "B-7722-DLH",
        "time": "09:55 AM",
        "type": "VIOLATION",
        "message": "Speed Limit Exceeded (85 km/h) - Tol Slipi"
    }
]

@app.get("/")
def read_root():
    return {
        "message": "Welcome to SIGAP Backend API",
        "docs_url": "/docs",
        "status": "online"
    }

@app.get("/api/health")
def health_check():
    return {"status": "healthy"}

@app.get("/api/trucks", response_model=List[Truck])
def get_trucks():
    """Mengambil semua data armada truk secara real-time"""
    return MOCK_TRUCKS

@app.get("/api/alerts", response_model=List[Alert])
def get_alerts():
    """Mengambil semua notifikasi peringatan/pelanggaran terbaru"""
    return MOCK_ALERTS
