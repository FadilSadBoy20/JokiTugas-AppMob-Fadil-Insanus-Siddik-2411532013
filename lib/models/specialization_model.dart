class Specialization {
  final String specializationId;
  final String name;
  final String categoryId;
  final String description;
  final bool isActive;

  const Specialization({
    required this.specializationId,
    required this.name,
    required this.categoryId,
    required this.description,
    this.isActive = true,
  });

  factory Specialization.fromJson(Map<String, dynamic> json) {
    return Specialization(
      specializationId: json['specializationId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      categoryId: json['categoryId']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'specializationId': specializationId,
      'name': name,
      'categoryId': categoryId,
      'description': description,
      'isActive': isActive,
    };
  }
}
