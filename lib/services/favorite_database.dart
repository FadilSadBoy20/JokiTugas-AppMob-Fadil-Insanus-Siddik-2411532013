import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

/// Kontrak penyimpanan favorit.
///
/// Provider bergantung pada kontrak ini agar pengujian dapat memakai
/// penyimpanan palsu di memori, tanpa database asli.
abstract class FavoriteStore {
  Future<Set<String>> loadFavoriteIds();
  Future<void> addFavorite(String serviceId);
  Future<void> removeFavorite(String serviceId);
}

/// Penyimpanan favorit dengan SQLite melalui sqflite (W5).
///
/// Skema database `tugasin.db` versi 1:
///
/// Tabel `favorite_services`
/// - `service_id` TEXT PRIMARY KEY — id jasa dari API, sekaligus kunci
///   agar jasa yang sama tidak tersimpan dua kali.
/// - `saved_at`   TEXT NOT NULL — waktu favorit disimpan (ISO 8601).
///
/// Detail jasa tidak disalin ke database; katalog tetap mengambilnya dari
/// API, sedangkan database hanya mengingat jasa mana yang difavoritkan.
/// Karena tersimpan di berkas database perangkat, favorit tetap ada
/// setelah aplikasi ditutup dan dibuka lagi.
class FavoriteDatabase implements FavoriteStore {
  static const String _databaseName = 'tugasin.db';
  static const String _tableName = 'favorite_services';
  static const int _databaseVersion = 1;

  Database? _database;

  Future<Database> get _db async {
    _database ??= await openDatabase(
      path.join(await getDatabasesPath(), _databaseName),
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            service_id TEXT PRIMARY KEY,
            saved_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }

  @override
  Future<Set<String>> loadFavoriteIds() async {
    final db = await _db;
    final rows = await db.query(_tableName, columns: ['service_id']);
    return rows.map((row) => row['service_id'] as String).toSet();
  }

  @override
  Future<void> addFavorite(String serviceId) async {
    final db = await _db;
    await db.insert(
      _tableName,
      {'service_id': serviceId, 'saved_at': DateTime.now().toIso8601String()},
      // Menekan hati dua kali tidak boleh membuat baris ganda.
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> removeFavorite(String serviceId) async {
    final db = await _db;
    await db.delete(
      _tableName,
      where: 'service_id = ?',
      whereArgs: [serviceId],
    );
  }
}
