import 'base_api_client.dart';

class AIToolsApiClient extends BaseApiClient {
  AIToolsApiClient() : super(baseUrl: 'https://ai.tools');

  Future<List<Map<String, dynamic>>> fetchTools({
    int limit = 100,
    int offset = 0,
  }) async {
    try {
      // Try common API endpoints
      final endpoints = [
        '/api/tools',
        '/api/v1/tools',
        '/tools.json',
        '/api',
      ];

      for (final endpoint in endpoints) {
        try {
          final response = await get(
            endpoint,
            queryParameters: {
              'limit': limit,
              'offset': offset,
            },
          );

          if (response.statusCode == 200) {
            final data = response.data;
            
            // Handle different response formats
            if (data is List) {
              return List<Map<String, dynamic>>.from(data);
            } else if (data is Map) {
              // Try common keys
              if (data['tools'] != null) {
                return List<Map<String, dynamic>>.from(data['tools']);
              } else if (data['data'] != null) {
                return List<Map<String, dynamic>>.from(data['data']);
              } else if (data['results'] != null) {
                return List<Map<String, dynamic>>.from(data['results']);
              }
            }
          }
        } catch (e) {
          // Try next endpoint
          continue;
        }
      }

      return [];
    } catch (e) {
      throw Exception('Failed to fetch from ai.tools: $e');
    }
  }

  Future<List<Map<String, dynamic>>> searchTools(String query) async {
    try {
      final response = await get(
        '/api/search',
        queryParameters: {'q': query},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        } else if (data is Map && data['results'] != null) {
          return List<Map<String, dynamic>>.from(data['results']);
        }
      }

      return [];
    } catch (e) {
      throw Exception('Failed to search ai.tools: $e');
    }
  }
}

