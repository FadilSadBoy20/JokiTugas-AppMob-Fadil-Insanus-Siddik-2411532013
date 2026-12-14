import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../models/joki_model.dart';
import '../../models/service_model.dart';
import '../../core/constants/app_routes.dart';
import '../../models/review_model.dart';
import '../../providers/app_data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../services/order_service.dart';
import '../../widgets/service/service_card.dart';
import 'joki_profile_page.dart';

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

  /// Keterangan jenis harga dari data API, misalnya harga mulai dari.
  String get _priceTypeLabel {
    switch (service.priceType) {
      case 'starting_from':
        return 'Harga mulai dari, menyesuaikan tingkat kesulitan tugas.';
      case 'fixed':
        return 'Harga tetap untuk layanan ini.';
      case 'per_hour':
        return 'Harga per jam pengerjaan.';
      default:
        return 'Harga dapat berubah sesuai kebutuhan tugas.';
    }
  }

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

  /// Formulir pemesanan: catatan kebutuhan tugas, lalu pesanan
  /// disimpan ke Firestore melalui [OrderProvider] (tahap 12).
  Future<void> _showOrderSheet(BuildContext context) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masuk terlebih dahulu untuk memesan.')),
      );
      return;
    }
    final noteController = TextEditingController();
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Pesan Jasa',
                style: Theme.of(sheetContext).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(service.title),
              const SizedBox(height: 4),
              Text(
                '$_formattedPrice • estimasi ${service.estimatedDays} hari',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: noteController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Catatan kebutuhan tugas',
                  hintText:
                      'Jelaskan tugas, tenggat, dan ketentuan dari dosen.',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(sheetContext, true),
                  child: const Text('Buat Pesanan'),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<OrderProvider>().createOrder(
        customer: user,
        service: service,
        joki: joki,
        note: noteController.text,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Pesanan berhasil dibuat.'),
          action: SnackBarAction(
            label: 'Lihat Pesanan',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.orders),
          ),
        ),
      );
    } on OrderException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  /// Ulasan pelanggan untuk jasa ini dari Firestore.
  Widget _buildReviews(BuildContext context) {
    return StreamBuilder<List<Review>>(
      stream: context.read<OrderProvider>().watchReviewsForService(
        service.serviceId,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          return Text(
            error is OrderException ? error.message : 'Ulasan gagal dimuat.',
            style: const TextStyle(color: AppColors.textSecondary),
          );
        }
        final reviews = snapshot.data ?? const <Review>[];
        if (reviews.isEmpty) {
          return const Text(
            'Belum ada ulasan untuk jasa ini.',
            style: TextStyle(color: AppColors.textSecondary),
          );
        }
        return Column(
          children: [
            for (final review in reviews)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  child: Text(
                    review.customerName.isEmpty ? '?' : review.customerName[0],
                  ),
                ),
                title: Row(
                  children: [
                    Expanded(child: Text(review.customerName)),
                    const Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: AppColors.warning,
                    ),
                    Text(review.rating.toStringAsFixed(1)),
                  ],
                ),
                subtitle: review.comment.isEmpty ? null : Text(review.comment),
              ),
          ],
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
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                key: ValueKey(isFavorite),
                color: isFavorite ? AppColors.error : null,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero (W6) pasangan gambar katalog, dan ketuk dua kali
            // pada gambar untuk menyimpan/menghapus favorit.
            GestureDetector(
              onDoubleTap: () => context.read<AppDataProvider>().toggleFavorite(
                service.serviceId,
              ),
              child: Hero(
                tag: 'service-image-${service.serviceId}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: _buildImage(),
                ),
              ),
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
            if (provider
                .specializationsOf(service.specializationIds)
                .isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final specialization in provider.specializationsOf(
                    service.specializationIds,
                  ))
                    Chip(
                      label: Text(specialization.name),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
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
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => JokiProfilePage(joki: joki!),
                    ),
                  );
                },
              ),
              if (joki!.bio.isNotEmpty) Text(joki!.bio),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => JokiProfilePage(joki: joki!),
                    ),
                  );
                },
                icon: const Icon(Icons.person_outline_rounded),
                label: const Text('Lihat Profil Penjoki'),
              ),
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
            const SizedBox(height: 8),
            Text(
              _priceTypeLabel,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            if (joki != null &&
                provider
                    .servicesByJoki(joki!.jokiId)
                    .where((item) => item.serviceId != service.serviceId)
                    .isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Jasa Lain dari Penjoki Ini',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              for (final other
                  in provider
                      .servicesByJoki(joki!.jokiId)
                      .where(
                        (item) => item.serviceId != service.serviceId,
                      )) ...[
                ServiceCard(
                  service: other,
                  categoryName: provider.categoryName(other.categoryId),
                  seller: joki!.fullName,
                  isGrid: false,
                  isFavorite: provider.isFavorite(other.serviceId),
                  onFavoritePressed: () => context
                      .read<AppDataProvider>()
                      .toggleFavorite(other.serviceId),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(
                          service: other,
                          categoryName: provider.categoryName(other.categoryId),
                          joki: joki,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
            ],
            const SizedBox(height: 24),
            const Text(
              'Ulasan Pelanggan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildReviews(context),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => _showOrderSheet(context),
                child: const Text('Pesan Jasa'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
