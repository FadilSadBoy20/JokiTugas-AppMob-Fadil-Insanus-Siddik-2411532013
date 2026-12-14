import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan aplikasi yang disimpan dengan shared_preferences (W5).
///
/// shared_preferences cocok untuk data kecil berbentuk kunci-nilai,
/// sedangkan data yang berbentuk daftar/tabel seperti favorit disimpan
/// di SQLite. Kunci yang dipakai:
/// - `catalog_is_grid_view` (bool): katalog tampil sebagai grid atau list.
class SettingsService {
  static const String gridViewKey = 'catalog_is_grid_view';

  Future<bool> loadGridView() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(gridViewKey) ?? false;
  }

  Future<void> saveGridView(bool isGridView) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(gridViewKey, isGridView);
  }
}
