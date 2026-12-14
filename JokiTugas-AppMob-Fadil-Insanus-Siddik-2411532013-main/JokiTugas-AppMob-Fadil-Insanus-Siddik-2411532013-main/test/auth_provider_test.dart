import 'package:flutter_test/flutter_test.dart';
import 'package:tugasin_2013/providers/auth_provider.dart';
import 'package:tugasin_2013/services/auth_service.dart';

import 'fake_auth_service.dart';

void main() {
  group('mapAuthErrorCode', () {
    test('kode Firebase diterjemahkan ke Bahasa Indonesia', () {
      expect(mapAuthErrorCode('invalid-email'), 'Format email tidak valid.');
      expect(mapAuthErrorCode('wrong-password'), 'Email atau password salah.');
      expect(
        mapAuthErrorCode('email-already-in-use'),
        'Email sudah terdaftar. Silakan masuk.',
      );
      expect(
        mapAuthErrorCode('network-request-failed'),
        contains('koneksi internet'),
      );
      expect(
        mapAuthErrorCode('kode-tidak-dikenal'),
        'Terjadi kesalahan. Silakan coba lagi.',
      );
    });
  });

  group('AuthProvider dengan layanan palsu', () {
    late AuthProvider provider;

    setUp(() {
      provider = AuthProvider(FakeAuthService());
    });

    tearDown(() => provider.dispose());

    test('belum masuk pada awalnya', () async {
      await Future<void>.delayed(Duration.zero);
      expect(provider.isReady, isTrue);
      expect(provider.isSignedIn, isFalse);
      expect(provider.user, isNull);
    });

    test('masuk dengan akun yang benar', () async {
      final success = await provider.signIn(
        email: 'pengguna@email.com',
        password: 'rahasia',
      );
      expect(success, isTrue);
      expect(provider.isSignedIn, isTrue);
      expect(provider.user?.name, 'Pengguna Uji');
      expect(provider.errorMessage, isNull);
    });

    test('password salah memberi pesan yang dapat dibaca', () async {
      final success = await provider.signIn(
        email: 'pengguna@email.com',
        password: 'salah-password',
      );
      expect(success, isFalse);
      expect(provider.isSignedIn, isFalse);
      expect(provider.errorMessage, 'Email atau password salah.');
    });

    test('daftar akun baru lalu langsung masuk', () async {
      final success = await provider.register(
        name: 'Fadil Insanus Siddik',
        email: 'fadil@email.com',
        password: 'rahasia123',
      );
      expect(success, isTrue);
      expect(provider.user?.email, 'fadil@email.com');
      expect(provider.user?.name, 'Fadil Insanus Siddik');
    });

    test('daftar dengan email yang sudah dipakai ditolak', () async {
      final success = await provider.register(
        name: 'Peniru',
        email: 'pengguna@email.com',
        password: 'rahasia123',
      );
      expect(success, isFalse);
      expect(provider.errorMessage, 'Email sudah terdaftar. Silakan masuk.');
    });

    test('keluar mengembalikan status belum masuk', () async {
      await provider.signIn(email: 'pengguna@email.com', password: 'rahasia');
      expect(provider.isSignedIn, isTrue);

      await provider.signOut();
      await Future<void>.delayed(Duration.zero);
      expect(provider.isSignedIn, isFalse);
      expect(provider.user, isNull);
    });
  });

  test('tanpa konfigurasi Firebase, masuk menjelaskan penyebabnya', () async {
    final service = UnavailableAuthService();
    expect(
      () => service.signIn(email: 'a@b.com', password: 'rahasia'),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          contains('Firebase belum dikonfigurasi'),
        ),
      ),
    );
  });
}
