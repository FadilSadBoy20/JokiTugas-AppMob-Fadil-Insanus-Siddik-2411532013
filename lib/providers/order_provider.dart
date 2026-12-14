import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/joki_model.dart';
import '../models/order_model.dart';
import '../models/review_model.dart';
import '../models/service_model.dart';
import '../services/order_service.dart';

/// State pesanan dan ulasan (tahap 12).
///
/// Daftar pesanan pelanggan yang sedang masuk didengarkan dari
/// [OrderService] (Firestore) sehingga perubahan status langsung
/// tampil. Tampilan memakai `context.watch`, aksi `context.read`.
class OrderProvider extends ChangeNotifier {
  final OrderService _orderService;
  StreamSubscription<List<ServiceOrder>>? _subscription;
  String? _customerId;

  List<ServiceOrder> _orders = const [];
  bool _isLoading = false;
  String? _errorMessage;

  OrderProvider(this._orderService);

  List<ServiceOrder> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Mulai mendengarkan pesanan milik pelanggan. Dipanggil saat
  /// halaman pesanan dibuka; aman dipanggil ulang untuk pelanggan
  /// yang sama.
  void watchOrdersFor(String customerId) {
    if (_customerId == customerId && _subscription != null) return;
    _customerId = customerId;
    _subscription?.cancel();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    _subscription = _orderService
        .watchOrders(customerId)
        .listen(
          (orders) {
            _orders = orders;
            _isLoading = false;
            _errorMessage = null;
            notifyListeners();
          },
          onError: (Object error) {
            _isLoading = false;
            _errorMessage = error is OrderException
                ? error.message
                : 'Pesanan gagal dimuat. Silakan coba lagi.';
            notifyListeners();
          },
        );
  }

  /// Ulasan satu jasa untuk ditampilkan di halaman detail.
  Stream<List<Review>> watchReviewsForService(String serviceId) {
    return _orderService.watchReviewsForService(serviceId);
  }

  Future<ServiceOrder> createOrder({
    required AppUser customer,
    required Service service,
    required Joki? joki,
    required String note,
  }) {
    return _orderService.createOrder(
      customer: customer,
      service: service,
      joki: joki,
      note: note,
    );
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) {
    return _orderService.updateOrderStatus(orderId, status);
  }

  Future<Review> addReview({
    required ServiceOrder order,
    required int rating,
    required String comment,
  }) {
    return _orderService.addReview(
      order: order,
      rating: rating,
      comment: comment,
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
