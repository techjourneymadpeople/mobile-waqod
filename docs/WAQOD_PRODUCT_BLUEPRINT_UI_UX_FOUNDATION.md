# Waqod — Product Blueprint & UI/UX Foundation

**Dokumen:** Product Blueprint & UI/UX Foundation  
**Produk:** Waqod  
**Platform awal:** Android  
**Framework:** Flutter  
**API Provider:** MyQuran API v3 — https://api.myquran.com/v3/doc  
**Status:** Baseline pengembangan  
**Tujuan dokumen:** Menjadi acuan utama Antigravity IDE saat mengimplementasikan aplikasi Waqod.

---

## 1. Product Overview

### 1.1 Product Vision

Waqod adalah aplikasi pendamping Muslim modern untuk membaca dan memahami Al-Qur'an, mengetahui jadwal salat, mempelajari hadis, serta melihat kalender Hijriah. Aplikasi mengutamakan pengalaman yang tenang, minimalis, nyaman dibaca, akurat, dan dapat digunakan secara online maupun offline setelah pengguna mengunduh konten.

**Tagline:** Your Daily Islamic Companion

### 1.2 Product Goals

- Menyediakan Quran Reader dengan teks Arab, terjemahan, dan tafsir.
- Menyediakan jadwal salat berdasarkan lokasi pengguna.
- Menyediakan eksplorasi dan pencarian hadis.
- Menyediakan kalender Hijriah dan informasi hari penting Islam.
- Menyediakan opsi download konten untuk akses offline.
- Menjaga UI/UX konsisten, aksesibel, dan responsif.

### 1.3 Product Principles

| Prinsip | Implementasi |
|---|---|
| Quran First | Al-Qur'an adalah fitur utama aplikasi |
| Clean Minimalist | UI tenang, tidak padat, minim dekorasi |
| Reliability | Data dan status konten ditampilkan secara jelas |
| Offline Optional | Offline hanya tersedia untuk konten yang diunduh pengguna |
| Privacy First | Tidak mewajibkan akun pada MVP |
| Accessible | Mendukung text scaling, kontras, dan touch target yang memadai |
| Modular | Setiap feature terisolasi dengan arsitektur konsisten |

---

## 2. Scope

### 2.1 MVP — In Scope

- Home Dashboard
- Quran: daftar surah, reader, terjemahan, tafsir
- Audio murottal (sesuai endpoint dan hak distribusi yang tersedia)
- Bookmark ayat dan hadis
- Reading history / continue reading
- Jadwal salat dan countdown salat berikutnya
- Pengaturan lokasi dan notifikasi salat
- Hadis: explore, detail, pencarian
- Kalender Hijriah
- Offline Content Manager
- Settings
- Light Mode dan Dark Mode

### 2.2 Future Release — Out of Scope MVP

- Arah kiblat
- Doa harian
- Asmaul Husna
- Widget homescreen
- Cloud sync
- User account
- Statistik aktivitas membaca
- Backend milik sendiri, kecuali terbukti diperlukan

Jangan menambahkan scope future release tanpa permintaan eksplisit.

---

## 3. Information Architecture

### 3.1 Bottom Navigation

Gunakan lima destinasi utama:

1. Beranda
2. Qur'an
3. Salat
4. Hadis
5. Kalender

Settings dapat diakses dari Beranda atau action pada AppBar. Hindari menambah item bottom navigation.

### 3.2 Page Structure

**Home**
- Prayer summary / waktu salat berikutnya
- Tanggal Hijriah
- Continue Reading
- Daily Ayah
- Daily Hadith
- Akses cepat ke fitur utama

**Quran**
- Surah list
- Juz list (jika didukung sumber)
- Quran Reader
- Translation
- Tafsir
- Audio player
- Bookmark
- Reading history

**Prayer**
- Prayer schedule
- Next prayer countdown
- Location selection
- Notification preferences
- Azan audio settings

**Hadith**
- Hadith explore / collection
- Hadith detail
- Search
- Bookmark

**Hijri Calendar**
- Monthly calendar
- Hijri and Gregorian dates
- Islamic events (jika data sumber tersedia)

**Settings**
- Theme
- Quran font size
- Translation/tafsir preferences
- Notification settings
- Offline Content
- Storage management
- About / attribution / API source

---

## 4. User Flows

### 4.1 First Launch

