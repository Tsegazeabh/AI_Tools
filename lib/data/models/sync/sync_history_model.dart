enum SyncType { manual, automatic }

enum SyncStatus { success, failed, partial }

class SyncHistoryModel {
  final int? id;
  final String sourceName;
  final SyncType syncType;
  final int startedAt;
  final int? completedAt;
  final SyncStatus status;
  final int toolsAdded;
  final int toolsUpdated;
  final String? errorMessage;

  SyncHistoryModel({
    this.id,
    required this.sourceName,
    required this.syncType,
    required this.startedAt,
    this.completedAt,
    required this.status,
    this.toolsAdded = 0,
    this.toolsUpdated = 0,
    this.errorMessage,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'source_name': sourceName,
      'sync_type': syncType.name,
      'started_at': startedAt,
      'completed_at': completedAt,
      'status': status.name,
      'tools_added': toolsAdded,
      'tools_updated': toolsUpdated,
      'error_message': errorMessage,
    };
  }

  factory SyncHistoryModel.fromMap(Map<String, dynamic> map) {
    return SyncHistoryModel(
      id: map['id'] as int?,
      sourceName: map['source_name'] as String,
      syncType: SyncType.values.firstWhere(
        (e) => e.name == map['sync_type'],
        orElse: () => SyncType.manual,
      ),
      startedAt: map['started_at'] as int,
      completedAt: map['completed_at'] as int?,
      status: SyncStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => SyncStatus.failed,
      ),
      toolsAdded: map['tools_added'] as int? ?? 0,
      toolsUpdated: map['tools_updated'] as int? ?? 0,
      errorMessage: map['error_message'] as String?,
    );
  }

  SyncHistoryModel copyWith({
    int? id,
    String? sourceName,
    SyncType? syncType,
    int? startedAt,
    int? completedAt,
    SyncStatus? status,
    int? toolsAdded,
    int? toolsUpdated,
    String? errorMessage,
  }) {
    return SyncHistoryModel(
      id: id ?? this.id,
      sourceName: sourceName ?? this.sourceName,
      syncType: syncType ?? this.syncType,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      status: status ?? this.status,
      toolsAdded: toolsAdded ?? this.toolsAdded,
      toolsUpdated: toolsUpdated ?? this.toolsUpdated,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}


