import 'package:flutter_test/flutter_test.dart';
import 'package:tugasin_2013/main.dart';
import 'package:tugasin_2013/providers/app_data_provider.dart';

import 'fake_catalog_repository.dart';

void main() {
  testWidgets('katalog menampilkan jasa dari provider', (
    WidgetTester tester,
  ) async {
    final provider = AppDataProvider(FakeCatalogRepository());
    await provider.loadCatalog();

    await tester.pumpWidget(TugasinApp(provider: provider));
    await tester.pump();

    expect(find.text('Rekomendasi Jasa'), findsOneWidget);
    expect(find.text('Jasa Pembuatan Aplikasi Mobile'), findsOneWidget);
    expect(find.text('Jasa Desain UI/UX'), findsOneWidget);
  });
}