1. Splash screen
2. Onboarding singkat
3. Theme preference (boleh dilewati)
4. Location permission/contextual location setup (boleh dilewati)
5. Home Dashboard
6. Online access menjadi default
7. Pengguna dapat memilih konten untuk diunduh dari Offline Content

Jangan meminta izin lokasi atau notifikasi tanpa konteks yang jelas. Pengguna harus dapat melewati onboarding dan mengatur izin kemudian.

### 4.2 Quran Reader

1. Pengguna membuka daftar surah.
2. Memilih surah.
3. Aplikasi mengambil data dari API jika belum tersedia lokal.
4. Reader menampilkan teks Arab.
5. Terjemahan dan tafsir tersedia sesuai pilihan pengguna.
6. Posisi baca disimpan ke reading history.
7. Pengguna dapat bookmark ayat atau memilih download konten.

### 4.3 Online / Offline Content

- Jika data belum diunduh: konten membutuhkan internet dan diambil dari API.
- Jika data sudah diunduh dan valid: aplikasi dapat menggunakan data lokal.
- Jika offline dan data tidak tersedia lokal: tampilkan state offline-unavailable yang jelas, jangan tampilkan konten palsu atau placeholder seolah-olah data tersedia.
- Pengguna secara eksplisit memulai download.
- Pengguna dapat melihat progress, membatalkan, mencoba ulang, dan menghapus unduhan.
- Download harus divalidasi sebelum ditandai completed.

---

## 5. UI/UX Foundation

### 5.1 Design Direction

**Style:** Clean Minimalist, premium, tenang, modern, konten-first.

Jangan membuat tampilan penuh ornamen Islami, gradient berlebihan, atau card bertumpuk. Ornamen geometris boleh digunakan secara subtil dan tidak boleh mengganggu keterbacaan.

### 5.2 Color Palette

| Token | Light Value / Base |
|---|---|
| Primary | `#145A45` |
| Primary Container | `#DCEFE5` |
| Secondary | `#A8C3B0` |
| Accent Gold | `#C6A96C` |
| Light Background | `#FAF8F2` |
| Dark Background | `#101A16` |

Implementasikan warna melalui Theme/ColorScheme dan design tokens. Buat warna surface, text, border, error, success, dan state yang sesuai untuk Light/Dark Mode; jangan hardcode warna langsung di widget.

### 5.3 Typography

- UI font: Plus Jakarta Sans (atau alternatif yang tersedia dan terlisensi dengan baik).
- Quran Arabic: font mushaf/Uthmani yang kompatibel dengan glyph, harakat, ligatur, tanda waqaf, dan rendering Flutter.
- Arabic typography dan UI typography harus memiliki pengaturan terpisah.
- Pengguna dapat mengatur ukuran teks Quran.
- Jangan menggunakan font Arab UI biasa sebagai pengganti font mushaf tanpa verifikasi.

Skala UI awal:
- Display Large: 32 sp
- Headline Large: 28 sp
- Title Large: 22 sp
- Body Large: 16 sp
- Body Medium: 14 sp
- Label Medium: 12 sp

Skala tersebut adalah baseline dan harus tetap menghormati sistem text scaling.

### 5.4 Spacing and Radius Tokens

| Token | Value |
|---|---:|
| spacing_4 | 4 dp |
| spacing_8 | 8 dp |
| spacing_12 | 12 dp |
| spacing_16 | 16 dp |
| spacing_24 | 24 dp |
| spacing_32 | 32 dp |
| radius_small | 8 dp |
| radius_medium | 12 dp |
| radius_large | 16 dp |
| radius_xlarge | 24 dp |

### 5.5 UI Requirements

- Flutter Material 3.
- Support Light Mode and Dark Mode.
- Responsif untuk width 320 dp hingga tablet.
- Target interaksi minimum 48 × 48 dp.
- Tidak ada overflow.
- Mendukung text scaling setidaknya 1.5x.
- Loading, error, empty, success, dan offline-unavailable states harus dirancang.
- Gunakan design tokens; hindari magic numbers/colors.
- Prioritaskan keterbacaan teks Quran.
- Navigasi dan aksi utama harus jelas.
- Jangan mengubah business logic/API behavior ketika task hanya UI redesign.

---

## 6. Technical Foundation

### 6.1 Architecture

Gunakan **Feature-Based Clean Architecture** dengan pemisahan:

