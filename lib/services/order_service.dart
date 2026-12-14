import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/joki_model.dart';
import '../models/order_model.dart';
import '../models/review_model.dart';
import '../models/service_model.dart';

/// Kesalahan pesanan/ulasan dengan pesan yang aman ditampilkan.
class OrderException implements Exception {
  final String message;

  const OrderException(this.message);

  @override
  String toString() => message;
}

/// Mengurutkan pesanan dari yang terbaru.
///
/// Pengurutan dilakukan di aplikasi, bukan dengan `orderBy` Firestore:
/// query `where('customerId', ...)` + `orderBy('createdAt', ...)`
/// membutuhkan composite index yang harus dibuat manual di Firebase
/// Console, dan query gagal dengan FAILED_PRECONDITION sebelum index
/// itu ada. Jumlah pesanan satu pengguna kecil, jadi mengurutkan
/// daftar hasil query di sini lebih sederhana dan dapat dijelaskan.
List<ServiceOrder> sortOrdersNewestFirst(List<ServiceOrder> orders) {
  final sorted = List<ServiceOrder>.of(orders);
  sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return sorted;
}

/// Mengurutkan ulasan dari yang terbaru; alasannya sama dengan
/// [sortOrdersNewestFirst] (menghindari composite index Firestore).
List<Review> sortReviewsNewestFirst(List<Review> reviews) {
  final sorted = List<Review>.of(reviews);
  sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return sorted;
}

/// Kontrak layanan pesanan dan ulasan (tahap 12).
///
/// Provider dan halaman bergantung pada kontrak ini, bukan pada
/// Firestore secara langsung, sehingga pengujian memakai implementasi
/// palsu tanpa proyek Firebase asli.
abstract class OrderService {
  /// Aliran pesanan milik satu pelanggan, terbaru lebih dulu.
  Stream<List<ServiceOrder>> watchOrders(String customerId);

  Future<ServiceOrder> createOrder({
    required AppUser customer,
    required Service service,
    required Joki? joki,
    required String note,
  });

  Future<void> updateOrderStatus(String orderId, OrderStatus status);

  /// Aliran ulasan untuk satu jasa, terbaru lebih dulu.
  Stream<List<Review>> watchReviewsForService(String serviceId);

  Future<Review> addReview({
    required ServiceOrder order,
    required int rating,
    required String comment,
  });
}

/// Implementasi [OrderService] memakai Cloud Firestore.
///
/// Koleksi `orders` dan `reviews`. Membutuhkan konfigurasi proyek
/// Firebase asli; lihat `FIREBASE_SETUP.md`. Tanpa konfigurasi itu
/// aplikasi memakai [UnavailableOrderService].
class FirestoreOrderService implements OrderService {
  final FirebaseFirestore? _injectedFirestore;

  FirestoreOrderService([this._injectedFirestore]);

  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _orders =>
      _firestore.collection('orders');

  CollectionReference<Map<String, dynamic>> get _reviews =>
      _firestore.collection('reviews');

  String _readCreatedAt(Object? value) {
    if (value is Timestamp) return value.toDate().toIso8601String();
    return value?.toString() ?? '';
  }

  @override
  Stream<List<ServiceOrder>> watchOrders(String customerId) {
    return _orders
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map(
          (snapshot) => sortOrdersNewestFirst(
            snapshot.docs.map((doc) {
              final data = Map<String, dynamic>.of(doc.data());
              data['createdAt'] = _readCreatedAt(data['createdAt']);
              return ServiceOrder.fromMap(doc.id, data);
            }).toList(),
          ),
        );
  }

  @override
  Future<ServiceOrder> createOrder({
    required AppUser customer,
    required Service service,
    required Joki? joki,
    required String note,
  }) async {
    try {
      final order = ServiceOrder(
        orderId: '',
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
      final data = order.toMap();
      // Waktu server dipakai agar urutan riwayat konsisten antarperangkat.
      data['createdAt'] = FieldValue.serverTimestamp();
      final doc = await _orders.add(data);
      return ServiceOrder.fromMap(doc.id, order.toMap());
    } on FirebaseException {
      throw const OrderException(
        'Pesanan gagal dibuat. Periksa koneksi lalu coba lagi.',
      );
    }
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      await _orders.doc(orderId).update({'status': status.value});
    } on FirebaseException {
      throw const OrderException(
        'Status pesanan gagal diubah. Silakan coba lagi.',
      );
    }
  }

  @override
  Stream<List<Review>> watchReviewsForService(String serviceId) {
    return _reviews
        .where('serviceId', isEqualTo: serviceId)
        .snapshots()
        .map(
          (snapshot) => sortReviewsNewestFirst(
            snapshot.docs.map((doc) {
              final data = Map<String, dynamic>.of(doc.data());
              data['createdAt'] = _readCreatedAt(data['createdAt']);
              return Review.fromMap(doc.id, data);
            }).toList(),
          ),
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
    try {
      final review = Review(
        reviewId: '',
        orderId: order.orderId,
        serviceId: order.serviceId,
        jokiId: order.jokiId,
        customerId: order.customerId,
        customerName: order.customerName,
        rating: rating,
        comment: comment.trim(),
        createdAt: DateTime.now().toIso8601String(),
      );
      final data = review.toMap();
      data['createdAt'] = FieldValue.serverTimestamp();
      final doc = await _reviews.add(data);
      return Review.fromMap(doc.id, review.toMap());
    } on FirebaseException {
      throw const OrderException(
        'Ulasan gagal dikirim. Periksa koneksi lalu coba lagi.',
      );
    }
  }
}

/// Dipakai bila Firebase belum terkonfigurasi: pesanan dan ulasan
/// menjelaskan bahwa konfigurasi asli harus dipasang terlebih dahulu.
class UnavailableOrderService implements OrderService {
  static const String message =
      'Firebase belum dikonfigurasi, jadi pesanan dan ulasan belum '
      'dapat digunakan. Lihat FIREBASE_SETUP.md.';

  @override
  Stream<List<ServiceOrder>> watchOrders(String customerId) {
    return Stream.error(const OrderException(message));
  }

  @override
  Future<ServiceOrder> createOrder({
    required AppUser customer,
    required Service service,
    required Joki? joki,
    required String note,
  }) async {
    throw const OrderException(message);
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    throw const OrderException(message);
  }

  @override
  Stream<List<Review>> watchReviewsForService(String serviceId) {
    return Stream.error(const OrderException(message));
  }

  @override
  Future<Review> addReview({
    required ServiceOrder order,
    required int rating,
    required String comment,
  }) async {
    throw const OrderException(message);
  }
}
