import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logger/logger.dart';

/// Request Signing Utility
/// Signs requests to prevent tampering
class RequestSigner {
  static final Logger _logger = Logger();

  static String get _signingSecret =>
      dotenv.env['REQUEST_SIGNING_SECRET'] ?? '';

  /// Sign request data
  static String signRequest(Map<String, dynamic> data, int timestamp) {
    if (_signingSecret.isEmpty) {
      _logger.w('Request signing secret not configured');
      return '';
    }

    final payload = jsonEncode(data) + timestamp.toString();
    final key = utf8.encode(_signingSecret);
    final bytes = utf8.encode(payload);

    // Create HMAC-SHA256
    // Hmac constructor: Hmac(Hash hash, List<int> secretKey)
    final hmacSha256 = Hmac(sha256, key);
    final digest = hmacSha256.convert(bytes);

    return digest.toString();
  }

  /// Verify request signature
  static bool verifyRequest(
    Map<String, dynamic> data,
    int timestamp,
    String signature, {
    int maxAge = 300000, // 5 minutes
  }) {
    if (_signingSecret.isEmpty) {
      return true; // Skip verification if not configured
    }

    // Check timestamp freshness
    final now = DateTime.now().millisecondsSinceEpoch;
    if ((now - timestamp).abs() > maxAge) {
      _logger.w(
        'Request timestamp too old or in future: timestamp=$timestamp, now=$now, diff=${(now - timestamp).abs()}',
      );
      return false;
    }

    // Verify signature
    final expectedSignature = signRequest(data, timestamp);
    final isValid = _constantTimeCompare(signature, expectedSignature);

    if (!isValid) {
      _logger.w('Request signature verification failed');
    }

    return isValid;
  }

  /// Constant-time string comparison to prevent timing attacks
  static bool _constantTimeCompare(String a, String b) {
    if (a.length != b.length) {
      return false;
    }

    int result = 0;
    for (int i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }

  /// Add signature headers to request
  static Map<String, String> getSignatureHeaders(Map<String, dynamic> data) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final signature = signRequest(data, timestamp);

    return {
      'X-Request-Signature': signature,
      'X-Request-Timestamp': timestamp.toString(),
    };
  }
}
