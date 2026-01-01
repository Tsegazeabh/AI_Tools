enum ProsConsType { pro, con }

class ProsConsModel {
  final int? id;
  final int toolId;
  final ProsConsType type;
  final String content;

  ProsConsModel({
    this.id,
    required this.toolId,
    required this.type,
    required this.content,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tool_id': toolId,
      'type': type.name,
      'content': content,
    };
  }

  factory ProsConsModel.fromMap(Map<String, dynamic> map) {
    return ProsConsModel(
      id: map['id'] as int?,
      toolId: map['tool_id'] as int,
      type: ProsConsType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ProsConsType.pro,
      ),
      content: map['content'] as String,
    );
  }

  ProsConsModel copyWith({
    int? id,
    int? toolId,
    ProsConsType? type,
    String? content,
  }) {
    return ProsConsModel(
      id: id ?? this.id,
      toolId: toolId ?? this.toolId,
      type: type ?? this.type,
      content: content ?? this.content,
    );
  }
}


