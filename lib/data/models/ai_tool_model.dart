import 'ai_model_model.dart';
import 'pros_cons_model.dart';

class AIToolModel {
  final int? id;
  final String name;
  final int? categoryId; // Kept for backward compatibility, deprecated
  final List<int> categoryIds; // New: multiple categories
  final String officialWebsiteUrl;
  final String? summary;
  final String? description;
  final int createdAt;
  final int updatedAt;
  final int? userId;
  final List<AIModelModel>? models;
  final List<ProsConsModel>? prosCons;

  AIToolModel({
    this.id,
    required this.name,
    this.categoryId, // Deprecated, use categoryIds instead
    List<int>? categoryIds,
    required this.officialWebsiteUrl,
    this.summary,
    this.description,
    required this.createdAt,
    required this.updatedAt,
    this.userId,
    this.models,
    this.prosCons,
  }) : categoryIds = categoryIds ?? (categoryId != null ? [categoryId] : []);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'official_website_url': officialWebsiteUrl,
      'summary': summary,
      'description': description,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'user_id': userId,
    };
  }

  factory AIToolModel.fromMap(Map<String, dynamic> map, {List<int>? categoryIds}) {
    return AIToolModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      categoryId: map['category_id'] as int?, // For backward compatibility
      categoryIds: categoryIds ?? (map['category_id'] != null ? [map['category_id'] as int] : []),
      officialWebsiteUrl: map['official_website_url'] as String,
      summary: map['summary'] as String?,
      description: map['description'] as String?,
      createdAt: map['created_at'] as int,
      updatedAt: map['updated_at'] as int,
      userId: map['user_id'] as int?,
    );
  }

  AIToolModel copyWith({
    int? id,
    String? name,
    int? categoryId,
    List<int>? categoryIds,
    String? officialWebsiteUrl,
    String? summary,
    String? description,
    int? createdAt,
    int? updatedAt,
    int? userId,
    List<AIModelModel>? models,
    List<ProsConsModel>? prosCons,
  }) {
    return AIToolModel(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryIds: categoryIds ?? this.categoryIds,
      officialWebsiteUrl: officialWebsiteUrl ?? this.officialWebsiteUrl,
      summary: summary ?? this.summary,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
      models: models ?? this.models,
      prosCons: prosCons ?? this.prosCons,
    );
  }
}

