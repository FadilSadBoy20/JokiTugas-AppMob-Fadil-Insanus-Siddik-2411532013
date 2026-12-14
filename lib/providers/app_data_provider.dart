import 'dart:async';

import 'package:flutter/foundation.dart' hide Category;

import '../models/category_model.dart';
import '../models/joki_model.dart';
import '../models/service_model.dart';
import '../models/specialization_model.dart';
import '../repositories/api_repository.dart';
import '../services/api_service.dart';
import '../services/favorite_database.dart';
import '../services/settings_service.dart';

/// Keadaan pemuatan katalog yang ditampilkan halaman utama.
enum CatalogStatus { loading, success, error }

/// State bersama Tugasin (W3).
///
/// Provider ini dipakai lebih dari satu halaman: katalog membaca daftar
/// jasa dan filter, halaman detail membaca/mengubah favorit, dan halaman
/// profil membaca jumlah favorit. Tampilan memakai `context.watch`,
/// sedangkan aksi memakai `context.read`.
///
/// Favorit disimpan permanen di SQLite dan pengaturan tampilan katalog
/// disimpan di shared_preferences (W5), sehingga keduanya tetap ada
/// setelah aplikasi ditutup.
class AppDataProvider extends ChangeNotifier {
  final CatalogRepository _repository;
  final FavoriteStore _favoriteStore;
  final SettingsService _settingsService;

  AppDataProvider(
    this._repository, {
    FavoriteStore? favoriteStore,
    SettingsService? settingsService,
  }) : _favoriteStore = favoriteStore ?? FavoriteDatabase(),
       _settingsService = settingsService ?? SettingsService();

  CatalogStatus _status = CatalogStatus.loading;
  String? _errorMessage;

  List<Category> _categories = const [];
  List<Specialization> _specializations = const [];
  List<Joki> _jokis = const [];
  List<Service> _services = const [];

  String _searchQuery = '';
  String? _selectedCategoryId;
  String? _selectedSpecializationId;
  final Set<String> _favoriteServiceIds = <String>{};
  bool _isGridView = false;

  Timer? _searchDebounce;

  CatalogStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == CatalogStatus.loading;

  List<Category> get categories =>
      _categories.where((category) => category.isActive).toList();

  /// Spesialisasi yang relevan dengan kategori terpilih.
  /// Bila belum ada kategori terpilih, semua spesialisasi ditampilkan.
  List<Specialization> get visibleSpecializations {
    return _specializations.where((specialization) {
      if (!specialization.isActive) return false;
      return _selectedCategoryId == null ||
          specialization.categoryId == _selectedCategoryId;
    }).toList();
  }

  String? get selectedCategoryId => _selectedCategoryId;
  String? get selectedSpecializationId => _selectedSpecializationId;

  /// Jasa aktif yang lolos pencarian, filter kategori, dan filter
  /// spesialisasi. Inilah daftar yang ditampilkan katalog.
  List<Service> get filteredServices {
    final query = _searchQuery.trim().toLowerCase();
    return _services.where((service) {
      if (!service.isActive) return false;
      if (_selectedCategoryId != null &&
          service.categoryId != _selectedCategoryId) {
        return false;
      }
      if (_selectedSpecializationId != null &&
          !service.specializationIds.contains(_selectedSpecializationId)) {
        return false;
      }
      if (query.isNotEmpty &&
          !service.title.toLowerCase().contains(query) &&
          !service.description.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();
  }

  Set<String> get favoriteServiceIds => Set.unmodifiable(_favoriteServiceIds);
  int get favoriteCount => _favoriteServiceIds.length;

  List<Service> get favoriteServices {
    return _services
        .where((service) => _favoriteServiceIds.contains(service.serviceId))
        .toList();
  }

  bool isFavorite(String serviceId) => _favoriteServiceIds.contains(serviceId);

  /// Tampilan katalog: true untuk grid, false untuk list.
  bool get isGridView => _isGridView;

  String categoryName(String categoryId) {
    for (final category in _categories) {
      if (category.categoryId == categoryId) return category.name;
    }
    return 'Lainnya';
  }

  Joki? jokiById(String jokiId) {
    for (final joki in _jokis) {
      if (joki.jokiId == jokiId) return joki;
    }
    return null;
  }

  /// Seluruh penjoki aktif dari katalog.
  List<Joki> get jokis => _jokis.where((joki) => joki.isActive).toList();

  /// Jasa aktif milik satu penjoki, untuk halaman profil penjoki
  /// dan bagian "jasa lain" pada halaman detail (tahap 10).
  List<Service> servicesByJoki(String jokiId) {
    return _services
        .where((service) => service.isActive && service.jokiId == jokiId)
        .toList();
  }

  /// Mengubah daftar id spesialisasi menjadi objek spesialisasinya,
  /// misalnya untuk chip pada detail jasa dan profil penjoki.
  List<Specialization> specializationsOf(List<String> specializationIds) {
    return _specializations
        .where(
          (specialization) =>
              specializationIds.contains(specialization.specializationId),
        )
        .toList();
  }

  /// Persiapan saat aplikasi dibuka: baca pengaturan dan favorit dari
  /// penyimpanan lokal, lalu muat katalog dari API.
  Future<void> initialize() async {
    _isGridView = await _settingsService.loadGridView();
    _favoriteServiceIds
      ..clear()
      ..addAll(await _favoriteStore.loadFavoriteIds());
    notifyListeners();
    await loadCatalog();
  }

  /// Mengubah tampilan katalog dan menyimpannya ke shared_preferences
  /// agar pilihan yang sama tampil saat aplikasi dibuka lagi.
  Future<void> setGridView(bool isGridView) async {
    _isGridView = isGridView;
    notifyListeners();
    await _settingsService.saveGridView(isGridView);
  }

  /// Memuat katalog dari API. Dipakai saat aplikasi dibuka, saat tombol
  /// "Coba lagi" ditekan, dan saat pull-to-refresh.
  Future<void> loadCatalog() async {
    _status = CatalogStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _repository.fetchCatalog();
      _categories = data.categories;
      _specializations = data.specializations;
      _jokis = data.jokis;
      _services = data.services;
      _status = CatalogStatus.success;
    } on ApiException catch (error) {
      _status = CatalogStatus.error;
      _errorMessage = error.message;
    } catch (_) {
      _status = CatalogStatus.error;
      _errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';
    }
    notifyListeners();
  }

  /// Pencarian diberi jeda 300 milidetik (debounce) agar filter tidak
  /// dijalankan pada setiap ketikan.
  void setSearchQuery(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      _searchQuery = value;
      notifyListeners();
    });
  }

  void selectCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    // Spesialisasi lama mungkin tidak termasuk kategori baru.
    if (_selectedSpecializationId != null &&
        !visibleSpecializations.any(
          (item) => item.specializationId == _selectedSpecializationId,
        )) {
      _selectedSpecializationId = null;
    }
    notifyListeners();
  }

  void selectSpecialization(String? specializationId) {
    _selectedSpecializationId = specializationId;
    notifyListeners();
  }

  /// Menambah atau menghapus favorit.
  ///
  /// Database diubah lebih dulu, baru state di memori, agar tampilan
  /// tidak pernah menunjukkan favorit yang gagal tersimpan.
  Future<void> toggleFavorite(String serviceId) async {
    if (_favoriteServiceIds.contains(serviceId)) {
      await _favoriteStore.removeFavorite(serviceId);
      _favoriteServiceIds.remove(serviceId);
    } else {
      await _favoriteStore.addFavorite(serviceId);
      _favoriteServiceIds.add(serviceId);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }
}
