import 'dart:async';

import 'package:tugasin_2013/models/app_user.dart';
import 'package:tugasin_2013/services/auth_service.dart';

/// Layanan autentikasi palsu di memori untuk pengujian.
///
/// Tidak memakai Firebase asli: akun disimpan di map, dan perubahan
/// status masuk dikeluarkan melalui stream seperti `authStateChanges`.
class FakeAuthService implements AuthService {
  final Map<String, ({String name, String password})> _accounts = {};
  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();
  AppUser? _currentUser;

  FakeAuthService({bool signedIn = false}) {
    _accounts['pengguna@email.com'] = (
      name: 'Pengguna Uji',
      password: 'rahasia',
    );
    if (signedIn) {
      _currentUser = const AppUser(
        uid: 'uid-pengguna@email.com',
        email: 'pengguna@email.com',
        displayName: 'Pengguna Uji',
      );
    }
  }

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  AppUser? get currentUser => _currentUser;

  void _emit(AppUser? user) {
    _currentUser = user;
    _controller.add(user);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final account = _accounts[email.trim()];
    if (account == null || account.password != password) {
      throw AuthException(mapAuthErrorCode('invalid-credential'));
    }
    final user = AppUser(
      uid: 'uid-${email.trim()}',
      email: email.trim(),
      displayName: account.name,
    );
    _emit(user);
    return user;
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_accounts.containsKey(email.trim())) {
      throw AuthException(mapAuthErrorCode('email-already-in-use'));
    }
    if (password.length < 6) {
      throw AuthException(mapAuthErrorCode('weak-password'));
    }
    _accounts[email.trim()] = (name: name.trim(), password: password);
    final user = AppUser(
      uid: 'uid-${email.trim()}',
      email: email.trim(),
      displayName: name.trim(),
    );
    _emit(user);
    return user;
  }

  @override
  Future<void> signOut() async => _emit(null);
}
