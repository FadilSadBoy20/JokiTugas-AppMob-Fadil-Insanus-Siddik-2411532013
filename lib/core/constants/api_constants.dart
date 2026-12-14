/// Alamat data katalog Tugasin yang di-host sebagai file JSON di GitHub.
///
/// File JSON berada di folder `tugasin-api/` pada repository yang sama
/// dengan project ini, lalu dibaca aplikasi melalui
/// raw.githubusercontent.com. Karena itu, perubahan data katalog cukup
/// dilakukan dengan mengubah file JSON lalu push ke branch `main`.
class ApiConstants {
  ApiConstants._();

  static const String _baseUrl =
      'https://raw.githubusercontent.com/FadilSadBoy20/'
      'JokiTugas-AppMob-Fadil-Insanus-Siddik-2411532013/main/tugasin-api';

  static Uri get categories => Uri.parse('$_baseUrl/categories.json');

  static Uri get specializations => Uri.parse('$_baseUrl/specializations.json');

  static Uri get jokis => Uri.parse('$_baseUrl/sample-joki.json');

  static Uri get services => Uri.parse('$_baseUrl/sample-services.json');
}
