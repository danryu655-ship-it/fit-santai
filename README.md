# Fit Santai — Olahraga Harian

Aplikasi olahraga di rumah tanpa alat, offline, tanpa akun. Dibangun dengan
Flutter untuk Android (package `com.danryu.fitsantai`).

Alur pertama buka: splash logo → pilih porsi **Pria/Wanita** (terkunci
permanen setelah dikonfirmasi) → pilih level → masuk menu olahraga.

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
  Menguatkan…"), langkah 1-2-3, catatan "Perhatikan", sesuaikan repetisi,
  timer istirahat 60 detik.
- **Program**: jadwal mingguan + notifikasi pengingat harian pelindung
  streak (default 06.30, opsi pengingat malam 19.00, tidak bunyi Minggu).
- **Makanan**: panduan sebelum/sesudah latihan, target protein harian
  (1,2–1,6 g/kg berat badan), sumber protein hemat, contoh menu sehari.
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
