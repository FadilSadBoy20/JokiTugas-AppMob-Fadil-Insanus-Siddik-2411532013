import 'package:tugasin_2013/models/category_model.dart';
import 'package:tugasin_2013/models/joki_model.dart';
import 'package:tugasin_2013/models/service_model.dart';
import 'package:tugasin_2013/models/specialization_model.dart';
import 'package:tugasin_2013/repositories/api_repository.dart';
import 'package:tugasin_2013/services/favorite_database.dart';
import 'package:tugasin_2013/services/settings_service.dart';

/// Repository palsu untuk pengujian: data tetap, tanpa jaringan asli.
class FakeCatalogRepository implements CatalogRepository {
  @override
  Future<CatalogData> fetchCatalog() async {
    return const CatalogData(
      categories: [
        Category(
          categoryId: 'programming',
          name: 'Pemrograman',
          description: 'Layanan pemrograman.',
          icon: 'code',
        ),
        Category(
          categoryId: 'design',
          name: 'Desain',
          description: 'Layanan desain.',
          icon: 'palette',
        ),
      ],
      specializations: [
        Specialization(
          specializationId: 'flutter',
          name: 'Flutter',
          categoryId: 'programming',
          description: 'Aplikasi mobile Flutter.',
        ),
        Specialization(
          specializationId: 'figma',
          name: 'Figma',
          categoryId: 'design',
          description: 'Desain dengan Figma.',
        ),
      ],
      jokis: [
        Joki(
          jokiId: 'joki_001',
          fullName: 'Andi Developer',
          username: 'andidev',
          bio: 'Spesialis Flutter.',
          photoUrl: '',
          specializationIds: ['flutter'],
          ratingAverage: 4.9,
          ratingCount: 25,
          completedOrders: 30,
          isActive: true,
          joinedAt: '2026-01-01T00:00:00Z',
        ),
      ],
      services: [
        Service(
          serviceId: 'srv_001',
          jokiId: 'joki_001',
          title: 'Jasa Pembuatan Aplikasi Mobile',
          description: 'Aplikasi Flutter siap diuji.',
          categoryId: 'programming',
          specializationIds: ['flutter'],
          price: 50000,
          priceType: 'starting_from',
          estimatedDays: 5,
          imageUrl: '',
          ratingAverage: 4.9,
          ratingCount: 25,
          orderCount: 30,
          isActive: true,
          createdAt: '2026-01-01T00:00:00Z',
          updatedAt: '2026-01-01T00:00:00Z',
        ),
        Service(
          serviceId: 'srv_002',
          jokiId: 'joki_001',
          title: 'Jasa Desain UI/UX',
          description: 'Desain antarmuka dengan Figma.',
          categoryId: 'design',
          specializationIds: ['figma'],
          price: 40000,
          priceType: 'starting_from',
          estimatedDays: 3,
          imageUrl: '',
          ratingAverage: 4.8,
          ratingCount: 20,
          orderCount: 25,
          isActive: true,
          createdAt: '2026-01-02T00:00:00Z',
          updatedAt: '2026-01-02T00:00:00Z',
        ),
      ],
    );
  }
}

/// Penyimpanan favorit palsu di memori, menggantikan SQLite saat test.
/// Dua provider yang memakai instance yang sama meniru aplikasi yang
/// ditutup lalu dibuka lagi dengan database yang sama.
class FakeFavoriteStore implements FavoriteStore {
  final Set<String> ids = <String>{};

  @override
  Future<Set<String>> loadFavoriteIds() async => Set.of(ids);

  @override
  Future<void> addFavorite(String serviceId) async => ids.add(serviceId);

  @override
  Future<void> removeFavorite(String serviceId) async => ids.remove(serviceId);
}

/// Pengaturan palsu di memori, menggantikan shared_preferences saat test.
class FakeSettingsService extends SettingsService {
  bool gridView = false;

  @override
  Future<bool> loadGridView() async => gridView;

  @override
  Future<void> saveGridView(bool isGridView) async => gridView = isGridView;
}
