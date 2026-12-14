# Konfigurasi Firebase Tugasin (wajib sebelum demo)

Kode autentikasi (tahap 11) dan pesanan/ulasan Firestore (tahap 12)
sudah siap, tetapi **belum bisa didemokan** sebelum konfigurasi proyek
Firebase asli milik sendiri dipasang. Konfigurasi tidak dibuat-buat di
repository ini.

## Langkah yang harus dilakukan pemilik proyek

1. Buka [Firebase Console](https://console.firebase.google.com), buat
   proyek baru (paket Spark/gratis cukup), misalnya `tugasin-2013`.
2. Aktifkan **Authentication → Sign-in method → Email/Password**.
3. Buat **Cloud Firestore** (mode production), lalu atur rules agar
   pengguna hanya dapat membaca/menulis datanya sendiri, contoh:

   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /orders/{orderId} {
         allow read, update, delete: if request.auth != null
           && request.auth.uid == resource.data.customerId;
         allow create: if request.auth != null
           && request.auth.uid == request.resource.data.customerId;
       }
       match /reviews/{reviewId} {
         allow read: if request.auth != null;
         allow create: if request.auth != null
           && request.auth.uid == request.resource.data.customerId;
         allow update, delete: if request.auth != null
           && request.auth.uid == resource.data.customerId;
       }
     }
   }
   ```

4. Daftarkan aplikasi Android dengan package name
   `dev.appmob.fadil.tugasin_2013`, lalu unduh `google-services.json`
   dan letakkan di `android/app/google-services.json`.
   Cara yang lebih mudah: jalankan FlutterFire CLI dari folder proyek:

   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   Perintah itu membuat `lib/firebase_options.dart`,
   `android/app/google-services.json`, dan menambahkan plugin
   google-services ke Gradle secara otomatis.
5. Bila memakai `flutterfire configure`, ubah satu baris di
   `lib/main.dart`:

   ```dart
   await Firebase.initializeApp(
     options: DefaultFirebaseOptions.currentPlatform,
   );
   ```

   dan tambahkan `import 'firebase_options.dart';` di atasnya.
   Bila hanya memakai `google-services.json` di Android, baris
   `Firebase.initializeApp()` yang ada sudah cukup.
6. Jalankan ulang aplikasi, daftar akun baru, lalu masuk. Halaman
   katalog hanya tampil setelah masuk; tombol Keluar di profil
   mengembalikan ke halaman login.

## Catatan keamanan

- `google-services.json` dan `firebase_options.dart` adalah
  konfigurasi klien, bukan kunci rahasia, dan memang lazim ikut
  ter-commit. Yang tidak boleh ter-commit adalah keystore
  (`.jks`/`.keystore`) dan `key.properties`.
- Jangan pernah menaruh password akun demo di kode atau laporan.
