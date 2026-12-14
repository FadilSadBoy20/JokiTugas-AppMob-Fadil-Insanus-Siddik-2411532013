import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'pages/auth/login_page.dart';
import 'pages/auth/register_page.dart';
import 'pages/customer/favorites_page.dart';
import 'pages/customer/home_page.dart';
import 'pages/customer/profile_page.dart';
import 'pages/joki/joki_dashboard_page.dart';
import 'providers/app_data_provider.dart';
import 'repositories/api_repository.dart';
import 'services/api_service.dart';

void main() {
  runApp(const TugasinApp());
}

class TugasinApp extends StatelessWidget {
  /// Provider dapat disuntikkan dari luar, terutama untuk pengujian
  /// dengan repository palsu tanpa jaringan asli.
  final AppDataProvider? provider;

  const TugasinApp({super.key, this.provider});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppDataProvider>(
      create: (_) =>
          provider ??
          (AppDataProvider(ApiRepository(ApiService()))..initialize()),
      child: MaterialApp(
        title: 'Tugasin 2013',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.home,
        routes: {
          AppRoutes.login: (context) => const LoginPage(),
          AppRoutes.register: (context) => const RegisterPage(),
          AppRoutes.home: (context) => const HomePage(),
          AppRoutes.profile: (context) => const ProfilePage(),
          AppRoutes.favorites: (context) => const FavoritesPage(),
          AppRoutes.jokiDashboard: (context) => const JokiDashboardPage(),
        },
      ),
    );
  }
}
