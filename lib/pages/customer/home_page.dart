
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../widgets/common/app_logo.dart';
import 'detail_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _openDetail(
    BuildContext context, {
    required String title,
    required String category,
    required String price,
    required String rating,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailPage(
          title: title,
          category: category,
          price: price,
          rating: rating,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const AppLogo(size: 36),
            const SizedBox(width: 10),
            Text(
              'Tugasin',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Dashboard Penjoki',
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.jokiDashboard,
              );
            },
            icon: const Icon(Icons.work_outline),
          ),
          IconButton(
            tooltip: 'Profil',
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.profile,
              );
            },
            icon: const Icon(Icons.person_outline_rounded),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, selamat datang!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            const SizedBox(height: 6),

            Text(
              'Temukan jasa akademik yang kamu butuhkan.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),

            const SizedBox(height: 24),

            TextField(
              decoration: InputDecoration(
                hintText: 'Cari jasa atau spesialisasi...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 28),

            Text(
              'Kategori Jasa',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            const SizedBox(height: 16),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: const [
                _CategoryChip(label: 'Pemrograman'),
                _CategoryChip(label: 'Desain'),
                _CategoryChip(label: 'Penulisan'),
                _CategoryChip(label: 'Matematika'),
              ],
            ),

            const SizedBox(height: 28),

            Text(
              'Rekomendasi Jasa',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            const SizedBox(height: 16),

            _ServicePlaceholder(
              title: 'Jasa Pembuatan Aplikasi',
              category: 'Pemrograman',
              price: 'Mulai Rp50.000',
              rating: '4.9',
              onTap: () {
                _openDetail(
                  context,
                  title: 'Jasa Pembuatan Aplikasi',
                  category: 'Pemrograman',
                  price: 'Mulai Rp50.000',
                  rating: '4.9',
                );
              },
            ),

            const SizedBox(height: 12),

            _ServicePlaceholder(
              title: 'Jasa Desain Presentasi',
              category: 'Desain',
              price: 'Mulai Rp25.000',
              rating: '4.8',
              onTap: () {
                _openDetail(
                  context,
                  title: 'Jasa Desain Presentasi',
                  category: 'Desain',
                  price: 'Mulai Rp25.000',
                  rating: '4.8',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;

  const _CategoryChip({
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      backgroundColor: AppColors.primary.withValues(alpha: 0.08),
      side: BorderSide.none,
      labelStyle: const TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _ServicePlaceholder extends StatelessWidget {
  final String title;
  final String category;
  final String price;
  final String rating;
  final VoidCallback onTap;

  const _ServicePlaceholder({
    required this.title,
    required this.category,
    required this.price,
    required this.rating,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.work_outline_rounded,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      category,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      price,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: AppColors.warning,
                    size: 20,
                  ),
                  Text(rating),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
