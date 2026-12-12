/// CricScore Production — API Client
/// Base HTTP client with timeout, retry, and error handling.

import 'dart:convert';
import 'package:http/http.dart' as http;

/// Custom exception for API errors
class ApiException implements Exception {
  final int? statusCode;
  final String message;

  ApiException({this.statusCode, required this.message});

  @override
  String toString() => 'ApiException(statusCode: $statusCode, message: $message)';
}

/// Result wrapper for API calls
class ApiResult<T> {
  final T? data;
  final ApiException? error;

  const ApiResult._({this.data, this.error});

  factory ApiResult.success(T data) => ApiResult._(data: data);
  factory ApiResult.failure(ApiException error) => ApiResult._(error: error);

  bool get isSuccess => error == null;
  bool get isFailure => error != null;
}

/// HTTP client with retry logic and proper error handling
class ApiClient {
  static const Duration defaultTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  final http.Client _client;
  final String baseUrl;

  ApiClient({http.Client? client, required this.baseUrl})
      : _client = client ?? http.Client();

  /// GET request with retry logic
  Future<ApiResult<Map<String, dynamic>>> get(
    String path, {
    Map<String, String>? headers,
    Duration? timeout,
    int? retries,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final requestHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      ...?headers,
    };

    int attempt = 0;
    final maxAttempts = (retries ?? maxRetries) + 1;

    while (attempt < maxAttempts) {
      attempt++;
      try {
        final response = await _client
            .get(uri, headers: requestHeaders)
            .timeout(timeout ?? defaultTimeout);

        if (response.statusCode >= 200 && response.statusCode < 300) {
          final body = jsonDecode(response.body) as Map<String, dynamic>;
          return ApiResult.success(body);
        }

        // Non-retryable client errors
        if (response.statusCode >= 400 && response.statusCode < 500) {
          return ApiResult.failure(ApiException(
            statusCode: response.statusCode,
            message: 'Client error: ${response.statusCode}',
          ));
        }

        // Server errors - retry
        if (attempt < maxAttempts) {
          await Future.delayed(retryDelay);
          continue;
        }

        return ApiResult.failure(ApiException(
          statusCode: response.statusCode,
          message: 'Server error: ${response.statusCode}',
        ));
      } on ApiException {
        rethrow;
      } on Exception catch (e) {
        if (attempt < maxAttempts) {
          await Future.delayed(retryDelay);
          continue;
        }
        return ApiResult.failure(ApiException(
          message: 'Network error: $e',
        ));
      }
    }

    return ApiResult.failure(ApiException(
      message: 'Request failed after $maxAttempts attempts',
    ));
  }

  void dispose() {
    _client.close();
  }
}
