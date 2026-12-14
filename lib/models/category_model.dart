class Category {
  final String categoryId;
  final String name;
  final String description;
  final String icon;
  final bool isActive;

  const Category({
    required this.categoryId,
    required this.name,
    required this.description,
    required this.icon,
    this.isActive = true,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['categoryId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      icon: json['icon']?.toString() ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'icon': icon,
      'isActive': isActive,
    };
  }
}
