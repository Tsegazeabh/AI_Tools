class ComparisonModel {
  final int? id;
  final int tool1Id;
  final int tool2Id;
  final String? comparisonNotes;

  ComparisonModel({
    this.id,
    required this.tool1Id,
    required this.tool2Id,
    this.comparisonNotes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tool1_id': tool1Id,
      'tool2_id': tool2Id,
      'comparison_notes': comparisonNotes,
    };
  }

  factory ComparisonModel.fromMap(Map<String, dynamic> map) {
    return ComparisonModel(
      id: map['id'] as int?,
      tool1Id: map['tool1_id'] as int,
      tool2Id: map['tool2_id'] as int,
      comparisonNotes: map['comparison_notes'] as String?,
    );
  }

  ComparisonModel copyWith({
    int? id,
    int? tool1Id,
    int? tool2Id,
    String? comparisonNotes,
  }) {
    return ComparisonModel(
      id: id ?? this.id,
      tool1Id: tool1Id ?? this.tool1Id,
      tool2Id: tool2Id ?? this.tool2Id,
      comparisonNotes: comparisonNotes ?? this.comparisonNotes,
    );
  }
}


