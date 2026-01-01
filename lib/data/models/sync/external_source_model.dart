class ExternalSourceModel {
  final int? id;
  final int toolId;
  final String sourceName;
  final String? sourceUrl;
  final String? externalId;
  final int lastSyncedAt;

  ExternalSourceModel({
    this.id,
    required this.toolId,
    required this.sourceName,
    this.sourceUrl,
    this.externalId,
    required this.lastSyncedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tool_id': toolId,
      'source_name': sourceName,
      'source_url': sourceUrl,
      'external_id': externalId,
      'last_synced_at': lastSyncedAt,
    };
  }

  factory ExternalSourceModel.fromMap(Map<String, dynamic> map) {
    return ExternalSourceModel(
      id: map['id'] as int?,
      toolId: map['tool_id'] as int,
      sourceName: map['source_name'] as String,
      sourceUrl: map['source_url'] as String?,
      externalId: map['external_id'] as String?,
      lastSyncedAt: map['last_synced_at'] as int,
    );
  }

  ExternalSourceModel copyWith({
    int? id,
    int? toolId,
    String? sourceName,
    String? sourceUrl,
    String? externalId,
    int? lastSyncedAt,
  }) {
    return ExternalSourceModel(
      id: id ?? this.id,
      toolId: toolId ?? this.toolId,
      sourceName: sourceName ?? this.sourceName,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      externalId: externalId ?? this.externalId,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }
}


