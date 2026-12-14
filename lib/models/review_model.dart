/// Ulasan pelanggan untuk satu jasa (tahap 12, disimpan di Firestore).
class Review {
  final String reviewId;
  final String orderId;
  final String serviceId;
  final String jokiId;
  final String customerId;
  final String customerName;

  /// Nilai bintang 1 sampai 5.
  final int rating;
  final String comment;

  /// Waktu pembuatan dalam format ISO 8601.
  final String createdAt;

  const Review({
    required this.reviewId,
    required this.orderId,
    required this.serviceId,
    required this.jokiId,
    required this.customerId,
    required this.customerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromMap(String reviewId, Map<String, dynamic> map) {
    return Review(
      reviewId: reviewId,
      orderId: map['orderId']?.toString() ?? '',
      serviceId: map['serviceId']?.toString() ?? '',
      jokiId: map['jokiId']?.toString() ?? '',
      customerId: map['customerId']?.toString() ?? '',
      customerName: map['customerName']?.toString() ?? '',
      rating: (map['rating'] as num?)?.toInt() ?? 0,
      comment: map['comment']?.toString() ?? '',
      createdAt: map['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'serviceId': serviceId,
      'jokiId': jokiId,
      'customerId': customerId,
      'customerName': customerName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt,
    };
  }
}
