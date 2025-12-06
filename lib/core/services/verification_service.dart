import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logger/logger.dart';
import '../utils/api_client.dart';

/// Verification Service - Handles email and phone verification
class VerificationService {
  static final Logger _logger = Logger();
  static final Dio _dio = Dio();

  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000';

  /// Send email verification code
  static Future<void> sendEmailVerification(String email) async {
    try {
      final token = await ApiClient.getToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await _dio.post(
        '$baseUrl/api/verification/email/send',
        data: {'email': email},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        _logger.i('Email verification code sent successfully');
      } else {
        throw Exception(
          response.data['error'] ?? 'Failed to send verification code',
        );
      }
    } catch (e) {
      _logger.e('Error sending email verification: $e');
      rethrow;
    }
  }

  /// Verify email with code
  static Future<void> verifyEmail(String email, String code) async {
    try {
      final token = await ApiClient.getToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await _dio.post(
        '$baseUrl/api/verification/email/verify',
        data: {'email': email, 'code': code},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        _logger.i('Email verified successfully');
      } else {
        throw Exception(response.data['error'] ?? 'Invalid verification code');
      }
    } catch (e) {
      _logger.e('Error verifying email: $e');
      rethrow;
    }
  }

  /// Send phone verification code
  static Future<void> sendPhoneVerification(String phoneNumber) async {
    try {
      final token = await ApiClient.getToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await _dio.post(
        '$baseUrl/api/verification/phone/send',
        data: {'phoneNumber': phoneNumber},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        _logger.i('Phone verification code sent successfully');
      } else {
        throw Exception(
          response.data['error'] ?? 'Failed to send verification code',
        );
      }
    } catch (e) {
      _logger.e('Error sending phone verification: $e');
      rethrow;
    }
  }

  /// Verify phone with code
  static Future<void> verifyPhone(String phoneNumber, String code) async {
    try {
      final token = await ApiClient.getToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await _dio.post(
        '$baseUrl/api/verification/phone/verify',
        data: {'phoneNumber': phoneNumber, 'code': code},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        _logger.i('Phone verified successfully');
      } else {
        throw Exception(response.data['error'] ?? 'Invalid verification code');
      }
    } catch (e) {
      _logger.e('Error verifying phone: $e');
      rethrow;
    }
  }
}
