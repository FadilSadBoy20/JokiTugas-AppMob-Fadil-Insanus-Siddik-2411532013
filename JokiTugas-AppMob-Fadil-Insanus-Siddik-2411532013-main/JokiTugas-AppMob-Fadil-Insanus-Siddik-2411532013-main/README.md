# Tugasin 2013

Aplikasi Flutter marketplace jasa pengerjaan tugas akademik:
katalog jasa dari API JSON, profil penjoki, favorit tersimpan lokal,
pesanan dan ulasan, serta masuk/daftar dengan Firebase Authentication.

- Nama project: `tugasin_2013`
- applicationId: `dev.appmob.fadil.tugasin_2013`
- Nama aplikasi di perangkat: **Tugasin 2013**
- Versi: 1.1.0+2

## Fitur utama

| Wajib | Implementasi |
| --- | --- |
| W1 Navigasi | Login, katalog, detail jasa, profil penjoki, favorit, pesanan, profil; data dikirim lewat constructor |
| W2 List/Grid | Katalog ListView/GridView builder, gambar jaringan dengan loading/error, logo aset lokal, font Poppins |
| W3 Provider | `AppDataProvider`, `AuthProvider`, `OrderProvider` (ChangeNotifier); `context.watch` untuk tampilan, `context.read` untuk aksi |
| W4 REST API | Empat endpoint JSON di `tugasin-api/` dibaca dari GitHub raw; model `fromJson`, service terpisah, cek statusCode, timeout, keadaan loading/data/kosong/error+coba lagi |
| W5 Penyimpanan lokal | Favorit di SQLite (`tugasin.db`), pilihan list/grid di shared_preferences (`catalog_is_grid_view`) |
| W6 Animasi & gesture | Hero gambar jasa, AnimatedSwitcher ikon favorit dan list/grid; swipe hapus favorit, ketuk dua kali favorit, tekan lama pratinjau |
| W7 Firebase Auth | Daftar/masuk/keluar email-password, pesan error Bahasa Indonesia, halaman utama di-gate `authStateChanges` |
| W8 Pengujian | Unit dan widget test dengan fake/mock tanpa jaringan/Firebase asli |
| W9 APK release | Signing release membaca `android/key.properties` bila ada; izin INTERNET di manifest utama |
| W10 Identitas | Project, applicationId, dan label aplikasi memuat NIM 2013 |

Pesanan dan ulasan disimpan di Cloud Firestore (koleksi `orders` dan
`reviews`).

## Menjalankan aplikasi

```
flutter pub get
flutter run
```

Katalog membaca JSON dari branch `main` repository ini, jadi katalog
baru tampil setelah file `tugasin-api/*.json` ter-push.

## Konfigurasi Firebase (wajib sebelum demo login/pesanan)

Kode autentikasi dan Firestore sudah siap, tetapi konfigurasi proyek
Firebase asli harus dipasang pemilik proyek. Ikuti langkah lengkap di
[FIREBASE_SETUP.md](FIREBASE_SETUP.md). Tanpa konfigurasi itu aplikasi
tetap terbuka sampai halaman login dengan pesan penjelasan, dan login
serta pesanan belum dapat didemokan.

## Pengujian

```
flutter analyze
flutter test
```

## Build APK release

1. Buat keystore sendiri (sekali saja, simpan baik-baik dan jangan
   masukkan ke Git):

   ```
   keytool -genkey -v -keystore tugasin-upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Buat file `android/key.properties` (sudah masuk `.gitignore`):

   ```
   storePassword=<password keystore>
   keyPassword=<password kunci>
   keyAlias=upload
   storeFile=<path ke tugasin-upload-keystore.jks>
   ```

3. Build:

   ```
   flutter build apk --release
   ```

   Hasilnya di `build/app/outputs/flutter-apk/app-release.apk`.
   Tanpa `key.properties`, build release memakai kunci debug dan
   belum memenuhi syarat APK bertanda tangan sendiri.

## Penggunaan AI

Pengembangan aplikasi ini dibantu AI (Muse) untuk penulisan dan
peninjauan kode, pengujian, dan dokumentasi, sesuai ketentuan tugas
bahwa penggunaan AI dicatat. Seluruh kode tetap harus dapat dijelaskan
oleh pengembang saat ujian lisan.
