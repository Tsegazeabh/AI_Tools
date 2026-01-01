class RecentViewModel {
  final int? id;
  final int userId;
  final int toolId;
  final int viewedAt;

  RecentViewModel({
    this.id,
    required this.userId,
    required this.toolId,
    required this.viewedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'tool_id': toolId,
      'viewed_at': viewedAt,
    };
  }

  factory RecentViewModel.fromMap(Map<String, dynamic> map) {
    return RecentViewModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      toolId: map['tool_id'] as int,
      viewedAt: map['viewed_at'] as int,
    );
  }

  RecentViewModel copyWith({
    int? id,
    int? userId,
    int? toolId,
    int? viewedAt,
  }) {
    return RecentViewModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      toolId: toolId ?? this.toolId,
      viewedAt: viewedAt ?? this.viewedAt,
    );
  }
}


