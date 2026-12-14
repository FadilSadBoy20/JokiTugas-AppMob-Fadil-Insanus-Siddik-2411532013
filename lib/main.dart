
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'pages/customer/home_page.dart';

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
      home: const HomePage(),
    );
  }
}
