import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'device_security.dart';
import '../services/fraud_detection_service.dart';
import '../services/device_fingerprint_service.dart';

/// API Security Wrapper
/// Ensures all API requests meet security requirements
class ApiSecurity {
  static final Logger _logger = Logger();

  /// Secure API request wrapper
  /// Validates device security and signs requests
  static Future<Response<T>> secureRequest<T>({
    required Future<Response<T>> Function() request,
    required Map<String, dynamic> requestData,
    bool requireBiometric = false,
    bool checkDeviceSecurity = true,
  }) async {
    try {
      // Check device security
      if (checkDeviceSecurity) {
        final isCompromised = await DeviceSecurity.isDeviceCompromised();
        if (isCompromised) {
          _logger.e('Request blocked: Device is compromised');
          throw DioException(
            requestOptions: RequestOptions(path: ''),
            error: 'Device security check failed. Please use a secure device.',
            type: DioExceptionType.unknown,
          );
        }

        // Check debug mode in production
        if (DeviceSecurity.isDebugMode() && DeviceSecurity.isReleaseMode()) {
          _logger.w('App running in debug mode');
          // Optionally block or warn
        }
      }

      // Require biometric if needed
      if (requireBiometric) {
        final authenticated = await DeviceSecurity.requireBiometric(
          reason: 'Please authenticate to continue',
        );
        if (!authenticated) {
          throw DioException(
            requestOptions: RequestOptions(path: ''),
            error: 'Biometric authentication required',
            type: DioExceptionType.cancel,
          );
        }
      }

      // Verify device fingerprint
      final fingerprintValid =
          await DeviceFingerprintService.verifyFingerprint();
      if (!fingerprintValid) {
        _logger.w('Device fingerprint mismatch - proceeding with caution');
        // Log but don't block (may be legitimate device change)
      }

      // Request signing is handled by ApiClient interceptor
      // Make request
      return await request();
    } catch (e) {
      _logger.e('Secure request failed: $e');
      rethrow;
    }
  }

  /// Check transaction risk before processing
  static Future<bool> validateTransactionRisk({
    required String userId,
    required double amount,
    required String transactionType,
  }) async {
    try {
      final risk = await FraudDetectionService.checkTransactionRisk(
        userId: userId,
        amount: amount,
        transactionType: transactionType,
      );

      if (risk == FraudRisk.high) {
        _logger.w(
          'High-risk transaction detected: userId=$userId, amount=$amount, type=$transactionType',
        );
        return false; // Block high-risk transactions
      }

      return true;
    } catch (e) {
      _logger.e('Error validating transaction risk: $e');
      // Fail secure - block on error
      return false;
    }
  }

  /// Sanitize sensitive data from logs
  static Map<String, dynamic> sanitizeForLogging(Map<String, dynamic> data) {
    final sensitiveKeys = [
      'password',
      'token',
      'secret',
      'key',
      'creditCard',
      'cvv',
      'pin',
      'ssn',
      'accountNumber',
    ];

    final sanitized = Map<String, dynamic>.from(data);
    for (final key in sensitiveKeys) {
      if (sanitized.containsKey(key)) {
        sanitized[key] = '***REDACTED***';
      }
    }

    return sanitized;
  }
}
