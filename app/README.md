# 📱 SIGAP Mobile — Aplikasi Pengemudi

> Flutter App untuk Pengemudi Truk Sampah DKI Jakarta
> Bagian dari ekosistem **SIGAP — Sistem Integrasi Gerak Armada Pintar**

---

## 🎨 Brand Colors

Mengikuti identitas visual resmi **Dinas Lingkungan Hidup DKI Jakarta**:

| Nama | Hex | Kegunaan |
|---|---|---|
| **Orange** | `#f59827` | Primary action, tombol utama, highlight status aktif |
| **Green** | `#27ab7d` | Success state, on-route, navigasi, konfirmasi |
| **White** | `#ffffff` | Background utama seluruh aplikasi |
| **Orange Light** | `#fff3e0` | Background card, area highlight ringan |
| **Green Light** | `#e8f8f3` | Background badge sukses, status aman |
| **Dark Text** | `#1a1a1a` | Teks utama |
| **Grey Text** | `#888888` | Teks sekunder, label |

### Palet di Flutter

```dart
// lib/theme/app_colors.dart

class AppColors {
  static const Color orange      = Color(0xFFf59827);
  static const Color green       = Color(0xFF27ab7d);
  static const Color white       = Color(0xFFffffff);
  static const Color orangeLight = Color(0xFFfff3e0);
  static const Color greenLight  = Color(0xFFe8f8f3);
  static const Color darkText    = Color(0xFF1a1a1a);
  static const Color greyText    = Color(0xFF888888);
}
```

### Theme Flutter

```dart
// lib/theme/app_theme.dart

ThemeData sigapTheme = ThemeData(
  scaffoldBackgroundColor: AppColors.white,
  primaryColor: AppColors.orange,
  colorScheme: ColorScheme.light(
    primary:   AppColors.orange,
    secondary: AppColors.green,
    background: AppColors.white,
    surface:   AppColors.white,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.orange,
      foregroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: AppColors.white,
    foregroundColor: AppColors.darkText,
    elevation: 0,
    iconTheme: IconThemeData(color: AppColors.orange),
    titleTextStyle: TextStyle(
      color: AppColors.darkText,
      fontWeight: FontWeight.bold,
      fontSize: 18,
    ),
  ),
);
```

---

## Penggunaan Warna Per Komponen

### Status Truk
```dart
// Warna status armada — konsisten di app dan dashboard
Color getStatusColor(String status) {
  switch (status) {
    case 'ON_ROUTE':   return AppColors.green;    // #27ab7d ✅
    case 'VIOLATION':  return Color(0xFFef4444);  // merah ⚠️
    case 'IDLE':       return AppColors.orange;   // #f59827 🟠
    case 'OFFLINE':    return Color(0xFF888888);  // abu ⚫
    default:           return AppColors.greyText;
  }
}
```

### Tombol Utama (Orange)
```dart
// Tombol aksi primer — selalu orange
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.orange,   // #f59827
    foregroundColor: AppColors.white,
    minimumSize: Size(double.infinity, 56),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
  onPressed: () {},
  child: Text('MULAI SHIFT', style: TextStyle(
    fontSize: 16, fontWeight: FontWeight.bold,
  )),
)
```

### Badge Status (Green)
```dart
// Badge on-route / sukses — selalu green
Container(
  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  decoration: BoxDecoration(
    color: AppColors.greenLight,         // background hijau muda
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: AppColors.green), // border hijau
  ),
  child: Text('ON DUTY ✅',
    style: TextStyle(
      color: AppColors.green,            // #27ab7d
      fontWeight: FontWeight.bold,
      fontSize: 13,
    ),
  ),
)
```

### Card Informasi (White + Orange accent)
```dart
Container(
  decoration: BoxDecoration(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border(
      left: BorderSide(color: AppColors.orange, width: 4), // aksen orange
    ),
    boxShadow: [BoxShadow(
      color: Colors.black.withOpacity(0.06),
      blurRadius: 8, offset: Offset(0, 2),
    )],
  ),
  child: ...
)
```

### AppBar
```dart
// AppBar putih dengan logo/ikon orange
AppBar(
  backgroundColor: AppColors.white,
  elevation: 0,
  title: Row(children: [
    Icon(Icons.local_shipping, color: AppColors.orange),
    SizedBox(width: 8),
    Text('SIGAP', style: TextStyle(
      color: AppColors.darkText,
      fontWeight: FontWeight.bold,
    )),
  ]),
  actions: [
    Container(
      margin: EdgeInsets.all(8),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.greenLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('ON DUTY', style: TextStyle(
        color: AppColors.green, fontWeight: FontWeight.bold,
      )),
    )
  ],
)
```

