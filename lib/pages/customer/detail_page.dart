import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../models/joki_model.dart';
import '../../models/service_model.dart';
import '../../providers/app_data_provider.dart';

/// Halaman detail jasa.
///
/// Seluruh data jasa dikirim dari katalog melalui constructor (W1),
/// bukan diambil ulang dari API. Tombol favorit membaca dan mengubah
/// state bersama yang sama dengan katalog (W3).
class DetailPage extends StatelessWidget {
  final Service service;
  final String categoryName;
  final Joki? joki;

  const DetailPage({
    super.key,
    required this.service,
    required this.categoryName,
    required this.joki,
  });

  String get _formattedPrice {
    final formatted = service.price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
    return 'Mulai Rp$formatted';
  }

  Widget _buildImage() {
    if (service.imageUrl.isEmpty) {
      return Container(
        height: 210,
        color: AppColors.background,
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_outlined,
          size: 48,
          color: AppColors.textSecondary,
        ),
      );
    }
    return Image.network(
      service.imageUrl,
      height: 210,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          height: 210,
          color: AppColors.background,
          alignment: Alignment.center,
          child: const CircularProgressIndicator(strokeWidth: 2),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 210,
          color: AppColors.background,
          alignment: Alignment.center,
          child: const Icon(
            Icons.image_not_supported_outlined,
            size: 48,
            color: AppColors.textSecondary,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppDataProvider>();
    final isFavorite = provider.isFavorite(service.serviceId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Jasa'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Hapus dari favorit' : 'Simpan ke favorit',
            onPressed: () => context.read<AppDataProvider>().toggleFavorite(
              service.serviceId,
            ),
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavorite ? AppColors.error : null,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _buildImage(),
            ),
            const SizedBox(height: 24),
            Text(
              categoryName,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              service.title,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.star_rounded, color: AppColors.warning),
                const SizedBox(width: 6),
                Text(
                  '${service.ratingAverage.toStringAsFixed(1)} '
                  '(${service.ratingCount} ulasan)',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 16),
                const Icon(
                  Icons.shopping_bag_outlined,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text('${service.orderCount} pesanan'),
                const SizedBox(width: 16),
                const Icon(
                  Icons.schedule_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text('${service.estimatedDays} hari'),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Informasi Layanan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(service.description),
            if (joki != null) ...[
              const SizedBox(height: 24),
              const Text(
                'Penjoki',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  child: Text(joki!.fullName.isEmpty ? '?' : joki!.fullName[0]),
                ),
                title: Text(joki!.fullName),
                subtitle: Text(
                  '@${joki!.username} • '
                  '${joki!.ratingAverage.toStringAsFixed(1)} • '
                  '${joki!.completedOrders} pesanan selesai',
                ),
              ),
              if (joki!.bio.isNotEmpty) Text(joki!.bio),
            ],
            const SizedBox(height: 24),
            const Text(
              'Harga Layanan',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              _formattedPrice,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Fitur pemesanan akan dikembangkan pada tahap 12.',
                      ),
                    ),
                  );
                },
                child: const Text('Pesan Jasa'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
