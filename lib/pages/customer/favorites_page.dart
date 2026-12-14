import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../providers/app_data_provider.dart';
import '../../widgets/service/service_card.dart';
import 'detail_page.dart';

/// Halaman jasa favorit yang tersimpan di SQLite (W5).
///
/// Favorit dapat dihapus dengan menggeser kartu ke samping
/// (swipe-to-delete).
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppDataProvider>();
    final favorites = provider.favoriteServices;

    return Scaffold(
      appBar: AppBar(title: const Text('Jasa Favorit')),
      body: favorites.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 48,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(height: 12),
                    Text('Belum ada jasa favorit'),
                    SizedBox(height: 4),
                    Text(
                      'Tekan ikon hati pada jasa untuk menyimpannya di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              separatorBuilder: (_, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final service = favorites[index];
                return Dismissible(
                  key: ValueKey(service.serviceId),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.white,
                    ),
                  ),
                  onDismissed: (_) {
                    context.read<AppDataProvider>().toggleFavorite(
                      service.serviceId,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${service.title} dihapus dari favorit'),
                      ),
                    );
                  },
                  child: ServiceCard(
                    service: service,
                    categoryName: provider.categoryName(service.categoryId),
                    seller:
                        provider.jokiById(service.jokiId)?.fullName ??
                        'Penjoki',
                    isGrid: false,
                    isFavorite: true,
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
                            joki: provider.jokiById(service.jokiId),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
