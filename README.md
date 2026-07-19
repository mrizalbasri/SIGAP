# 🚛 SIGAP — Sistem Integrasi Gerak Armada Pintar

> Ekosistem digital untuk monitoring dan manajemen armada truk kebersihan **Dinas Lingkungan Hidup DKI Jakarta** secara real-time.

---

## 📦 Struktur Monorepo

| Folder | Tech Stack | Deskripsi |
|---|---|---|
| [`/backend`](./backend) | Python · FastAPI | REST API pusat — data armada, alert, GPS |
| [`/frontend`](./frontend) | Next.js · TypeScript | Web Dashboard untuk Dispatcher & Manager DLH |
| [`/app`](./app) | Flutter · Dart | Aplikasi Mobile untuk Driver Armada |

---

## 🚀 Cara Menjalankan

### Backend (FastAPI)
```bash
cd backend
py -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
python run.py
# API berjalan di http://localhost:8000
# Docs: http://localhost:8000/docs
```

### Frontend (Next.js)
```bash
cd frontend
npm install
npm run dev
# Berjalan di http://localhost:3000
```

### Mobile (Flutter)
```bash
cd app
flutter pub get
flutter run
```

---

## 🎨 Brand Colors DLH DKI Jakarta

| Warna | Hex | Kegunaan |
|---|---|---|
| Orange | `#f59827` | Primary action, alert, navbar active |
| Green | `#27ab7d` | Success, on-route status |

---

## 📡 API Endpoints

| Method | Endpoint | Deskripsi |
|---|---|---|
| GET | `/api/health` | Health check |
| GET | `/api/trucks` | Data seluruh armada truk |
| GET | `/api/alerts` | Riwayat alert & pelanggaran |
