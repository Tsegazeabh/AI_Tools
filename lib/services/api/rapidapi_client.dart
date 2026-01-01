import 'base_api_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class RapidApiClient extends BaseApiClient {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  RapidApiClient({
    String? customBaseUrl,
    String? customApiKeyName,
  }) : super(
    baseUrl: customBaseUrl ?? 'https://api.rapidapi.com',
    apiKeyName: customApiKeyName ?? 'rapidapi',
  );

  Future<String?> getApiKey() async {
    if (apiKeyName == null) return null;
    return await _storage.read(key: 'api_key_$apiKeyName');
  }

  Future<List<Map<String, dynamic>>> fetchFromEndpoint(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      // RapidAPI requires X-RapidAPI-Key header
      final apiKey = await getApiKey();
      final requestHeaders = <String, String>{
        'X-RapidAPI-Key': apiKey ?? '',
        'X-RapidAPI-Host': _extractHost(endpoint),
      };

      if (headers != null) {
        requestHeaders.addAll(headers);
      }

      final response = await get(
        endpoint,
        queryParameters: queryParameters,
        headers: requestHeaders,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        } else if (data is Map) {
          // Try common response formats
          if (data['data'] != null) {
            return List<Map<String, dynamic>>.from(data['data']);
          } else if (data['results'] != null) {
            return List<Map<String, dynamic>>.from(data['results']);
          } else if (data['items'] != null) {
            return List<Map<String, dynamic>>.from(data['items']);
          }
        }
      }

      return [];
    } catch (e) {
      throw Exception('Failed to fetch from RapidAPI: $e');
    }
  }

  String _extractHost(String endpoint) {
    // Extract host from endpoint URL
    try {
      final uri = Uri.parse(endpoint);
      return uri.host;
    } catch (e) {
      // If parsing fails, try to extract from endpoint string
      final parts = endpoint.split('/');
      if (parts.length > 2) {
        return parts[2];
      }
      return 'api.rapidapi.com';
    }
  }
}

