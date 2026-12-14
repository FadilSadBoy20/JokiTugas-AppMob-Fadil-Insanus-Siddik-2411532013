import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../services/order_service.dart';

/// Halaman daftar pesanan pelanggan (tahap 12, Firestore).
///
/// Pesanan dibaca dari [OrderProvider] yang mendengarkan Firestore,
/// sehingga pesanan baru dan perubahan status tampil otomatis.
/// Pesanan selesai dapat diberi ulasan bintang dan komentar.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().user;
      if (user != null) {
        context.read<OrderProvider>().watchOrdersFor(user.uid);
      }
    });
  }

  String _formattedPrice(int price) {
    final formatted = price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
    return 'Rp$formatted';
  }

  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppColors.warning;
      case OrderStatus.inProgress:
        return AppColors.primary;
      case OrderStatus.completed:
        return AppColors.accent;
      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }

  Future<void> _markCompleted(ServiceOrder order) async {
    try {
      await context.read<OrderProvider>().updateOrderStatus(
        order.orderId,
        OrderStatus.completed,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan ditandai selesai.')),
      );
    } on OrderException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _showReviewDialog(ServiceOrder order) async {
    var rating = 5;
    final commentController = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Beri Ulasan'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.serviceTitle),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (var star = 1; star <= 5; star++)
                        IconButton(
                          tooltip: '$star bintang',
                          onPressed: () => setState(() => rating = star),
                          icon: Icon(
                            star <= rating
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: AppColors.warning,
                          ),
                        ),
                    ],
                  ),
                  TextField(
                    controller: commentController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Komentar',
                      hintText: 'Bagaimana hasil pengerjaannya?',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Kirim Ulasan'),
                ),
              ],
            );
          },
        );
      },
    );
    if (submitted != true || !mounted) return;
    try {
      await context.read<OrderProvider>().addReview(
        order: order,
        rating: rating,
        comment: commentController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Terima kasih, ulasan terkirim.')),
      );
    } on OrderException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Widget _buildOrderCard(ServiceOrder order) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    order.serviceTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Chip(
                  label: Text(order.status.label),
                  labelStyle: TextStyle(
                    fontSize: 11,
                    color: _statusColor(order.status),
                    fontWeight: FontWeight.w600,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Penjoki: ${order.jokiName}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            if (order.note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Catatan: ${order.note}'),
            ],
            const SizedBox(height: 10),
            Text(
              _formattedPrice(order.price),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (order.status == OrderStatus.pending ||
                    order.status == OrderStatus.inProgress)
                  OutlinedButton.icon(
                    onPressed: () => _markCompleted(order),
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: const Text('Tandai Selesai'),
                  ),
                if (order.status == OrderStatus.completed)
                  FilledButton.icon(
                    onPressed: () => _showReviewDialog(order),
                    icon: const Icon(Icons.star_outline_rounded),
                    label: const Text('Beri Ulasan'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Saya')),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(OrderProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 48,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 12),
              Text(provider.errorMessage!, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }
    if (provider.orders.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 48,
                color: AppColors.textSecondary,
              ),
              SizedBox(height: 12),
              Text('Belum ada pesanan'),
              SizedBox(height: 4),
              Text(
                'Pesan jasa dari katalog, pesananmu akan tampil di sini.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: provider.orders.length,
      separatorBuilder: (_, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _buildOrderCard(provider.orders[index]),
    );
  }
}
