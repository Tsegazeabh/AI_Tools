import '../../data/models/ai_tool_model.dart';
import '../../data/models/ai_model_model.dart';
import '../../data/models/pros_cons_model.dart';
import '../../data/repositories/category_repository.dart';

class JsonParser {
  final CategoryRepository _categoryRepository = CategoryRepository();

  Future<List<AIToolModel>> parseTools(
    List<Map<String, dynamic>> rawTools, {
    String? sourceName,
  }) async {
    final tools = <AIToolModel>[];
    final categories = await _categoryRepository.getAllCategories();

    for (var rawTool in rawTools) {
      try {
        final tool = await _parseTool(rawTool, categories, sourceName);
        if (tool != null) {
          tools.add(tool);
        }
      } catch (e) {
        // Skip invalid tools, log error
        continue;
      }
    }

    return tools;
  }

  Future<AIToolModel?> _parseTool(
    Map<String, dynamic> raw,
    List<dynamic> categories,
    String? sourceName,
  ) async {
    try {
      // Extract name (try multiple field names)
      final name = _extractString(raw, ['name', 'title', 'tool_name', 'toolName']);
      if (name == null || name.isEmpty) return null;

      // Extract URL (try multiple field names)
      final url = _extractString(raw, [
        'url',
        'website',
        'link',
        'official_website',
        'homepage',
        'website_url',
        'officialWebsiteUrl',
      ]);
      if (url == null || url.isEmpty) return null;

      // Extract categories - support both single and multiple
      List<int> categoryIds = [];
      
      // Try to get multiple categories first
      final categoriesData = raw['categories'] ?? 
                             raw['category_ids'] ??
                             raw['categoryIds'] ??
                             raw['tags'] ??
                             raw['types'];
      
      if (categoriesData is List) {
        for (var catData in categoriesData) {
          String? categoryName;
          if (catData is String) {
            categoryName = catData;
          } else if (catData is Map) {
            categoryName = _extractString(Map<String, dynamic>.from(catData), ['name', 'title', 'id']);
          }
          if (categoryName != null) {
            final catId = _findCategoryId(categoryName, categories);
            if (catId != null && !categoryIds.contains(catId)) {
              categoryIds.add(catId);
            }
          }
        }
      }
      
      // If no categories found, try single category field
      if (categoryIds.isEmpty) {
        final categoryName = _extractString(raw, [
          'category',
          'type',
          'tag',
          'category_name',
          'categoryName',
        ]);
        final categoryId = _findCategoryId(categoryName, categories);
        if (categoryId != null) {
          categoryIds.add(categoryId);
        }
      }

      // If still no category found, use a default
      if (categoryIds.isEmpty) {
        final defaultCategory = categories.firstWhere(
          (c) => c.name.toLowerCase() == 'text generation',
          orElse: () => categories.isNotEmpty ? categories.first : null,
        );
        if (defaultCategory?.id != null) {
          categoryIds.add(defaultCategory!.id!);
        }
      }

      if (categoryIds.isEmpty) return null;

      // Extract description/summary - try more variations
      final summary = _extractString(raw, [
        'summary',
        'short_description',
        'shortDescription',
        'short_desc',
        'brief',
        'overview',
        'tagline',
        'subtitle',
      ]);
      final description = _extractString(raw, [
        'description',
        'long_description',
        'longDescription',
        'about',
        'details',
        'full_description',
        'fullDescription',
        'content',
        'info',
        'text',
        'body',
        'article',
      ]);
      
      // If description is empty but summary exists, use summary as description
      final finalDescription = description ?? summary;

      // Extract models
      final models = _parseModels(raw);

      // Extract pros/cons
      final prosCons = _parseProsCons(raw);

      return AIToolModel(
        name: name,
        categoryId: categoryIds.isNotEmpty ? categoryIds.first : null, // For backward compatibility
        categoryIds: categoryIds,
        officialWebsiteUrl: url,
        summary: summary,
        description: finalDescription,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
        models: models.isNotEmpty ? models : null,
        prosCons: prosCons.isNotEmpty ? prosCons : null,
      );
    } catch (e) {
      return null;
    }
  }

