import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import '../../core/constants/app_routes.dart';
import '../../providers/app_data_provider.dart';
import '../../providers/auth_provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Halaman profil membaca state bersama yang sama dengan katalog,
    // sehingga jumlah favorit selalu mengikuti perubahan di katalog.
    final favoriteCount = context.watch<AppDataProvider>().favoriteCount;
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 48,
                child: Icon(Icons.person, size: 48),
              ),

              const SizedBox(height: 16),

              Text(
                user?.name ?? 'Nama Pengguna',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 6),

              Text(user?.email ?? 'pengguna@email.com'),

              const SizedBox(height: 24),

              const ListTile(
                leading: Icon(Icons.person_outline),
                title: Text('Informasi Akun'),
                trailing: Icon(Icons.chevron_right),
              ),

              ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Pesanan Saya'),
                subtitle: const Text('Riwayat dan status pesanan jasa'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, AppRoutes.orders),
              ),

              ListTile(
                leading: const Icon(Icons.favorite_outline),
                title: const Text('Jasa Favorit'),
                subtitle: Text('$favoriteCount jasa tersimpan'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, AppRoutes.favorites),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Kembali ke Beranda'),
                ),
              ),

              const SizedBox(height: 12),

              TextButton.icon(
                onPressed: () async {
                  // Logout Firebase; gerbang autentikasi otomatis
                  // menampilkan halaman login kembali.
                  await context.read<AuthProvider>().signOut();
                  if (context.mounted) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Keluar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
