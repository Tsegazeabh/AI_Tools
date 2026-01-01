import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class BaseApiClient {
  late final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final String baseUrl;
  final String? apiKeyName;

  BaseApiClient({
    required this.baseUrl,
    this.apiKeyName,
    Duration? connectTimeout,
    Duration? receiveTimeout,
  }) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: connectTimeout ?? const Duration(seconds: 30),
      receiveTimeout: receiveTimeout ?? const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  Future<String?> _getApiKey() async {
    if (apiKeyName == null) return null;
    return await _storage.read(key: 'api_key_$apiKeyName');
  }

  Future<void> setApiKey(String key) async {
    if (apiKeyName != null) {
      await _storage.write(key: 'api_key_$apiKeyName', value: key);
    }
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    bool requireAuth = false,
  }) async {
    final requestHeaders = <String, String>{};
    
    if (requireAuth && apiKeyName != null) {
      final apiKey = await _getApiKey();
      if (apiKey != null) {
        requestHeaders['Authorization'] = 'Bearer $apiKey';
      }
    }
    
    if (headers != null) {
      requestHeaders.addAll(headers);
    }

    try {
      return await _dio.get(
        path,
        queryParameters: queryParameters,
        options: Options(headers: requestHeaders),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    bool requireAuth = false,
  }) async {
    final requestHeaders = <String, String>{};
    
    if (requireAuth && apiKeyName != null) {
      final apiKey = await _getApiKey();
      if (apiKey != null) {
        requestHeaders['Authorization'] = 'Bearer $apiKey';
      }
    }
    
    if (headers != null) {
      requestHeaders.addAll(headers);
    }

    try {
      return await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: requestHeaders),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException error) {
    if (error.response != null) {
      return Exception(
        'API Error: ${error.response?.statusCode} - ${error.response?.statusMessage}',
      );
    } else if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return Exception('Connection timeout. Please check your internet connection.');
    } else {
      return Exception('Network error: ${error.message}');
    }
  }
}


