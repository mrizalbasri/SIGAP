# SIGAP Backend API

Backend ini dibangun menggunakan **FastAPI** untuk menyajikan data armada truk, alert, dan simulator untuk dashboard SIGAP.

## Persiapan dan Instalasi (Windows)

1. **Buka terminal** dan arahkan ke folder `backend` ini:
   ```bash
   cd backend
   ```

2. **Buat Virtual Environment** Python:
   ```bash
   py -m venv venv
   ```

3. **Aktifkan Virtual Environment**:
   ```bash
   .\venv\Scripts\activate
   ```

4. **Instal Dependensi**:
   ```bash
   pip install -r requirements.txt
   ```

## Menjalankan Server

Setelah virtual environment aktif, jalankan server dengan perintah:
```bash
python run.py
```

Server akan berjalan secara lokal di:
* API Base: [http://127.0.0.1:8000](http://127.0.0.1:8000)
* Dokumentasi Otomatis (Swagger UI): [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)
* JSON Schema (Redoc): [http://127.0.0.1:8000/redoc](http://127.0.0.1:8000/redoc)

## Endpoint yang Tersedia

* `GET /` — Halaman selamat datang dan status server.
* `GET /api/health` — Health check endpoint.
* `GET /api/trucks` — Mengambil data armada truk real-time.
* `GET /api/alerts` — Mengambil riwayat alert / pelanggaran terbaru.
