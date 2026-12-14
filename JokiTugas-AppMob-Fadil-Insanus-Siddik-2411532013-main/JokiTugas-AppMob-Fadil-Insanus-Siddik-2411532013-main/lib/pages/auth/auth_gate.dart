import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../customer/home_page.dart';
import 'login_page.dart';

/// Gerbang autentikasi (W7).
///
/// Halaman utama hanya dapat diakses setelah masuk. Selama status
/// masuk awal belum diketahui ditampilkan layar pemuatan; bila belum
/// masuk ditampilkan halaman login; bila sudah masuk ditampilkan
/// katalog. Perpindahan terjadi otomatis mengikuti
/// `authStateChanges`, termasuk setelah logout.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!auth.isSignedIn) {
      return const LoginPage();
    }
    return const HomePage();
  }
}
