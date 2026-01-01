import 'json_parser.dart';
import '../../data/models/ai_tool_model.dart';
import '../../data/models/ai_model_model.dart';
import '../../data/repositories/category_repository.dart';

class ApiResponseParser {
  final JsonParser _jsonParser = JsonParser();

  Future<List<AIToolModel>> parseApiResponse(
    dynamic response,
    String sourceName,
  ) async {
    try {
      List<Map<String, dynamic>> toolsList = [];

      if (response is List) {
        toolsList = List<Map<String, dynamic>>.from(response);
      } else if (response is Map) {
        // Try common response formats
        if (response['data'] != null) {
          final data = response['data'];
          if (data is List) {
            toolsList = List<Map<String, dynamic>>.from(data);
          }
        } else if (response['results'] != null) {
          final results = response['results'];
          if (results is List) {
            toolsList = List<Map<String, dynamic>>.from(results);
          }
        } else if (response['tools'] != null) {
          final tools = response['tools'];
          if (tools is List) {
            toolsList = List<Map<String, dynamic>>.from(tools);
          }
        } else if (response['items'] != null) {
          final items = response['items'];
          if (items is List) {
            toolsList = List<Map<String, dynamic>>.from(items);
          }
        } else {
          // Try to use the map itself as a single tool
          toolsList = [Map<String, dynamic>.from(response)];
        }
      }

      return await _jsonParser.parseTools(toolsList, sourceName: sourceName);
    } catch (e) {
      throw Exception('Failed to parse API response: $e');
    }
  }

  Future<List<AIToolModel>> parseHuggingFaceSpaces(
    List<Map<String, dynamic>> spaces,
  ) async {
    final tools = <AIToolModel>[];
    final categoryRepo = CategoryRepository();
    final categories = await categoryRepo.getAllCategories();
    final defaultCategoryId = categories.isNotEmpty ? categories.first.id : null;

    if (defaultCategoryId == null) return tools;

    for (var space in spaces) {
      try {
        final name = space['id']?.toString() ?? '';
        final url = 'https://huggingface.co/spaces/${space['id']}';
        final description = space['siblings']?.first?['rfilename']?.toString() ?? 
                           space['cardData']?['description']?.toString();

        if (name.isNotEmpty) {
          tools.add(AIToolModel(
            name: name,
            categoryId: defaultCategoryId,
            officialWebsiteUrl: url,
            summary: description,
            description: description,
            createdAt: DateTime.now().millisecondsSinceEpoch,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ));
        }
      } catch (e) {
        continue;
      }
    }

    return tools;
  }

  Future<List<AIToolModel>> parseHuggingFaceModels(
    List<Map<String, dynamic>> models,
  ) async {
    final tools = <AIToolModel>[];
    final categoryRepo = CategoryRepository();
    final categories = await categoryRepo.getAllCategories();
    final defaultCategoryId = categories.isNotEmpty ? categories.first.id : null;

    if (defaultCategoryId == null) return tools;

    for (var model in models) {
      try {
        final name = model['id']?.toString() ?? '';
        final url = 'https://huggingface.co/${model['id']}';
        final description = model['cardData']?['description']?.toString();

        if (name.isNotEmpty) {
          tools.add(AIToolModel(
            name: name,
            categoryId: defaultCategoryId,
            officialWebsiteUrl: url,
            summary: description,
            description: description,
            createdAt: DateTime.now().millisecondsSinceEpoch,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
            models: [
              AIModelModel(
                toolId: 0,
                modelName: name,
              ),
            ],
          ));
        }
      } catch (e) {
        continue;
      }
    }

    return tools;
  }
}

