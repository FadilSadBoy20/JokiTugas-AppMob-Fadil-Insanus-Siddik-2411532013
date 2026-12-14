import 'package:flutter_test/flutter_test.dart';
import 'package:tugasin_2013/providers/app_data_provider.dart';

import 'fake_catalog_repository.dart';

void main() {
  group('AppDataProvider', () {
    late AppDataProvider provider;

    late FakeFavoriteStore favoriteStore;
    late FakeSettingsService settingsService;

    setUp(() async {
      favoriteStore = FakeFavoriteStore();
      settingsService = FakeSettingsService();
      provider = AppDataProvider(
        FakeCatalogRepository(),
        favoriteStore: favoriteStore,
        settingsService: settingsService,
      );
      await provider.initialize();
    });

    tearDown(() => provider.dispose());

    test('katalog berhasil dimuat dari repository', () {
      expect(provider.status, CatalogStatus.success);
      expect(provider.filteredServices, hasLength(2));
      expect(provider.categoryName('programming'), 'Pemrograman');
      expect(provider.jokiById('joki_001')?.fullName, 'Andi Developer');
    });

    test('filter kategori dan spesialisasi mempersempit katalog', () {
      provider.selectCategory('programming');
      expect(provider.filteredServices, hasLength(1));
      expect(provider.filteredServices.first.serviceId, 'srv_001');

      provider.selectSpecialization('flutter');
      expect(provider.filteredServices, hasLength(1));

      provider.selectCategory('design');
      // Spesialisasi Flutter tidak termasuk kategori Desain,
      // sehingga pilihan spesialisasi harus dibersihkan otomatis.
      expect(provider.selectedSpecializationId, isNull);
      expect(provider.filteredServices.first.serviceId, 'srv_002');
    });

    test('favorit dapat ditambah dan dihapus', () async {
      expect(provider.isFavorite('srv_001'), isFalse);

      await provider.toggleFavorite('srv_001');
      expect(provider.isFavorite('srv_001'), isTrue);
      expect(provider.favoriteCount, 1);
      expect(
        provider.favoriteServices.first.title,
        'Jasa Pembuatan Aplikasi Mobile',
      );

      await provider.toggleFavorite('srv_001');
      expect(provider.isFavorite('srv_001'), isFalse);
      expect(provider.favoriteCount, 0);
    });

    test(
      'favorit dan tampilan grid tetap ada setelah aplikasi dibuka lagi',
      () async {
        await provider.toggleFavorite('srv_002');
        await provider.setGridView(true);

        // Provider baru dengan penyimpanan yang sama meniru aplikasi
        // yang ditutup lalu dibuka lagi.
        final reopened = AppDataProvider(
          FakeCatalogRepository(),
          favoriteStore: favoriteStore,
          settingsService: settingsService,
        );
        await reopened.initialize();

        expect(reopened.isFavorite('srv_002'), isTrue);
        expect(reopened.favoriteCount, 1);
        expect(reopened.isGridView, isTrue);
        reopened.dispose();
      },
    );
  });
}
