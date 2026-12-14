import 'package:flutter_test/flutter_test.dart';
import 'package:tugasin_2013/models/app_user.dart';
import 'package:tugasin_2013/models/joki_model.dart';
import 'package:tugasin_2013/models/order_model.dart';
import 'package:tugasin_2013/models/review_model.dart';
import 'package:tugasin_2013/models/service_model.dart';
import 'package:tugasin_2013/providers/order_provider.dart';
import 'package:tugasin_2013/services/order_service.dart';

import 'fake_order_service.dart';

const _customer = AppUser(
  uid: 'uid-fadil',
  email: 'fadil@email.com',
  displayName: 'Fadil',
);

const _joki = Joki(
  jokiId: 'joki_001',
  fullName: 'Andi Developer',
  username: 'andidev',
  bio: 'Spesialis Flutter.',
  photoUrl: '',
  specializationIds: ['flutter'],
  ratingAverage: 4.9,
  ratingCount: 25,
  completedOrders: 30,
  isActive: true,
  joinedAt: '2026-01-01T00:00:00Z',
);

const _service = Service(
  serviceId: 'srv_001',
  jokiId: 'joki_001',
  title: 'Jasa Pembuatan Aplikasi Mobile',
  description: 'Aplikasi Flutter siap diuji.',
  categoryId: 'programming',
  specializationIds: ['flutter'],
  price: 50000,
  priceType: 'starting_from',
  estimatedDays: 5,
  imageUrl: '',
  ratingAverage: 4.9,
  ratingCount: 25,
  orderCount: 30,
  isActive: true,
  createdAt: '2026-01-01T00:00:00Z',
  updatedAt: '2026-01-01T00:00:00Z',
);

void main() {
  group('model pesanan dan ulasan', () {
    test('ServiceOrder toMap/fromMap bolak-balik utuh', () {
      const order = ServiceOrder(
        orderId: 'order_1',
        customerId: 'uid-fadil',
        customerName: 'Fadil',
        serviceId: 'srv_001',
        serviceTitle: 'Jasa Pembuatan Aplikasi Mobile',
        jokiId: 'joki_001',
        jokiName: 'Andi Developer',
        price: 50000,
        note: 'Tenggat Jumat.',
        status: OrderStatus.inProgress,
        createdAt: '2026-12-14T00:00:00Z',
      );
      final restored = ServiceOrder.fromMap(order.orderId, order.toMap());
      expect(restored.serviceTitle, order.serviceTitle);
      expect(restored.price, order.price);
      expect(restored.status, OrderStatus.inProgress);
      expect(restored.status.label, 'Sedang dikerjakan');
    });

    test('status tidak dikenal dianggap menunggu konfirmasi', () {
      expect(OrderStatusLabel.fromValue('aneh'), OrderStatus.pending);
      expect(OrderStatusLabel.fromValue(null), OrderStatus.pending);
    });

    test('Review toMap/fromMap bolak-balik utuh', () {
      const review = Review(
        reviewId: 'review_1',
        orderId: 'order_1',
        serviceId: 'srv_001',
        jokiId: 'joki_001',
        customerId: 'uid-fadil',
        customerName: 'Fadil',
        rating: 5,
        comment: 'Hasilnya rapi.',
        createdAt: '2026-12-14T00:00:00Z',
      );
      final restored = Review.fromMap(review.reviewId, review.toMap());
      expect(restored.rating, 5);
      expect(restored.comment, 'Hasilnya rapi.');
    });
  });

  group('OrderProvider dengan layanan palsu', () {
    late FakeOrderService service;
    late OrderProvider provider;

    setUp(() {
      service = FakeOrderService();
      provider = OrderProvider(service);
    });

    tearDown(() => provider.dispose());

    test('membuat pesanan lalu tampil di daftar pesanan', () async {
      provider.watchOrdersFor(_customer.uid);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(provider.orders, isEmpty);

      final order = await provider.createOrder(
        customer: _customer,
        service: _service,
        joki: _joki,
        note: 'Tolong selesai sebelum Jumat.',
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(order.status, OrderStatus.pending);
      expect(order.serviceTitle, _service.title);
      expect(order.jokiName, 'Andi Developer');
      expect(provider.orders, hasLength(1));
      expect(provider.orders.first.orderId, order.orderId);
    });

    test('status pesanan dapat diubah menjadi selesai', () async {
      provider.watchOrdersFor(_customer.uid);
      final order = await provider.createOrder(
        customer: _customer,
        service: _service,
        joki: _joki,
        note: '',
      );
      await provider.updateOrderStatus(order.orderId, OrderStatus.completed);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(provider.orders.first.status, OrderStatus.completed);
    });

    test('ulasan tersimpan dan terbaca untuk jasa tersebut', () async {
      final order = await provider.createOrder(
        customer: _customer,
        service: _service,
        joki: _joki,
        note: '',
      );
      await provider.addReview(
        order: order,
        rating: 5,
        comment: 'Pengerjaan cepat dan rapi.',
      );

      final reviews = await provider
          .watchReviewsForService(_service.serviceId)
          .first;
      expect(reviews, hasLength(1));
      expect(reviews.first.rating, 5);
      expect(reviews.first.customerName, 'Fadil');
    });

    test('bintang di luar 1-5 ditolak', () async {
      final order = await provider.createOrder(
        customer: _customer,
        service: _service,
        joki: _joki,
        note: '',
      );
      expect(
        () => provider.addReview(order: order, rating: 6, comment: ''),
        throwsA(isA<OrderException>()),
      );
    });
  });

  test('pesanan dan ulasan diurutkan terbaru lebih dulu di aplikasi', () {
    ServiceOrder orderAt(String id, String createdAt) => ServiceOrder(
      orderId: id,
      customerId: 'uid-fadil',
      customerName: 'Fadil',
      serviceId: 'srv_001',
      serviceTitle: 'Jasa',
      jokiId: 'joki_001',
      jokiName: 'Andi',
      price: 50000,
      note: '',
      status: OrderStatus.pending,
      createdAt: createdAt,
    );
    final orders = sortOrdersNewestFirst([
      orderAt('lama', '2026-12-01T00:00:00Z'),
      orderAt('baru', '2026-12-14T00:00:00Z'),
      orderAt('tengah', '2026-12-07T00:00:00Z'),
    ]);
    expect(orders.map((order) => order.orderId), ['baru', 'tengah', 'lama']);

    Review reviewAt(String id, String createdAt) => Review(
      reviewId: id,
      orderId: 'order_1',
      serviceId: 'srv_001',
      jokiId: 'joki_001',
      customerId: 'uid-fadil',
      customerName: 'Fadil',
      rating: 5,
      comment: '',
      createdAt: createdAt,
    );
    final reviews = sortReviewsNewestFirst([
      reviewAt('lama', '2026-12-01T00:00:00Z'),
      reviewAt('baru', '2026-12-14T00:00:00Z'),
    ]);
    expect(reviews.map((review) => review.reviewId), ['baru', 'lama']);
  });

  test('tanpa konfigurasi Firebase, pesanan menjelaskan penyebabnya', () {
    final service = UnavailableOrderService();
    expect(
      () => service.createOrder(
        customer: _customer,
        service: _service,
        joki: _joki,
        note: '',
      ),
      throwsA(
        isA<OrderException>().having(
          (error) => error.message,
          'message',
          contains('Firebase belum dikonfigurasi'),
        ),
      ),
    );
  });
}
