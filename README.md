<p align="center">
  <img src="assets/logo.png" alt="Logo Fit Santai" width="180">
</p>

<h1 align="center">Fit Santai — Olahraga Harian</h1>

<p align="center">
  <b>Olahraga di rumah, tanpa alat.</b><br>
  Porsi Pria &amp; Wanita dibedakan, level bergembok streak harian,
  panduan makanan pendukung latihan — offline, tanpa akun.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-Android-02569B?logo=flutter&logoColor=white" alt="Flutter Android">
  <img src="https://img.shields.io/badge/offline-tanpa%20akun-2F5D3A" alt="Offline tanpa akun">
  <img src="https://img.shields.io/badge/streak-90%20%2F%20270%20hari-C7502B" alt="Streak 90/270 hari">
</p>

Aplikasi olahraga di rumah tanpa alat, offline, tanpa akun. Dibangun dengan
Flutter untuk Android (package `com.danryu.fitsantai`).

Alur pertama buka: splash logo → pilih porsi **Pria/Wanita** (terkunci
permanen setelah dikonfirmasi) → pilih level → masuk menu olahraga.

## Screenshot

| Splash logo | Pilih porsi Pria/Wanita | Pilih level bergembok |
|:---:|:---:|:---:|
| <img src="docs/screenshots/splash.png" width="220" alt="Splash screen logo Fit Santai"> | <img src="docs/screenshots/pilih-porsi.png" width="220" alt="Pilih porsi Pria atau Wanita"> | <img src="docs/screenshots/pilih-level.png" width="220" alt="Pilih level Newbie, Novice dan Advance bergembok"> |
| **Beranda + kartu streak** | **Detail gerakan + manfaat** | **Tab Makanan** |
| <img src="docs/screenshots/beranda.png" width="220" alt="Beranda dengan kartu streak dan daftar gerakan"> | <img src="docs/screenshots/detail-gerakan.png" width="220" alt="Detail gerakan dengan manfaat dan langkah"> | <img src="docs/screenshots/makanan.png" width="220" alt="Tab Makanan pendukung latihan"> |
| **Tab Diet khusus Wanita** | | |
| <img src="docs/screenshots/diet.png" width="220" alt="Tab Diet Wanita dengan menu 7 hari"> | | |

## Fitur

- **6 program**: porsi Pria (fokus dada, bahu, trisep, punggung) dan Wanita
  (fokus kaki, pinggul, core), masing-masing 3 level — Newbie (3x/minggu),
  Novice (4x/minggu), Advance (5x/minggu, Senin–Sabtu).
- **Gembok level streak harian**: 90 hari beruntun tanpa bolong membuka
  Novice, 180 hari berikutnya (270 total) membuka Advance. Hari latihan
  dihitung dari sesi selesai, hari libur dari check-in gerakan ringan.
  Bolong sehari mereset streak tahap yang berjalan; level yang sudah
  terbuka tidak terkunci lagi. **Minggu libur wajib** untuk semua level —
  streak aman tanpa check-in.
- **Beranda**: latihan hari ini dengan gambar peraga, centang gerakan,
  progress, kartu streak.
- **Detail gerakan**: gambar peraga statis, manfaat ("Bagus untuk… /
  Menguatkan…"), tips pelatih, langkah 1-2-3, catatan "Perhatikan",
  sesuaikan repetisi, timer istirahat 60 detik.
- **Program**: jadwal mingguan + notifikasi pengingat harian pelindung
  streak (default 06.30, opsi pengingat malam 19.00, tidak bunyi Minggu).
- **Makanan** (porsi Pria): panduan sebelum/sesudah latihan, target protein
  harian (1,2–1,6 g/kg berat badan), sumber protein hemat, contoh menu
  sehari.
- **Diet** (khusus porsi Wanita, menggantikan tab Makanan): pilihan tujuan
  (turun/jaga/bentuk badan), menu 7 hari makanan Indonesia terjangkau
  dengan perkiraan kkal + protein, checklist makan + air 8 gelas harian,
  daftar belanja mingguan, dan self-care peregangan (morning stretch,
  postur tegak, relaksasi leher-bahu, sebelum tidur). Tanpa diet ekstrem
  dan tanpa klaim medis.
- **Progres**: streak, total sesi, grafik 7 hari, catatan berat badan.
- Semua data lokal di HP (shared_preferences), tanpa server.

## Build

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Release signing memakai `android/key.properties` yang menunjuk ke keystore
lokal pengembang. File itu **tidak ada di repo** (masuk `.gitignore`, sama
seperti keystore, file password, `build/`, dan `*.apk`). Tanpa
`key.properties`, build release tidak bisa ditandatangani dengan kunci
rilis — buat keystore sendiri dan `android/key.properties` berisi
`storePassword`, `keyPassword`, `keyAlias`, `storeFile` untuk build lokal.
