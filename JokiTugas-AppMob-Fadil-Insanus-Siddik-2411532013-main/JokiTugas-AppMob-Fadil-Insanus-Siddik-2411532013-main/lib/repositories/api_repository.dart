import '../core/constants/api_constants.dart';
import '../models/category_model.dart';
import '../models/joki_model.dart';
import '../models/service_model.dart';
import '../models/specialization_model.dart';
import '../services/api_service.dart';

/// Seluruh data katalog yang dibutuhkan halaman utama.
class CatalogData {
  final List<Category> categories;
  final List<Specialization> specializations;
  final List<Joki> jokis;
  final List<Service> services;

  const CatalogData({
    required this.categories,
    required this.specializations,
    required this.jokis,
    required this.services,
  });
}

/// Kontrak sumber data katalog.
///
/// Provider bergantung pada kontrak ini, bukan pada HTTP secara langsung,
/// sehingga pengujian dapat memakai repository palsu tanpa jaringan asli.
abstract class CatalogRepository {
  Future<CatalogData> fetchCatalog();
}

/// Implementasi [CatalogRepository] yang membaca empat endpoint JSON
/// Tugasin di GitHub: kategori, spesialisasi, joki, dan jasa.
class ApiRepository implements CatalogRepository {
  final ApiService _apiService;

  ApiRepository(this._apiService);

  @override
  Future<CatalogData> fetchCatalog() async {
    // Keempat endpoint diambil bersamaan agar katalog lebih cepat tampil
    // dibanding menunggu satu per satu.
    final results = await Future.wait([
      _apiService.getJsonList(ApiConstants.categories),
      _apiService.getJsonList(ApiConstants.specializations),
      _apiService.getJsonList(ApiConstants.jokis),
      _apiService.getJsonList(ApiConstants.services),
    ]);

    return CatalogData(
      categories: results[0].map(Category.fromJson).toList(),
      specializations: results[1].map(Specialization.fromJson).toList(),
      jokis: results[2].map(Joki.fromJson).toList(),
      services: results[3].map(Service.fromJson).toList(),
    );
  }
}
