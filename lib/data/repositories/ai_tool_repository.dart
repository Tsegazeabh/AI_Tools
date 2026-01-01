import '../local/dao/ai_tool_dao.dart';
import '../models/ai_tool_model.dart';
import '../models/ai_model_model.dart';
import '../models/pros_cons_model.dart';

class AIToolRepository {
  final AIToolDao _aiToolDao = AIToolDao();

  Future<int> createTool({
    required String name,
    int? categoryId, // Deprecated, use categoryIds
    List<int>? categoryIds,
    required String officialWebsiteUrl,
    String? summary,
    String? description,
    int? userId,
    List<AIModelModel>? models,
    List<ProsConsModel>? prosCons,
  }) async {
    // Support both old and new API
    final finalCategoryIds = categoryIds ?? (categoryId != null ? [categoryId] : []);
    
    final tool = AIToolModel(
      name: name,
      categoryId: categoryId,
      categoryIds: finalCategoryIds,
      officialWebsiteUrl: officialWebsiteUrl,
      summary: summary,
      description: description,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      userId: userId,
      models: models,
      prosCons: prosCons,
    );

    return await _aiToolDao.insert(tool);
  }

  Future<List<AIToolModel>> getAllTools({
    int? categoryId,
    int? userId,
    String? searchQuery,
  }) async {
    return await _aiToolDao.findAll(
      categoryId: categoryId,
      userId: userId,
      searchQuery: searchQuery,
    );
  }

  Future<AIToolModel?> getToolById(int id) async {
    return await _aiToolDao.findById(id);
  }

  Future<bool> updateTool(AIToolModel tool) async {
    final updatedTool = tool.copyWith(
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    final count = await _aiToolDao.update(updatedTool);
    return count > 0;
  }

  Future<bool> deleteTool(int id) async {
    final count = await _aiToolDao.delete(id);
    return count > 0;
  }
}

