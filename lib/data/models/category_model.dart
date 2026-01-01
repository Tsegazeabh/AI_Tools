class CategoryModel {
  final int? id;
  final String name;
  final String? description;
  final String? iconName;
  final int createdAt;
  final int? userId;

  CategoryModel({
    this.id,
    required this.name,
    this.description,
    this.iconName,
    required this.createdAt,
    this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon_name': iconName,
      'created_at': createdAt,
      'user_id': userId,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String?,
      iconName: map['icon_name'] as String?,
      createdAt: map['created_at'] as int,
      userId: map['user_id'] as int?,
    );
  }

  CategoryModel copyWith({
    int? id,
    String? name,
    String? description,
    String? iconName,
    int? createdAt,
    int? userId,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
    );
  }
}


