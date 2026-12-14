import 'package:flutter_test/flutter_test.dart';
import 'package:tugasin_2013/main.dart';
import 'package:tugasin_2013/providers/app_data_provider.dart';

import 'fake_auth_service.dart';
import 'fake_catalog_repository.dart';
import 'fake_order_service.dart';

Future<AppDataProvider> _pumpApp(WidgetTester tester) async {
  final provider = AppDataProvider(
    FakeCatalogRepository(),
    favoriteStore: FakeFavoriteStore(),
    settingsService: FakeSettingsService(),
  );
  await provider.initialize();
  await tester.pumpWidget(
    TugasinApp(
      provider: provider,
      authService: FakeAuthService(signedIn: true),
      orderService: FakeOrderService(),
    ),
  );
  await tester.pumpAndSettle();
  return provider;
}

void main() {
  testWidgets('belum masuk menampilkan halaman login', (tester) async {
    final provider = AppDataProvider(
      FakeCatalogRepository(),
      favoriteStore: FakeFavoriteStore(),
      settingsService: FakeSettingsService(),
    );
    await provider.initialize();
    await tester.pumpWidget(
      TugasinApp(
        provider: provider,
        authService: FakeAuthService(),
        orderService: FakeOrderService(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang di Tugasin!'), findsOneWidget);
    expect(find.text('Rekomendasi Jasa'), findsNothing);
  });

  testWidgets('menekan nama penjoki membuka profil penjoki', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Andi Developer').first);
    // Kartu juga menerima ketuk dua kali, jadi ketukan tunggal
    // menunggu batas waktu gesture tersebut.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Profil Penjoki'), findsOneWidget);
    expect(find.text('@andidev'), findsOneWidget);
    expect(find.text('Spesialis Flutter.'), findsOneWidget);
    expect(find.text('Jasa dari Penjoki Ini'), findsOneWidget);
    // Kedua jasa milik penjoki tampil di profilnya.
    expect(find.text('Jasa Pembuatan Aplikasi Mobile'), findsOneWidget);
    expect(find.text('Jasa Desain UI/UX'), findsOneWidget);
  });

  testWidgets('detail jasa menampilkan tombol profil penjoki dan ulasan', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Jasa Pembuatan Aplikasi Mobile'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Detail Jasa'), findsOneWidget);
    expect(find.text('Lihat Profil Penjoki'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Ulasan Pelanggan'), 200);
    expect(find.text('Ulasan Pelanggan'), findsOneWidget);
    expect(find.text('Belum ada ulasan untuk jasa ini.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Pesan Jasa'), 200);
    expect(find.text('Pesan Jasa'), findsOneWidget);
  });

  testWidgets('favorit tampil di halaman Jasa Favorit', (tester) async {
    final provider = await _pumpApp(tester);
    await provider.toggleFavorite('srv_001');
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('1 jasa tersimpan'), findsOneWidget);

    await tester.tap(find.text('Jasa Favorit'));
    await tester.pumpAndSettle();

    expect(find.text('Jasa Pembuatan Aplikasi Mobile'), findsOneWidget);
    expect(find.text('Jasa Desain UI/UX'), findsNothing);
  });

  testWidgets('halaman pesanan kosong memberi petunjuk', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byTooltip('Pesanan Saya'));
    await tester.pumpAndSettle();

    expect(find.text('Pesanan Saya'), findsOneWidget);
    expect(find.text('Belum ada pesanan'), findsOneWidget);
  });
}
