import uvicorn

if __name__ == "__main__":
    # Menjalankan aplikasi agar bisa diakses oleh emulator/hp lain di jaringan lokal
    uvicorn.run("app.main:app", host="0.0.0.0", port=8000, reload=True)
