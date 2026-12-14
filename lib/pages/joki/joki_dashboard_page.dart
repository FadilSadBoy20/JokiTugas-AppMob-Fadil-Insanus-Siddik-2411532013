
import 'package:flutter/material.dart';

class JokiDashboardPage extends StatelessWidget {
  const JokiDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Penjoki'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, Penjoki!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Kelola layanan dan pesananmu di sini.',
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                const Expanded(
                  child: _StatCard(
                    title: 'Total Pesanan',
                    value: '0',
                    icon: Icons.assignment_outlined,
                  ),
                ),

                const SizedBox(width: 12),

                const Expanded(
                  child: _StatCard(
                    title: 'Rating',
                    value: '0.0',
                    icon: Icons.star_outline_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            Text(
              'Kelola Layanan',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            const SizedBox(height: 12),

            Card(
              child: ListTile(
                leading: const Icon(Icons.add_circle_outline),
                title: const Text('Tambah Jasa'),
                subtitle: const Text(
                  'Buat layanan baru untuk pelanggan',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(Icons.edit_note),
                title: const Text('Kelola Jasa'),
                subtitle: const Text(
                  'Ubah atau hapus layanan',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Pesanan Masuk'),
                subtitle: const Text(
                  'Lihat pesanan dari pelanggan',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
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
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 28),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(title),
          ],
        ),
      ),
    );
  }
}
