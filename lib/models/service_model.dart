class Service {
  final String serviceId;
  final String jokiId;
  final String title;
  final String description;
  final String categoryId;
  final List<String> specializationIds;
  final int price;
  final String priceType;
  final int estimatedDays;
  final String imageUrl;
  final double ratingAverage;
  final int ratingCount;
  final int orderCount;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  const Service({
    required this.serviceId,
    required this.jokiId,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.specializationIds,
    required this.price,
    required this.priceType,
    required this.estimatedDays,
    required this.imageUrl,
    required this.ratingAverage,
    required this.ratingCount,
    required this.orderCount,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      serviceId: json['serviceId']?.toString() ?? '',
      jokiId: json['jokiId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      categoryId: json['categoryId']?.toString() ?? '',
      specializationIds: (json['specializationIds'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      price: (json['price'] as num?)?.toInt() ?? 0,
      priceType: json['priceType']?.toString() ?? '',
      estimatedDays: (json['estimatedDays'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl']?.toString() ?? '',
      ratingAverage: (json['ratingAverage'] as num?)?.toDouble() ?? 0.0,
      ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
      orderCount: (json['orderCount'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? false,
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'jokiId': jokiId,
      'title': title,
      'description': description,
      'categoryId': categoryId,
      'specializationIds': specializationIds,
      'price': price,
      'priceType': priceType,
      'estimatedDays': estimatedDays,
      'imageUrl': imageUrl,
      'ratingAverage': ratingAverage,
      'ratingCount': ratingCount,
      'orderCount': orderCount,
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