---

## Tentang Aplikasi Ini

SIGAP Mobile adalah aplikasi Android yang terpasang pada HP dedicated di setiap truk sampah DKI Jakarta. Aplikasi ini menjadi jembatan antara pengemudi di lapangan dan sistem AI di backend — secara otomatis mengirimkan data GPS real-time, menerima instruksi rute dari dispatcher, dan memungkinkan pengemudi melaporkan insiden lapangan.

> **HP dedicated per truk** yang disediakan DLH — bukan HP pribadi pengemudi. GPS selalu aktif dan tidak bisa dinonaktifkan.

---

## Alur Kerja Pengemudi

```
Mulai Shift → Login + Foto Selfie
      ↓
GPS otomatis aktif di background
      ↓
Lihat Rute di Peta
      ↓
Ikuti rute → Terima notifikasi kalau berubah
      ↓
Tiba di TPA → Check-in otomatis
      ↓
Insiden? → Foto + lapor
      ↓
Selesai shift → Logout
```

---

## Screen Utama

```
┌─────────────────────┐    ┌─────────────────────┐
│  [putih] LOGIN      │    │  [putih] HOME        │
│                     │    │                      │
│  [📷 Foto Selfie]   │    │  Truk: B-1234-DLH   │
│  ─────────────────  │    │  ┌──────────────────┐│
│  ID Kendaraan:      │    │  │ ON DUTY ✅[hijau] ││
│  [____________]     │    │  └──────────────────┘│
│                     │    │                      │
│  ┌───────────────┐  │    │  ┌────────────────┐  │
│  │ MULAI SHIFT   │  │    │  │ 🗺️  LIHAT RUTE │  │
│  │  [orange bg]  │  │    │  │  [orange bg]   │  │
│  └───────────────┘  │    │  └────────────────┘  │
└─────────────────────┘    │  ┌────────────────┐  │
                           │  │ 📷 LAPOR       │  │
                           │  │  [green bg]    │  │
                           │  └────────────────┘  │
                           └─────────────────────┘

┌─────────────────────┐    ┌─────────────────────┐
│  [putih] RUTE       │    │  [putih] LAPORAN     │
│                     │    │                      │
│  [PETA - putih bg]  │    │  Jenis Masalah:      │
│  rute = garis hijau │    │  ┌──────────────┐    │
│                     │    │  │🔧 Truk Rusak │    │
│  ┌────────────────┐ │    │  └──────────────┘    │
│  │Berikutnya:     │ │    │  ┌──────────────┐    │
│  │TPS Cakung A    │ │    │  │🚦 Jalan Macet│    │
│  │2.3km → kanan   │ │    │  └──────────────┘    │
│  │[orange accent] │ │    │  ┌──────────────┐    │
│  └────────────────┘ │    │  │📷 AMBIL FOTO │    │
│                     │    │  │ [orange bg]  │    │
│  Slot TPA: 10.30    │    │  └──────────────┘    │
│  ETA: 10.15 ✅[hijau│    │  ┌──────────────┐    │
└─────────────────────┘    │  │   KIRIM      │    │
                           │  │ [green bg]   │    │
                           │  └──────────────┘    │
                           └─────────────────────┘
```

---

## Tech Stack

| Kebutuhan | Package | Versi |
|---|---|---|
| GPS background | `geolocator` | ^10.0.0 |
| GPS aktif saat app tertutup | `background_locator_2` | ^2.0.0 |
| Peta navigasi | `flutter_map` | ^6.0.0 |
| Real-time ke server | `web_socket_channel` | ^2.4.0 |
| Push notifikasi | `firebase_messaging` | ^14.0.0 |
| Notifikasi lokal | `flutter_local_notifications` | ^16.0.0 |
| Foto insiden | `image_picker` | ^1.0.0 |
| HTTP API | `dio` | ^5.0.0 |
| Permission GPS | `permission_handler` | ^11.0.0 |

---

## Struktur Folder

```
mobile/lib/
├── main.dart
├── theme/
│   ├── app_colors.dart       ← definisi warna brand
│   └── app_theme.dart        ← ThemeData global
├── screens/
│   ├── login_screen.dart
│   ├── home_screen.dart
│   ├── route_screen.dart
│   └── report_screen.dart
├── services/
│   ├── gps_service.dart
│   ├── websocket_service.dart
│   └── notification_service.dart
└── models/
    ├── truck_model.dart
    └── route_model.dart
```

---

## Setup

```bash
cd sigap/mobile
flutter pub get
flutter run
flutter build apk --release
```

---

> Bagian dari ekosistem **SIGAP** — [Backend](../backend/README.md) · [Web Dashboard](../dashboard/README.md)
