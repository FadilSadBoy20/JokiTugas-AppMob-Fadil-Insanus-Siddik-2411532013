import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'core/constants/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'pages/auth/auth_gate.dart';
import 'pages/auth/login_page.dart';
import 'pages/auth/register_page.dart';
import 'pages/customer/favorites_page.dart';
import 'pages/customer/home_page.dart';
import 'pages/customer/orders_page.dart';
import 'pages/customer/profile_page.dart';
import 'pages/joki/joki_dashboard_page.dart';
import 'providers/app_data_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/order_provider.dart';
import 'repositories/api_repository.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/order_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase membutuhkan konfigurasi proyek asli
  // (google-services.json / firebase_options.dart dari
  // `flutterfire configure`; lihat FIREBASE_SETUP.md). Bila belum
  // terpasang, aplikasi tetap dibuka sampai halaman login dengan
  // pesan yang jelas, bukan crash.
  AuthService authService;
  OrderService orderService;
  try {
    await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
    authService = FirebaseAuthService();
    orderService = FirestoreOrderService();
  } catch (_) {
    authService = UnavailableAuthService();
    orderService = UnavailableOrderService();
  }

  runApp(TugasinApp(authService: authService, orderService: orderService));
}

class TugasinApp extends StatelessWidget {
  /// Provider dan layanan autentikasi dapat disuntikkan dari luar,
  /// terutama untuk pengujian dengan data palsu tanpa jaringan dan
  /// tanpa proyek Firebase asli.
  final AppDataProvider? provider;
  final AuthService? authService;
  final OrderService? orderService;

  const TugasinApp({
    super.key,
    this.provider,
    this.authService,
    this.orderService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppDataProvider>(
          create: (_) =>
              provider ??
              (AppDataProvider(ApiRepository(ApiService()))..initialize()),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(authService ?? UnavailableAuthService()),
        ),
        ChangeNotifierProvider<OrderProvider>(
          create: (_) =>
              OrderProvider(orderService ?? UnavailableOrderService()),
        ),
      ],
      child: MaterialApp(
        title: 'Tugasin 2013',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        // Halaman utama di-gate oleh status masuk (W7): belum masuk
        // tampil login, sudah masuk tampil katalog.
        home: const AuthGate(),
        routes: {
          AppRoutes.login: (context) => const LoginPage(),
          AppRoutes.register: (context) => const RegisterPage(),
          AppRoutes.home: (context) => const HomePage(),
          AppRoutes.profile: (context) => const ProfilePage(),
          AppRoutes.favorites: (context) => const FavoritesPage(),
          AppRoutes.orders: (context) => const OrdersPage(),
          AppRoutes.jokiDashboard: (context) => const JokiDashboardPage(),
        },
      ),
    );
  }
}
