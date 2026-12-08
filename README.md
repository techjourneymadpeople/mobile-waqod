# Waqod

**Your Daily Islamic Companion** — Aplikasi pendamping Muslim modern berbasis Flutter (Android) untuk membaca Al-Qur'an, memantau jadwal salat, mempelajari hadis, dan melihat kalender Hijriah dengan antarmuka Material 3 yang tenang, minimalis, dan nyaman dibaca.

---

## Fitur Utama (v1.0.0)

- **Beranda (Home Dashboard):** Ringkasan jadwal salat berikutnya, tanggal Hijriah & Masehi hari ini, lanjut baca Al-Qur'an, ayat pilihan, hadis pilihan, dan akses cepat ke fitur utama.
- **Al-Qur'an & Tafsir:** Daftar 114 surah dengan pencarian, Quran Reader menggunakan font Arab *Scheherazade New*, terjemahan bahasa Indonesia, tafsir multi-sumber (Kemenag Ringkas, Kemenag Lengkap, Quraish Shihab, Jalalayn), pengaturan tipografi Arab terpisah, bookmark ayat, serta riwayat & posisi terakhir dibaca.
- **Audio Murottal:** Pemutar audio ayat per ayat maupun surah (`just_audio`) dengan kontrol putar/jeda, *seek slider*, navigasi ayat sebelumnya/berikutnya, dan mode pengulangan (*Mati*, *Ulang Ayat*, *Ulang Semua*).
- **Jadwal Salat & Notifikasi:** Pemilihan kota/kabupaten di Indonesia (dengan pemeriksaan izin lokasi GPS opsional dan *fallback* manual), hitung mundur menuju waktu salat berikutnya, *cache* jadwal bulanan untuk akses offline, serta pengaturan notifikasi lokal per waktu salat.
- **Ensiklopedia Hadis:** Eksplorasi koleksi hadis dengan paginasi, pencarian kata kunci, halaman detail (teks Arab, terjemahan, derajat hadis, takhrij, dan hikmah), serta bookmark lokal.
- **Kalender Hijriah:** Tampilan kalender bulanan Masehi/Hijriah, navigasi antarbulan, verifikasi detail tanggal terpilih, konversi tanggal Masehi ↔ Hijriah, dan referensi hari penting Hijriah.
- **Konten Offline (Opsional):** Mode online adalah default. Pengguna dapat mengunduh paket konten secara manual (*Daftar 114 Surah*, *Surah Pilihan*, *Juz 30*, dan *Hadis Pilihan*) lengkap dengan indikator progres, pembatalan, coba ulang, validasi integritas data, dan manajemen penyimpanan.
- **Pengaturan & Tema:** Pilihan tema **Sistem**, **Terang**, dan **Gelap** (Material 3) yang tersimpan lokal, akses cepat tipografi Al-Qur'an, notifikasi salat, manajemen konten offline, dan informasi atribusi sumber data.

---

## Teknologi & Arsitektur

- **Framework:** Flutter & Dart (`^3.5.4`) — Material 3
- **Arsitektur:** *Feature-Based Clean Architecture* (`presentation`, `domain`, `data`)
- **State Management & DI:** `flutter_riverpod`
- **Routing:** `go_router`
- **Networking:** `dio` (terpusat melalui `DioClient`)
- **Penyimpanan Lokal:** `shared_preferences`, `path_provider`
- **Audio, Notifikasi & Lokasi:** `just_audio`, `flutter_local_notifications`, `timezone`, `geolocator`
- **Font Bundled (SIL OFL):** `Plus Jakarta Sans` (UI) & `Scheherazade New` (Arab/Al-Qur'an)
- **Target Android:** `minSdk = 28` (Android 9 Pie), `compileSdk = 35`, `targetSdk = 35`
- **Sumber Data API:** [MyQuran API v3](https://api.myquran.com/v3/doc) & Kementerian Agama RI

---

## Struktur Proyek

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── router/
│   │   └── app_router.dart
│   └── theme/
│       ├── app_colors.dart
│       ├── app_radius.dart
│       ├── app_spacing.dart
│       ├── app_theme.dart
│       └── app_typography.dart
├── core/
│   ├── errors/
│   ├── network/
│   └── services/
├── features/
│   ├── audio/
│   ├── hadith/
│   ├── hijri_calendar/
│   ├── home/
│   ├── offline_content/
│   ├── prayer/
│   ├── quran/
│   └── settings/
└── shared/
    └── widgets/
```

Dokumentasi acuan produk dan arsitektur tersedia di [docs/WAQOD_PRODUCT_BLUEPRINT_UI_UX_FOUNDATION.md](docs/WAQOD_PRODUCT_BLUEPRINT_UI_UX_FOUNDATION.md).

---

## Menjalankan Proyek

1. Pastikan Flutter SDK (`3.24.5` atau kompatibel dengan Dart `^3.5.4`) sudah terpasang.
2. Unduh dependensi:
   ```bash
   flutter pub get
   ```
3. Jalankan analisis statis dan pengujian:
   ```bash
   flutter analyze
   flutter test
   ```
4. Jalankan aplikasi atau buat build debug APK:
   ```bash
   flutter run
   flutter build apk --debug
   ```
