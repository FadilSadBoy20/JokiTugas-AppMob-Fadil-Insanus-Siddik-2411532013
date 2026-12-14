import 'dart:async';

import 'package:tugasin_2013/models/app_user.dart';
import 'package:tugasin_2013/models/joki_model.dart';
import 'package:tugasin_2013/models/order_model.dart';
import 'package:tugasin_2013/models/review_model.dart';
import 'package:tugasin_2013/models/service_model.dart';
import 'package:tugasin_2013/services/order_service.dart';

/// Layanan pesanan/ulasan palsu di memori untuk pengujian.
///
/// Meniru perilaku Firestore (stream daftar pesanan dan ulasan)
/// tanpa proyek Firebase asli.
class FakeOrderService implements OrderService {
  final List<ServiceOrder> orders = [];
  final List<Review> reviews = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _sequence = 0;

  Stream<List<T>> _watch<T>(List<T> Function() read) {
    // Berlangganan perubahan lebih dulu, baru kirim nilai awal,
    // agar perubahan yang terjadi sangat awal tidak hilang.
    late StreamController<List<T>> controller;
    StreamSubscription<void>? subscription;
    controller = StreamController<List<T>>(
      onListen: () {
        subscription = _changes.stream.listen((_) {
          if (!controller.isClosed) controller.add(read());
        });
        controller.add(read());
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  @override
  Stream<List<ServiceOrder>> watchOrders(String customerId) {
    return _watch(
      () => orders.where((order) => order.customerId == customerId).toList(),
    );
  }

  @override
  Future<ServiceOrder> createOrder({
    required AppUser customer,
    required Service service,
    required Joki? joki,
    required String note,
  }) async {
    final order = ServiceOrder(
      orderId: 'order_${++_sequence}',
      customerId: customer.uid,
      customerName: customer.name,
      serviceId: service.serviceId,
      serviceTitle: service.title,
      jokiId: service.jokiId,
      jokiName: joki?.fullName ?? 'Penjoki',
      price: service.price,
      note: note.trim(),
      status: OrderStatus.pending,
      createdAt: DateTime.now().toIso8601String(),
    );
    orders.insert(0, order);
    _changes.add(null);
    return order;
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final index = orders.indexWhere((order) => order.orderId == orderId);
    if (index < 0) throw const OrderException('Pesanan tidak ditemukan.');
    orders[index] = orders[index].copyWith(status: status);
    _changes.add(null);
  }

  @override
  Stream<List<Review>> watchReviewsForService(String serviceId) {
    return _watch(
      () => reviews.where((review) => review.serviceId == serviceId).toList(),
    );
  }

  @override
  Future<Review> addReview({
    required ServiceOrder order,
    required int rating,
    required String comment,
  }) async {
    if (rating < 1 || rating > 5) {
      throw const OrderException('Beri nilai bintang 1 sampai 5.');
    }
    final review = Review(
      reviewId: 'review_${++_sequence}',
      orderId: order.orderId,
      serviceId: order.serviceId,
      jokiId: order.jokiId,
      customerId: order.customerId,
      customerName: order.customerName,
      rating: rating,
      comment: comment.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );
    reviews.insert(0, review);
    _changes.add(null);
    return review;
  }
}
