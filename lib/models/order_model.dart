/// Status pesanan jasa.
enum OrderStatus { pending, inProgress, completed, cancelled }

extension OrderStatusLabel on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Menunggu konfirmasi';
      case OrderStatus.inProgress:
        return 'Sedang dikerjakan';
      case OrderStatus.completed:
        return 'Selesai';
      case OrderStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  String get value {
    switch (this) {
      case OrderStatus.pending:
        return 'pending';
      case OrderStatus.inProgress:
        return 'in_progress';
      case OrderStatus.completed:
        return 'completed';
      case OrderStatus.cancelled:
        return 'cancelled';
    }
  }

  static OrderStatus fromValue(String? value) {
    switch (value) {
      case 'in_progress':
        return OrderStatus.inProgress;
      case 'completed':
        return OrderStatus.completed;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }
}

/// Satu pesanan jasa oleh pelanggan (tahap 12, disimpan di Firestore).
///
/// Judul jasa, nama penjoki, dan harga disalin ke pesanan agar riwayat
/// tetap terbaca walaupun katalog JSON berubah di kemudian hari.
class ServiceOrder {
  final String orderId;
  final String customerId;
  final String customerName;
  final String serviceId;
  final String serviceTitle;
  final String jokiId;
  final String jokiName;
  final int price;
  final String note;
  final OrderStatus status;

  /// Waktu pembuatan dalam format ISO 8601.
  final String createdAt;

  const ServiceOrder({
    required this.orderId,
    required this.customerId,
    required this.customerName,
    required this.serviceId,
    required this.serviceTitle,
    required this.jokiId,
    required this.jokiName,
    required this.price,
    required this.note,
    required this.status,
    required this.createdAt,
  });

  factory ServiceOrder.fromMap(String orderId, Map<String, dynamic> map) {
    return ServiceOrder(
      orderId: orderId,
      customerId: map['customerId']?.toString() ?? '',
      customerName: map['customerName']?.toString() ?? '',
      serviceId: map['serviceId']?.toString() ?? '',
      serviceTitle: map['serviceTitle']?.toString() ?? '',
      jokiId: map['jokiId']?.toString() ?? '',
      jokiName: map['jokiName']?.toString() ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      note: map['note']?.toString() ?? '',
      status: OrderStatusLabel.fromValue(map['status']?.toString()),
      createdAt: map['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'customerName': customerName,
      'serviceId': serviceId,
      'serviceTitle': serviceTitle,
      'jokiId': jokiId,
      'jokiName': jokiName,
      'price': price,
      'note': note,
      'status': status.value,
      'createdAt': createdAt,
    };
  }

  ServiceOrder copyWith({OrderStatus? status}) {
    return ServiceOrder(
      orderId: orderId,
      customerId: customerId,
      customerName: customerName,
      serviceId: serviceId,
      serviceTitle: serviceTitle,
      jokiId: jokiId,
      jokiName: jokiName,
      price: price,
      note: note,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
