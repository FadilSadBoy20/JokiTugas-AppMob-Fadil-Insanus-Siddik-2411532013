import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Kesalahan yang dilempar [ApiService] dengan pesan yang aman
/// ditampilkan kepada pengguna.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Lapisan HTTP Tugasin.
///
/// Widget tidak memanggil `http.get` secara langsung. Semua permintaan
/// jaringan melewati service ini agar timeout, pemeriksaan statusCode,
/// dan penanganan error berada di satu tempat dan mudah diuji dengan
/// client palsu (fake/mock).
class ApiService {
  final http.Client _client;
  final Duration timeout;

  ApiService({http.Client? client, this.timeout = const Duration(seconds: 10)})
    : _client = client ?? http.Client();

  /// Mengambil satu endpoint JSON yang isinya berupa daftar (array).
  ///
  /// Melempar [ApiException] bila koneksi gagal, waktu habis, statusCode
  /// bukan 2xx, atau isi respons bukan daftar JSON yang valid.
  Future<List<Map<String, dynamic>>> getJsonList(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw const ApiException(
        'Koneksi terlalu lama. Periksa internet lalu coba lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa internet lalu coba lagi.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        'Server menjawab dengan status ${response.statusCode}. '
        'Silakan coba lagi.',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException('Data dari server tidak dapat dibaca.');
    }

    if (decoded is! List) {
      throw const ApiException('Format data dari server tidak sesuai.');
    }

    return decoded.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  void close() => _client.close();
}