- Presentation: pages, widgets, state/providers
- Domain: entities, repository contracts, use cases
- Data: models, data sources, repository implementations

Dependency rule: Presentation bergantung pada Domain; Data mengimplementasikan kontrak Domain. Domain tidak bergantung pada Flutter UI, Dio, database, atau detail provider.

### 6.2 Recommended Stack

| Concern | Technology |
|---|---|
| Framework | Flutter |
| Language | Dart |
| UI | Material 3 |
| State Management | Riverpod |
| Routing | GoRouter |
| HTTP Client | Dio |
| Local Database | Drift + SQLite |
| Preferences | SharedPreferences |
| Audio Playback | just_audio |
| Background Audio | audio_service (jika diperlukan) |
| Local Notifications | flutter_local_notifications |
| Location | Geolocator |
| Timezone | timezone |
| Serialization | json_serializable |
| Testing | flutter_test, mocktail |

Antigravity wajib memeriksa kompatibilitas versi package terbaru dengan Flutter SDK project sebelum menambahkan dependency. Hindari dependency yang tidak diperlukan.

### 6.3 Suggested Project Structure

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── router/
│   │   └── app_router.dart
│   └── theme/
│       ├── app_theme.dart
│       ├── app_colors.dart
│       ├── app_typography.dart
│       ├── app_spacing.dart
│       └── app_radius.dart
├── core/
│   ├── network/
│   │   ├── dio_client.dart
│   │   ├── api_constants.dart
│   │   └── api_result.dart
│   ├── database/
│   │   ├── app_database.dart
│   │   └── tables/
│   ├── errors/
│   ├── services/
│   ├── utils/
│   └── widgets/
├── features/
│   ├── home/
│   ├── quran/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   ├── repositories/
│   │   │   └── usecases/
│   │   └── presentation/
│   │       ├── pages/
│   │       ├── widgets/
│   │       └── providers/
│   ├── prayer/
│   ├── hadith/
│   ├── hijri_calendar/
│   ├── bookmarks/
│   ├── offline_content/
│   ├── audio/
│   └── settings/
└── shared/
    ├── widgets/
    └── models/
```

Setiap feature selain Quran mengikuti pola layer yang sama sesuai kebutuhan. Jangan membuat folder atau abstraksi kosong hanya demi struktur.

---

## 7. MyQuran API Integration

**Documentation:** https://api.myquran.com/v3/doc  
**Base URL:** `https://api.myquran.com/v3`

MyQuran API v3 menjadi sumber data utama untuk Quran, translation/tafsir, prayer schedule, hadith, dan Hijri calendar sesuai endpoint yang tersedia.

### API Integration Rules

1. Baca dokumentasi API secara langsung sebelum implementasi endpoint.
2. Verifikasi endpoint, HTTP method, parameter, response schema, pagination, dan error response.
3. Jangan mengarang endpoint berdasarkan nama feature.
4. Centralize API access melalui Dio client.
5. Widget tidak boleh melakukan HTTP request langsung.
6. Map response ke model typed.
7. Handle timeout, network failure, malformed response, empty result, `400`, `404`, `429`, `500`, dan `503`.
8. Retry terbatas hanya untuk error transient; hormati rate limit.
9. Hindari request duplikat dan gunakan caching sesuai jenis data.
10. Simpan attribution dan ketentuan provider yang relevan.
11. Verifikasi izin penggunaan/distribusi teks, tafsir, dan audio sebelum publikasi.
12. Jangan mengklaim konten offline tersedia sebelum data berhasil diunduh dan divalidasi.

Endpoint harus dicatat dalam dokumentasi API mapping berdasarkan hasil verifikasi dokumentasi resmi. Jika endpoint atau schema tidak jelas, laporkan sebagai blocker/assumption dan jangan membuat implementasi palsu.

---

## 8. Offline Content Strategy

### 8.1 Product Rule

**Online adalah default. Offline bersifat optional dan berdasarkan download manual oleh pengguna.**

Tidak perlu mengunduh seluruh Quran, tafsir, hadis, atau audio saat first launch. Pengguna memilih dataset atau bagian konten yang diinginkan.

### 8.2 Content Candidates

