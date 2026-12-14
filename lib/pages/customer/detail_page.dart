
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class DetailPage extends StatelessWidget {
  final String title;
  final String category;
  final String price;
  final String rating;

  const DetailPage({
    super.key,
    required this.title,
    required this.category,
    required this.price,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Jasa'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 190,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.work_outline_rounded,
                size: 80,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 24),

            Text(
              category,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 6),
                Text(
                  rating,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            const Text(
              'Informasi Layanan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Layanan ini disediakan oleh penjoki '
              'yang memiliki keahlian sesuai bidangnya. '
              'Informasi lebih lengkap mengenai layanan '
              'akan tersedia pada pengembangan berikutnya.',
            ),

            const SizedBox(height: 24),

            const Text(
              'Harga Layanan',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              price,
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
                        'Fitur pemesanan akan dikembangkan nanti.',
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