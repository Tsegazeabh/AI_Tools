class FavoriteModel {
  final int? id;
  final int userId;
  final int toolId;
  final int createdAt;

  FavoriteModel({
    this.id,
    required this.userId,
    required this.toolId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'tool_id': toolId,
      'created_at': createdAt,
    };
  }

  factory FavoriteModel.fromMap(Map<String, dynamic> map) {
    return FavoriteModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      toolId: map['tool_id'] as int,
      createdAt: map['created_at'] as int,
    );
  }

  FavoriteModel copyWith({
    int? id,
    int? userId,
    int? toolId,
    int? createdAt,
  }) {
    return FavoriteModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      toolId: toolId ?? this.toolId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}


