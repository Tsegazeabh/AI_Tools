class AIModelModel {
  final int? id;
  final int toolId;
  final String modelName;
  final String? modelVersion;
  final String? description;

  AIModelModel({
    this.id,
    required this.toolId,
    required this.modelName,
    this.modelVersion,
    this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tool_id': toolId,
      'model_name': modelName,
      'model_version': modelVersion,
      'description': description,
    };
  }

  factory AIModelModel.fromMap(Map<String, dynamic> map) {
    return AIModelModel(
      id: map['id'] as int?,
      toolId: map['tool_id'] as int,
      modelName: map['model_name'] as String,
      modelVersion: map['model_version'] as String?,
      description: map['description'] as String?,
    );
  }

  AIModelModel copyWith({
    int? id,
    int? toolId,
    String? modelName,
    String? modelVersion,
    String? description,
  }) {
    return AIModelModel(
      id: id ?? this.id,
      toolId: toolId ?? this.toolId,
      modelName: modelName ?? this.modelName,
      modelVersion: modelVersion ?? this.modelVersion,
      description: description ?? this.description,
    );
  }
}


