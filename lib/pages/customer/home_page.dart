import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../models/service_model.dart';
import '../../providers/app_data_provider.dart';
import '../../widgets/service/service_card.dart';
import 'detail_page.dart';
import 'joki_profile_page.dart';

/// Halaman katalog jasa.
///
/// Data tidak lagi berasal dari data contoh di dalam kode, melainkan dari
/// [AppDataProvider] yang mengambilnya dari API JSON GitHub (W4).
/// Halaman ini hanya membaca state dengan `context.watch` dan mengirim
/// aksi dengan `context.read` (W3).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  void _openDetail(Service service) {
    final provider = context.read<AppDataProvider>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailPage(
          service: service,
          categoryName: provider.categoryName(service.categoryId),
          joki: provider.jokiById(service.jokiId),
        ),
      ),
    );
  }

  void _openJokiProfile(Service service) {
    final joki = context.read<AppDataProvider>().jokiById(service.jokiId);
    if (joki == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => JokiProfilePage(joki: joki)),
    );
  }

  void _showQuickPreview(Service service) {
    final provider = context.read<AppDataProvider>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(service.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${provider.categoryName(service.categoryId)} • '
                '${provider.jokiById(service.jokiId)?.fullName ?? 'Penjoki'}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              Text(service.description),
              const SizedBox(height: 12),
              Text(
                'Rating ${service.ratingAverage.toStringAsFixed(1)} '
                '(${service.ratingCount} ulasan) • '
                'estimasi ${service.estimatedDays} hari',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _openDetail(service);
              },
              child: const Text('Lihat Detail'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchField() {
    return TextField(
      onChanged: (value) =>
          context.read<AppDataProvider>().setSearchQuery(value),
      decoration: InputDecoration(
        hintText: 'Cari jasa yang kamu butuhkan...',
        prefixIcon: const Icon(Icons.search_rounded),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }

  Widget _buildCategoryChips(AppDataProvider provider) {
    final categories = provider.categories;
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (_, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return ChoiceChip(
              label: const Text('Semua'),
              selected: provider.selectedCategoryId == null,
              onSelected: (_) =>
                  context.read<AppDataProvider>().selectCategory(null),
            );
          }
          final category = categories[index - 1];
          return ChoiceChip(
            label: Text(category.name),
            selected: provider.selectedCategoryId == category.categoryId,
            onSelected: (_) => context.read<AppDataProvider>().selectCategory(
              category.categoryId,
            ),
          );
        },
      ),
    );
  }

  Widget _buildSpecializationChips(AppDataProvider provider) {
    final specializations = provider.visibleSpecializations;
    if (specializations.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: specializations.length + 1,
        separatorBuilder: (_, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return ChoiceChip(
              label: const Text('Semua spesialisasi'),
              selected: provider.selectedSpecializationId == null,
              onSelected: (_) =>
                  context.read<AppDataProvider>().selectSpecialization(null),
            );
          }
          final specialization = specializations[index - 1];
          return ChoiceChip(
            label: Text(specialization.name),
            selected:
                provider.selectedSpecializationId ==
                specialization.specializationId,
            onSelected: (_) => context
                .read<AppDataProvider>()
                .selectSpecialization(specialization.specializationId),
          );
        },
      ),
    );
  }

  Widget _buildCatalogHeader(AppDataProvider provider) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Rekomendasi Jasa',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Tampilan List',
          onPressed: () => context.read<AppDataProvider>().setGridView(false),
          icon: Icon(
            Icons.view_list_rounded,
            color: !provider.isGridView
                ? AppColors.primary
                : AppColors.textSecondary,
          ),
        ),
        IconButton(
          tooltip: 'Tampilan Grid',
          onPressed: () => context.read<AppDataProvider>().setGridView(true),
          icon: Icon(
            Icons.grid_view_rounded,
            color: provider.isGridView
                ? AppColors.primary
                : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildServiceCard(AppDataProvider provider, Service service) {
    return ServiceCard(
      service: service,
      categoryName: provider.categoryName(service.categoryId),
      seller: provider.jokiById(service.jokiId)?.fullName ?? 'Penjoki',
      isGrid: provider.isGridView,
      isFavorite: provider.isFavorite(service.serviceId),
      onFavoritePressed: () =>
          context.read<AppDataProvider>().toggleFavorite(service.serviceId),
      onSellerPressed: () => _openJokiProfile(service),
      // Gesture selain tap (W6): ketuk dua kali untuk favorit,
      // tekan lama untuk pratinjau ringkas.
      onDoubleTap: () =>
          context.read<AppDataProvider>().toggleFavorite(service.serviceId),
      onLongPress: () => _showQuickPreview(service),
      onTap: () => _openDetail(service),
    );
  }

  Widget _buildCatalog(AppDataProvider provider) {
    // Keadaan 1: memuat.
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Keadaan 2: error, lengkap dengan tombol coba lagi.
    if (provider.status == CatalogStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 48,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage ?? 'Data gagal dimuat.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => context.read<AppDataProvider>().loadCatalog(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final services = provider.filteredServices;

    // Keadaan 3: data kosong / hasil pencarian tidak ditemukan.
    if (services.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 48,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: 12),
            Text('Jasa tidak ditemukan'),
            SizedBox(height: 4),
            Text(
              'Coba kata kunci, kategori, atau spesialisasi lain.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      );
    }

    // Keadaan 4: data tampil, sebagai list atau grid (W2).
    final catalog = provider.isGridView
        ? GridView.builder(
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: services.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 280,
            ),
            itemBuilder: (context, index) =>
                _buildServiceCard(provider, services[index]),
          )
        : ListView.separated(
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: services.length,
            separatorBuilder: (_, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) =>
                _buildServiceCard(provider, services[index]),
          );

    // Pull-to-refresh: menarik katalog ke bawah memuat ulang data API.
    // AnimatedSwitcher memberi transisi halus saat berpindah
    // tampilan list dan grid (animasi selain Hero, W6).
    return RefreshIndicator(
      onRefresh: () => context.read<AppDataProvider>().loadCatalog(),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: KeyedSubtree(key: ValueKey(provider.isGridView), child: catalog),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppDataProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tugasin',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Pesanan Saya',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.orders),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
          IconButton(
            tooltip: 'Dashboard Penjoki',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.jokiDashboard),
            icon: const Icon(Icons.dashboard_outlined),
          ),
          IconButton(
            tooltip: 'Profil',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
            icon: const Icon(Icons.person_outline_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSearchField(),
              const SizedBox(height: 16),
              _buildCategoryChips(provider),
              const SizedBox(height: 8),
              _buildSpecializationChips(provider),
              const SizedBox(height: 8),
              _buildCatalogHeader(provider),
              const SizedBox(height: 8),
              Expanded(child: _buildCatalog(provider)),
            ],
          ),
        ),
      ),
    );
  }
}
