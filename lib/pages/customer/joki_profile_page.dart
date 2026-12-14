import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../models/joki_model.dart';
import '../../providers/app_data_provider.dart';
import '../../widgets/service/service_card.dart';
import 'detail_page.dart';

/// Halaman profil penjoki (tahap 10).
///
/// Data penjoki dikirim dari halaman sebelumnya melalui constructor (W1),
/// sedangkan daftar jasa dan nama spesialisasi dibaca dari state bersama
/// [AppDataProvider] (W3), sehingga tidak ada pengambilan data ulang.
class JokiProfilePage extends StatelessWidget {
  final Joki joki;

  const JokiProfilePage({super.key, required this.joki});

  Widget _buildAvatar() {
    final initial = joki.fullName.isEmpty ? '?' : joki.fullName[0];
    if (joki.photoUrl.isEmpty) {
      return CircleAvatar(
        radius: 40,
        child: Text(initial, style: const TextStyle(fontSize: 32)),
      );
    }
    return CircleAvatar(
      radius: 40,
      backgroundColor: AppColors.background,
      child: ClipOval(
        child: Image.network(
          joki.photoUrl,
          width: 80,
          height: 80,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const SizedBox(
              width: 80,
              height: 80,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Text(initial, style: const TextStyle(fontSize: 32));
          },
        ),
      ),
    );
  }

  Widget _buildStat(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppDataProvider>();
    final services = provider.servicesByJoki(joki.jokiId);
    final specializations = provider.specializationsOf(joki.specializationIds);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Penjoki')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: _buildAvatar()),
            const SizedBox(height: 16),
            Center(
              child: Text(
                joki.fullName,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                '@${joki.username}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Chip(
                avatar: Icon(
                  joki.isActive
                      ? Icons.check_circle_rounded
                      : Icons.pause_circle_outline_rounded,
                  size: 18,
                  color: joki.isActive
                      ? AppColors.accent
                      : AppColors.textSecondary,
                ),
                label: Text(
                  joki.isActive ? 'Aktif menerima pesanan' : 'Tidak aktif',
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildStat(
                  Icons.star_rounded,
                  joki.ratingAverage.toStringAsFixed(1),
                  '${joki.ratingCount} ulasan',
                ),
                _buildStat(
                  Icons.shopping_bag_outlined,
                  '${joki.completedOrders}',
                  'pesanan selesai',
                ),
                _buildStat(
                  Icons.work_outline_rounded,
                  '${services.length}',
                  'jasa ditawarkan',
                ),
              ],
            ),
            if (joki.bio.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Tentang Penjoki',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(joki.bio),
            ],
            if (specializations.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Spesialisasi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final specialization in specializations)
                    Chip(label: Text(specialization.name)),
                ],
              ),
            ],
            const SizedBox(height: 24),
            const Text(
              'Jasa dari Penjoki Ini',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (services.isEmpty)
              const Text(
                'Penjoki ini belum menawarkan jasa.',
                style: TextStyle(color: AppColors.textSecondary),
              )
            else
              for (final service in services) ...[
                ServiceCard(
                  service: service,
                  categoryName: provider.categoryName(service.categoryId),
                  seller: joki.fullName,
                  isGrid: false,
                  isFavorite: provider.isFavorite(service.serviceId),
                  onFavoritePressed: () => context
                      .read<AppDataProvider>()
                      .toggleFavorite(service.serviceId),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(
                          service: service,
                          categoryName: provider.categoryName(
                            service.categoryId,
                          ),
                          joki: joki,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}
