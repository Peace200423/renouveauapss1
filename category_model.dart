class Category {
  final String id;
  final String name;
  final String? description;
  final String categoryType;
  final String colorCode;
  final String? icon;
  final bool isSystemCategory;
  final String? parentCategoryId;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  Category({
    required this.id,
    required this.name,
    this.description,
    required this.categoryType,
    this.colorCode = '#3B82F6',
    this.icon,
    this.isSystemCategory = false,
    this.parentCategoryId,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      categoryType: map['category_type'] as String,
      colorCode: map['color_code'] as String? ?? '#3B82F6',
      icon: map['icon'] as String?,
      isSystemCategory: map['is_system_category'] as bool? ?? false,
      parentCategoryId: map['parent_category_id'] as String?,
      createdBy: map['created_by'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category_type': categoryType,
      'color_code': colorCode,
      'icon': icon,
      'is_system_category': isSystemCategory,
      'parent_category_id': parentCategoryId,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Category copyWith({
    String? id,
    String? name,
    String? description,
    String? categoryType,
    String? colorCode,
    String? icon,
    bool? isSystemCategory,
    String? parentCategoryId,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryType: categoryType ?? this.categoryType,
      colorCode: colorCode ?? this.colorCode,
      icon: icon ?? this.icon,
      isSystemCategory: isSystemCategory ?? this.isSystemCategory,
      parentCategoryId: parentCategoryId ?? this.parentCategoryId,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
