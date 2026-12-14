import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

/// Kesalahan autentikasi dengan pesan Bahasa Indonesia yang aman
/// ditampilkan langsung kepada pengguna.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Mengubah kode error Firebase Auth menjadi pesan Bahasa Indonesia.
///
/// Fungsi ini terpisah agar dapat diuji tanpa Firebase asli.
String mapAuthErrorCode(String code) {
  switch (code) {
    case 'invalid-email':
      return 'Format email tidak valid.';
    case 'user-disabled':
      return 'Akun ini telah dinonaktifkan.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Email atau password salah.';
    case 'email-already-in-use':
      return 'Email sudah terdaftar. Silakan masuk.';
    case 'weak-password':
      return 'Password terlalu lemah, gunakan minimal 6 karakter.';
    case 'operation-not-allowed':
      return 'Metode masuk email/password belum diaktifkan di Firebase.';
    case 'network-request-failed':
      return 'Tidak ada koneksi internet. Periksa jaringanmu lalu coba lagi.';
    case 'too-many-requests':
      return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
    default:
      return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}

/// Kontrak layanan autentikasi (W7).
///
/// Halaman dan provider bergantung pada kontrak ini, bukan pada
/// Firebase secara langsung, sehingga pengujian dapat memakai
/// implementasi palsu tanpa proyek Firebase asli.
abstract class AuthService {
  /// Aliran perubahan status masuk. Mengeluarkan `null` bila belum
  /// masuk dan [AppUser] bila sudah masuk. Halaman utama di-gate
  /// oleh aliran ini.
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<AppUser> signIn({required String email, required String password});

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();
}

/// Implementasi [AuthService] memakai Firebase Authentication
/// email/password.
///
/// Membutuhkan konfigurasi proyek Firebase asli
/// (`google-services.json` / `firebase_options.dart`); lihat
/// `FIREBASE_SETUP.md`. Tanpa konfigurasi itu, aplikasi memakai
/// [UnavailableAuthService] dan login belum dapat didemokan.
class FirebaseAuthService implements AuthService {
  final FirebaseAuth? _injectedAuth;

  FirebaseAuthService([this._injectedAuth]);

  // Diakses malas (lazy) agar membuat objek ini tidak langsung gagal
  // sebelum Firebase.initializeApp() dipanggil.
  FirebaseAuth get _auth => _injectedAuth ?? FirebaseAuth.instance;

  AppUser _toAppUser(User user) {
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }

  @override
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().map(
      (user) => user == null ? null : _toAppUser(user),
    );
  }

  @override
  AppUser? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : _toAppUser(user);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _toAppUser(credential.user!);
    } on FirebaseAuthException catch (error) {
      throw AuthException(mapAuthErrorCode(error.code));
    }
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user!.updateDisplayName(name.trim());
      await credential.user!.reload();
      return _toAppUser(_auth.currentUser ?? credential.user!);
    } on FirebaseAuthException catch (error) {
      throw AuthException(mapAuthErrorCode(error.code));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

/// Dipakai bila Firebase belum terkonfigurasi pada perangkat.
///
/// Aplikasi tetap dapat dibuka sampai halaman login, tetapi masuk
/// dan daftar menjelaskan bahwa konfigurasi Firebase asli harus
/// dipasang terlebih dahulu. Ini bukan pengganti Firebase Auth.
class UnavailableAuthService implements AuthService {
  static const String message =
      'Firebase belum dikonfigurasi. Pasang google-services.json dari '
      'proyek Firebase kamu (lihat FIREBASE_SETUP.md), lalu jalankan ulang '
      'aplikasi.';

  @override
  Stream<AppUser?> authStateChanges() => Stream.value(null);

  @override
  AppUser? get currentUser => null;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    throw const AuthException(message);
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    throw const AuthException(message);
  }

  @override
  Future<void> signOut() async {}
}
