import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// SMS Service using Nalo Solutions
class SMSService {
  static final Logger _logger = Logger();
  static final Dio _dio = Dio();

  // Nalo Solutions API configuration
  static String get apiKey => dotenv.env['NALO_API_KEY'] ?? '';
  static String get senderId => dotenv.env['NALO_SENDER_ID'] ?? 'ROTFUND';
  static String get baseUrl =>
      dotenv.env['NALO_BASE_URL'] ?? 'https://api.nalosolutions.com';

  /// Send SMS
  static Future<bool> sendSMS({
    required String phoneNumber,
    required String message,
  }) async {
    try {
      final response = await _dio.post(
        '$baseUrl/sms/send',
        data: {
          'api_key': apiKey,
          'sender_id': senderId,
          'phone_number': phoneNumber,
          'message': message,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        _logger.i('SMS sent successfully to $phoneNumber');
        return true;
      } else {
        _logger.w('Failed to send SMS: ${response.statusMessage}');
        return false;
      }
    } catch (e) {
      _logger.e('Error sending SMS: $e');
      return false;
    }
  }

  /// Send OTP SMS
  static Future<bool> sendOTP({
    required String phoneNumber,
    required String otp,
  }) async {
    final message =
        'Your Rotfund OTP is: $otp. Valid for 5 minutes. Do not share this code.';
    return await sendSMS(phoneNumber: phoneNumber, message: message);
  }

  /// Send transaction notification SMS
  static Future<bool> sendTransactionNotification({
    required String phoneNumber,
    required String transactionType,
    required String amount,
    required String currency,
    required String transactionId,
  }) async {
    final message =
        'Rotfund: $transactionType of $amount $currency completed. '
        'Transaction ID: $transactionId. Thank you for using Rotfund.';
    return await sendSMS(phoneNumber: phoneNumber, message: message);
  }

  /// Send KYC verification SMS
  static Future<bool> sendKYCVerificationSMS({
    required String phoneNumber,
    required bool isApproved,
  }) async {
    final status = isApproved ? 'approved' : 'rejected';
    final message =
        'Rotfund: Your KYC verification has been $status. '
        'Please check your app for more details.';
    return await sendSMS(phoneNumber: phoneNumber, message: message);
  }
}