| Content | Offline Support |
|---|---|
| Quran Arabic text | Downloadable |
| Translation | Downloadable separately |
| Tafsir | Downloadable separately, per available dataset |
| Quran audio | Optional file download |
| Hadith | Downloadable dataset/collection |
| Hijri calendar | Cache/download where source permits |
| Prayer schedules | Cache schedule for selected location/date range |
| Bookmarks | Local by default |
| Reading history | Local by default |
| User preferences | Local by default |

Offline availability harus mengikuti dukungan data/API dan hak distribusi. Jangan menganggap semua jenis konten pasti dapat diunduh.

### 8.3 Download Manager Requirements

- Content selection.
- Display estimated size when known; do not invent size estimates.
- Download progress (percentage/bytes where possible).
- Cancel download.
- Retry failed download.
- Validate downloaded data.
- Persist download metadata.
- Delete downloaded content.
- Show storage usage when measurable.
- Avoid duplicate downloads.
- Handle app interruption and partial downloads safely.
- Completed status only after validation and persistence succeed.

### 8.4 Local Data Model Candidates

- `surahs`
- `ayahs`
- `translations`
- `tafsirs`
- `hadiths`
- `bookmarks`
- `reading_history`
- `downloaded_content`
- `prayer_schedules`
- `app_preferences`

Nama dan schema tabel final harus ditentukan berdasarkan API schema serta query use cases. Audio disimpan sebagai file lokal; jangan menyimpan file audio besar sebagai SQLite BLOB.

### 8.5 Data Source Policy

Repository bertanggung jawab memilih data source:

- Data offline valid tersedia: baca lokal untuk request offline-capable.
- Data lokal tidak tersedia dan internet tersedia: fetch remote.
- Data lokal tidak tersedia dan internet tidak tersedia: return domain-level unavailable/offline error.
- Jangan menampilkan stale data sebagai data terkini tanpa penanda yang tepat, terutama untuk jadwal salat.
- Bookmark dan reading history tetap lokal untuk MVP.

---

## 9. Prayer Schedule & Notification Rules

- Jadwal salat harus berdasarkan lokasi yang dipilih/dideteksi dan metode perhitungan dari API.
- Jelaskan lokasi/metode bila relevan.
- Lokasi permission dapat ditolak; sediakan manual city selection.
- Countdown salat berikutnya harus menggunakan timezone lokal yang tepat.
- Fetch schedule tidak otomatis menjadwalkan notifikasi.
- Notifikasi membutuhkan permission dan local scheduling.
- Implementasikan pengaturan notifikasi per waktu salat.
- Perhatikan batasan background execution Android/iOS dan battery optimization.
- Jangan menjanjikan alarm/azan yang selalu tepat waktu pada semua perangkat tanpa menjelaskan keterbatasan OS.
- Audio azan harus menggunakan file yang legal untuk didistribusikan.

---

## 10. Quality Assurance

### 10.1 Required States

Untuk feature berbasis data, implementasikan:
- Initial/loading
- Success
- Empty
- Error
- Offline unavailable
- Downloading
- Download failed
- Download completed (untuk download feature)

### 10.2 Quran Content QA

Verifikasi:
- Surah number dan ayah number.
- Urutan ayat.
- Teks Arab dan harakat.
- Rendering ligatur, tanda waqaf, dan glyph.
- Mapping terjemahan ke ayat yang benar.
- Mapping tafsir ke surah/ayat yang benar.
- Reading position dan bookmark tidak tertukar.

### 10.3 Acceptance Criteria

Satu phase dianggap Done apabila:
- Requirements fase terpenuhi.
- UI sesuai design system.
- Tidak ada critical issue atau overflow.
- Light/Dark Mode bekerja.
- Analyzer tidak memiliki error baru.
- Test relevan lulus.
- Regression test relevan lulus.
- Tidak mengubah feature di luar scope tanpa alasan.
- Dokumentasi dan final report disediakan.

---

## 11. Development Roadmap

### Phase 00 — Project Initialization
- Inspect existing repository before changes.
- Setup Flutter project only if not already initialized.
- Configure dependencies and environment.
- Establish folder structure.
- Verify build, analyzer, and test baseline.
- Provide initial report.

### Phase 01 — Design System & App Shell
- Material 3 Theme.
- Color, typography, spacing, radius tokens.
- Light/Dark Mode.
- GoRouter.
- Bottom navigation.
- Shared UI components.
- Responsive shell.

### Phase 02 — Home Dashboard
- Home layout.
- Prayer summary.
- Hijri date.
- Continue Reading.
- Daily Ayah.
- Daily Hadith.
- Loading/error/empty states.

