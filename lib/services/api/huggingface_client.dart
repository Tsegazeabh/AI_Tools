import 'base_api_client.dart';

class HuggingFaceClient extends BaseApiClient {
  HuggingFaceClient() : super(
    baseUrl: 'https://huggingface.co/api',
    apiKeyName: 'huggingface',
  );

  Future<List<Map<String, dynamic>>> fetchSpaces({
    int limit = 50,
    String? search,
    List<String>? tags,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'limit': limit,
      };

      if (search != null) {
        queryParams['search'] = search;
      }

      if (tags != null && tags.isNotEmpty) {
        queryParams['tags'] = tags.join(',');
      }

      final response = await get(
        '/spaces',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        }
      }

      return [];
    } catch (e) {
      throw Exception('Failed to fetch Hugging Face spaces: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchModels({
    int limit = 50,
    String? search,
    List<String>? tags,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'limit': limit,
      };

      if (search != null) {
        queryParams['search'] = search;
      }

      if (tags != null && tags.isNotEmpty) {
        queryParams['tags'] = tags.join(',');
      }

      final response = await get(
        '/models',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          // Filter for tool-related models
          return List<Map<String, dynamic>>.from(data)
              .where((model) {
                final tags = model['tags'] as List?;
                return tags?.any((tag) => 
                  ['tool', 'ai-tool', 'assistant'].contains(tag.toString().toLowerCase())
                ) ?? false;
              })
              .toList();
        }
      }

      return [];
    } catch (e) {
      throw Exception('Failed to fetch Hugging Face models: $e');
    }
  }
}


