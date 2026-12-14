import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

/// State autentikasi bersama (W3 + W7).
///
/// Provider ini mendengarkan `authStateChanges` dari [AuthService];
/// halaman utama hanya tampil bila [user] tidak null. Tampilan
/// membaca state dengan `context.watch`, aksi memakai `context.read`.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  StreamSubscription<AppUser?>? _subscription;

  AppUser? _user;
  bool _isReady = false;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider(this._authService) {
    _subscription = _authService.authStateChanges().listen(
      (user) {
        _user = user;
        _isReady = true;
        notifyListeners();
      },
      onError: (_) {
        _user = null;
        _isReady = true;
        notifyListeners();
      },
    );
  }

  AppUser? get user => _user;
  bool get isSignedIn => _user != null;

  /// False selama status masuk awal belum diketahui (layar pemuatan).
  bool get isReady => _isReady;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> signIn({required String email, required String password}) {
    return _run(() => _authService.signIn(email: email, password: password));
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _run(
      () => _authService.register(name: name, email: email, password: password),
    );
  }

  Future<void> signOut() async {
    await _authService.signOut();
    // authStateChanges akan mengeluarkan null dan gate menampilkan
    // halaman login kembali.
  }

  Future<bool> _run(Future<AppUser> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _user = await action();
      _isReady = true;
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