### Phase 03 — Quran Module
- Surah list.
- Quran Reader.
- Translation.
- Tafsir.
- Arabic typography settings.
- Bookmark.
- Reading history.
- Last reading position.

### Phase 04 — Audio Quran
- Qari selection (if supported).
- Player controls.
- Seek and repeat.
- Background playback as appropriate.
- Audio download (optional).
- Handle audio errors.

### Phase 05 — Prayer Management
- Location selection.
- Prayer schedule.
- Next prayer countdown.
- Notification preferences.
- Azan audio settings.
- Schedule caching.

### Phase 06 — Hadith Management
- Explore/collection.
- Detail.
- Search.
- Pagination if API supports.
- Bookmark.

### Phase 07 — Hijri Calendar
- Monthly calendar.
- Hijri/Gregorian date display.
- Month navigation.
- Islamic events if source supports.
- Date conversion where supported.

### Phase 08 — Offline Content Manager
- Download selection.
- Local persistence.
- Progress, cancellation, retry.
- Validation.
- Offline states.
- Delete and storage management.

### Phase 09 — Settings & Final Audit
- Settings overview.
- Theme.
- Quran typography.
- Notifications.
- Offline content settings.
- Accessibility audit.
- Performance audit.
- Regression testing.

Phases dapat dipecah menjadi sub-phases lebih kecil bila diperlukan, tetapi jangan melompati dependency dan jangan melakukan scope expansion tanpa persetujuan pengguna.

---

## 12. Antigravity Implementation Rules

Gunakan rules berikut pada setiap task coding:

```text
WAQOD IMPLEMENTATION RULES

1. Inspect the existing project before making changes.
2. Do not assume files, routes, packages, or API endpoints exist.
3. Follow this Product Blueprint as the source of truth.
4. Work only on the requested phase and scope.
5. Do not rewrite the entire project unnecessarily.
6. Preserve existing working behavior.
7. Use Flutter Material 3 and Waqod design tokens.
8. Keep Presentation, Domain, and Data layers separated.
9. Widgets must not call APIs or database directly.
10. Use Riverpod for state/dependency management.
11. Use GoRouter for app navigation.
12. Use Dio through a centralized network client.
13. Verify MyQuran API endpoint and response schema against official docs.
14. Never fabricate API data, endpoint, or offline capability.
15. Online is default; offline content requires explicit user download.
16. Handle loading, error, empty, success, and offline states.
17. Avoid unnecessary dependencies and abstractions.
18. Do not modify unrelated features.
19. Do not add future-release features without explicit request.
20. Run relevant tests, analyzer, and build checks when feasible.
21. Report limitations honestly; never claim checks passed if not run.
22. At completion, provide a concise final report:
    - Summary
    - Files changed
    - Features implemented
    - Tests/checks executed and results
    - Known limitations/blockers
    - Recommended next phase
```

---

## 13. Definition of Done

- [ ] Phase scope implemented.
- [ ] Design system consistency checked.
- [ ] Responsive behavior checked.
- [ ] Light and Dark Mode checked.
- [ ] Loading/error/empty/success states covered as applicable.
- [ ] API response mapping verified.
- [ ] No analyzer errors introduced.
- [ ] Relevant tests pass.
- [ ] Regression checks performed.
- [ ] No unapproved scope expansion.
- [ ] Final report includes changed files and actual verification results.

---

## 14. Initial Instruction to Antigravity

Copy-paste this as the first implementation task after adding this document to the project:

```text
Read and follow `WAQOD_PRODUCT_BLUEPRINT_UI_UX_FOUNDATION.md` as the product and engineering source of truth.

Start with Phase 00 — Project Initialization only.

First inspect the current repository, Flutter SDK, existing files, dependencies, and build/test state. Do not overwrite or recreate an existing project blindly.

Implement only the necessary Phase 00 foundation:
- Verify or initialize Flutter project.
- Establish the agreed folder structure without creating unnecessary empty abstractions.
- Configure only required dependencies.
- Set up environment/API configuration safely.
- Verify baseline build, analyzer, and tests where feasible.

Do not implement application feature modules yet.
Do not start Phase 01 until Phase 00 is reported complete.
Do not invent API endpoints.

At completion, provide the Phase 00 final report using the format defined in the Blueprint.
```

---

**End of Product Blueprint**
