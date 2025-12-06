import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logger/logger.dart';

/// Phone Validation Service - Checks if phone number is available
class PhoneValidationService {
  static final Logger _logger = Logger();
  static final Dio _dio = Dio();

  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000';

  /// Check if phone number is available
  static Future<bool> checkPhoneAvailability(String phoneNumber) async {
    try {
      final response = await _dio.post(
        '$baseUrl/api/auth/check-phone',
        data: {'phoneNumber': phoneNumber},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['available'] == true;
      } else {
        _logger.w('Phone availability check failed: ${response.data}');
        return false;
      }
    } catch (e) {
      _logger.e('Error checking phone availability: $e');
      // On error, assume phone is not available to be safe
      return false;
    }
  }
}