  String? _extractString(Map<String, dynamic> map, List<String> keys) {
    for (var key in keys) {
      final value = map[key];
      if (value != null && value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }

  int? _findCategoryId(String? categoryName, List<dynamic> categories) {
    if (categoryName == null) return null;

    final normalized = categoryName.toLowerCase().trim();
    for (var category in categories) {
      if (category.name.toLowerCase() == normalized) {
        return category.id;
      }
    }

    // Try partial matches
    for (var category in categories) {
      if (normalized.contains(category.name.toLowerCase()) ||
          category.name.toLowerCase().contains(normalized)) {
        return category.id;
      }
    }

    return null;
  }

  List<AIModelModel> _parseModels(Map<String, dynamic> raw) {
    final models = <AIModelModel>[];

    // Try different field names - expanded list
    final modelsData = raw['models'] ?? 
                      raw['ai_models'] ?? 
                      raw['model'] ?? 
                      raw['model_name'] ??
                      raw['modelName'] ??
                      raw['ai_model'] ??
                      raw['aiModel'] ??
                      raw['model_used'] ??
                      raw['modelUsed'] ??
                      raw['underlying_model'] ??
                      raw['underlyingModel'] ??
                      raw['base_model'] ??
                      raw['baseModel'];

    if (modelsData is List) {
      for (var modelData in modelsData) {
        if (modelData is Map) {
          final modelMap = Map<String, dynamic>.from(modelData);
          final modelName = _extractString(modelMap, ['name', 'model_name', 'modelName', 'id']);
          if (modelName != null) {
            models.add(AIModelModel(
              toolId: 0,
              modelName: modelName,
              modelVersion: _extractString(modelMap, ['version', 'model_version', 'modelVersion']),
              description: _extractString(modelMap, ['description', 'desc']),
            ));
          }
        } else if (modelData is String) {
          models.add(AIModelModel(
            toolId: 0,
            modelName: modelData,
          ));
        }
      }
    } else if (modelsData is String) {
      // Single model as string
      models.add(AIModelModel(
        toolId: 0,
        modelName: modelsData,
      ));
    }

    return models;
  }

  List<ProsConsModel> _parseProsCons(Map<String, dynamic> raw) {
    final prosCons = <ProsConsModel>[];

    // Parse pros - try more field variations
    final prosData = raw['pros'] ?? 
                     raw['advantages'] ?? 
                     raw['benefits'] ??
                     raw['strengths'] ??
                     raw['positives'] ??
                     raw['good_points'] ??
                     raw['goodPoints'];
    if (prosData is List) {
      for (var pro in prosData) {
        if (pro is String && pro.trim().isNotEmpty) {
          prosCons.add(ProsConsModel(
            toolId: 0,
            type: ProsConsType.pro,
            content: pro.trim(),
          ));
        } else if (pro is Map) {
          final content = _extractString(Map<String, dynamic>.from(pro), ['text', 'content', 'description', 'name']);
          if (content != null) {
            prosCons.add(ProsConsModel(
              toolId: 0,
              type: ProsConsType.pro,
              content: content,
            ));
          }
        }
      }
    }

    // Parse cons - try more field variations
    final consData = raw['cons'] ?? 
                     raw['disadvantages'] ?? 
                     raw['limitations'] ??
                     raw['weaknesses'] ??
                     raw['negatives'] ??
                     raw['drawbacks'] ??
                     raw['bad_points'] ??
                     raw['badPoints'];
    if (consData is List) {
      for (var con in consData) {
        if (con is String && con.trim().isNotEmpty) {
          prosCons.add(ProsConsModel(
            toolId: 0,
            type: ProsConsType.con,
            content: con.trim(),
          ));
        } else if (con is Map) {
          final content = _extractString(Map<String, dynamic>.from(con), ['text', 'content', 'description', 'name']);
          if (content != null) {
            prosCons.add(ProsConsModel(
              toolId: 0,
              type: ProsConsType.con,
              content: content,
            ));
          }
        }
      }
    }

    return prosCons;
  }
}

