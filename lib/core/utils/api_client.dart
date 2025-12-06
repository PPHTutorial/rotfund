import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logger/logger.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// API Client for making HTTP requests to the backend
class ApiClient {
  static final Logger _logger = Logger();
  static final Dio _dio = Dio();
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000';

  /// Initialize API client
  static void initialize() {
    _dio.options.baseUrl = baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    _dio.options.headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    _logger.i('baseUrl: $baseUrl');

    // Validate base URL in production
    if (baseUrl.contains('localhost') || baseUrl.contains('127.0.0.1')) {
      if (const bool.fromEnvironment('dart.vm.product')) {
        _logger.e('Production build using localhost API - security risk!');
      }
    }

    // Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token
          final token = await _storage.read(key: 'auth_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          _logger.d('Request: ${options.method} ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          _logger.d(
            'Response: ${response.statusCode} ${response.requestOptions.path}',
          );
          return handler.next(response);
        },
        onError: (error, handler) {
          _logger.e(
            'Error: ${error.response?.statusCode} ${error.requestOptions.path}',
          );
          return handler.next(error);
        },
      ),
    );
  }

  /// GET request
  static Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      _logger.e('GET error: $e');
      rethrow;
    }
  }

  /// POST request
  static Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      _logger.e('POST error: $e');
      rethrow;
    }
  }

  /// PUT request
  static Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      _logger.e('PUT error: $e');
      rethrow;
    }
  }

  /// DELETE request
  static Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      _logger.e('DELETE error: $e');
      rethrow;
    }
  }

  /// Save auth token
  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  /// Get auth token
  static Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  /// Clear auth token
  static Future<void> clearToken() async {
    await _storage.delete(key: 'auth_token');
  }

  /// Handle API errors
  static String getErrorMessage(dynamic error) {
    // If error is already a string, clean Firebase error codes if present
    if (error is String) {
      return _cleanFirebaseErrorMessage(error);
    }

    // Handle Firebase Auth exceptions
    if (error is FirebaseAuthException) {
      // Firebase provides user-friendly messages in the message property
      // Remove any error code prefixes if present
      final message = error.message ?? error.code;
      return _cleanFirebaseErrorMessage(message);
    }

    // Handle Firebase exceptions
    if (error is FirebaseException) {
      final message = error.message ?? error.code;
      return _cleanFirebaseErrorMessage(message);
    }

    if (error is DioException) {
      if (error.response != null) {
        final data = error.response?.data;
        if (data is Map && data.containsKey('message')) {
          return data['message'] as String;
        }
        if (data is Map && data.containsKey('error')) {
          return data['error'] as String;
        }
        final statusCode = error.response?.statusCode;
        if (statusCode == 400) {
          return 'Invalid request. Please check your input.';
        } else if (statusCode == 401) {
          return 'Authentication failed. Please sign in again.';
        } else if (statusCode == 403) {
          return 'You do not have permission to perform this action.';
        } else if (statusCode == 404) {
          return 'The requested resource was not found.';
        } else if (statusCode == 409) {
          return 'This resource already exists.';
        } else if (statusCode == 422) {
          return 'Validation failed. Please check your input.';
        } else if (statusCode == 429) {
          return 'Too many requests. Please try again later.';
        } else if (statusCode != null && statusCode >= 500) {
          return 'Server error. Please try again later.';
        }
        return 'Server error: $statusCode';
      } else if (error.type == DioExceptionType.connectionTimeout) {
        return 'Connection timeout. Please check your internet connection.';
      } else if (error.type == DioExceptionType.receiveTimeout) {
        return 'Request timeout. Please try again.';
      } else if (error.type == DioExceptionType.connectionError) {
        return 'Unable to connect to server. Please check your internet connection.';
      } else {
        return 'Network error. Please check your connection.';
      }
    }

    // Handle Exception objects
    if (error is Exception) {
      final errorString = error.toString().replaceFirst('Exception: ', '');
      return _cleanFirebaseErrorMessage(errorString);
    }

    return 'An unexpected error occurred';
  }

  /// Clean Firebase error messages by removing error codes in brackets
  /// Example: "[firebase_auth/email-already-in-use] The email address is already in use"
  /// Returns: "The email address is already in use"
  static String _cleanFirebaseErrorMessage(String message) {
    if (message.isEmpty) return message;

    // Pattern to match error codes in brackets at the start: [firebase_auth/...] or [auth/...]
    final bracketPattern = RegExp(r'^\[[^\]]+\]\s*');

    // Remove error code prefix if present
    String cleaned = message.replaceFirst(bracketPattern, '');

    // Also handle cases where error code might be in the middle or end
    // Pattern: [firebase_auth/...] anywhere in the string
    cleaned = cleaned.replaceAll(RegExp(r'\[[^\]]+\]'), '');

    // Clean up any extra whitespace
    cleaned = cleaned.trim();

    // If message becomes empty after cleaning, return original
    if (cleaned.isEmpty) {
      return message;
    }

    return cleaned;
  }
}
