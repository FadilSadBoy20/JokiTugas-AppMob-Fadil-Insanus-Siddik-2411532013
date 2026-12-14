class Joki {
  final String jokiId;
  final String fullName;
  final String username;
  final String bio;
  final String photoUrl;
  final List<String> specializationIds;
  final double ratingAverage;
  final int ratingCount;
  final int completedOrders;
  final bool isActive;
  final String joinedAt;

  const Joki({
    required this.jokiId,
    required this.fullName,
    required this.username,
    required this.bio,
    required this.photoUrl,
    required this.specializationIds,
    required this.ratingAverage,
    required this.ratingCount,
    required this.completedOrders,
    required this.isActive,
    required this.joinedAt,
  });

  factory Joki.fromJson(Map<String, dynamic> json) {
    return Joki(
      jokiId: json['jokiId']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      photoUrl: json['photoUrl']?.toString() ?? '',
      specializationIds: (json['specializationIds'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      ratingAverage: (json['ratingAverage'] as num?)?.toDouble() ?? 0.0,
      ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
      completedOrders: (json['completedOrders'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? false,
      joinedAt: json['joinedAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jokiId': jokiId,
      'fullName': fullName,
      'username': username,
      'bio': bio,
      'photoUrl': photoUrl,
      'specializationIds': specializationIds,
      'ratingAverage': ratingAverage,
      'ratingCount': ratingCount,
      'completedOrders': completedOrders,
      'isActive': isActive,
      'joinedAt': joinedAt,
    };
  }
}
