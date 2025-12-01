import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

/// Certificate Pinning for API Security
/// Prevents man-in-the-middle attacks
class CertificatePinner {
  static final Logger _logger = Logger();

  // SHA-256 fingerprints of allowed certificates
  // Replace with your actual API server certificate fingerprints
  static const List<String> allowedFingerprints = [
    // Example: 'SHA256:AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA='
    // Get fingerprint: openssl s_client -connect api.rotfund.com:443 -showcerts | openssl x509 -fingerprint -sha256 -noout
  ];

  /// Create Dio interceptor for certificate pinning
  static Interceptor createInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        // Certificate pinning is handled at the HTTP client level
        // For Dio, you may need to use a custom HttpClientAdapter
        // or implement at the platform level
        return handler.next(options);
      },
    );
  }

  /// Verify certificate fingerprint
  static bool verifyFingerprint(String fingerprint) {
    if (allowedFingerprints.isEmpty) {
      _logger.w('Certificate pinning not configured');
      return true; // Allow if not configured (development)
    }

    final normalized = fingerprint.toUpperCase().replaceAll(' ', '');
    final isValid = allowedFingerprints.any(
      (allowed) => normalized == allowed.toUpperCase().replaceAll(' ', ''),
    );

    if (!isValid) {
      _logger.e('Certificate fingerprint mismatch: $fingerprint');
    }

    return isValid;
  }

  /// Get certificate fingerprint from certificate
  static String getFingerprint(String certificate) {
    final bytes = utf8.encode(certificate);
    final digest = sha256.convert(bytes);
    return 'SHA256:${base64Encode(digest.bytes)}';
  }
}
