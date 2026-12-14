
import 'package:flutter/material.dart';

import 'core/constants/app_routes.dart';
import 'core/theme/app_theme.dart';

import 'pages/auth/login_page.dart';
import 'pages/auth/register_page.dart';
import 'pages/customer/home_page.dart';
import 'pages/customer/profile_page.dart';
import 'pages/joki/joki_dashboard_page.dart';

void main() {
  runApp(const TugasinApp());
}

class TugasinApp extends StatelessWidget {
  const TugasinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tugasin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,

      initialRoute: AppRoutes.home,

      routes: {
        AppRoutes.login: (context) => const LoginPage(),
        AppRoutes.register: (context) => const RegisterPage(),
        AppRoutes.home: (context) => const HomePage(),
        AppRoutes.profile: (context) => const ProfilePage(),
        AppRoutes.jokiDashboard: (context) =>
            const JokiDashboardPage(),
      },
    );
  }
}