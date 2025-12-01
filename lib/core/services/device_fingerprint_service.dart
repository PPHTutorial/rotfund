import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:logger/logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';

/// Device Fingerprinting Service - Creates unique device identifiers for security
class DeviceFingerprintService {
  static final Logger _logger = Logger();
  static final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  static String? _cachedFingerprint;

  /// Generate device fingerprint
  static Future<String> generateFingerprint() async {
    if (_cachedFingerprint != null) {
      return _cachedFingerprint!;
    }

    try {
      final deviceData = await _collectDeviceData();
      final fingerprintString = _createFingerprintString(deviceData);
      final fingerprint = _hashFingerprint(fingerprintString);

      _cachedFingerprint = fingerprint;

      // Try to store fingerprint, but don't fail if Firebase isn't ready
      // It will be stored later when user logs in
      _storeFingerprint(fingerprint).catchError((e) {
        // Silently handle - Firebase might not be initialized yet
        _logger.d('Fingerprint storage deferred: Firebase not ready');
      });

      _logger.i(
        'Device fingerprint generated: ${fingerprint.substring(0, 8)}...',
      );
      return fingerprint;
    } catch (e) {
      _logger.e('Error generating device fingerprint: $e');
      rethrow;
    }
  }

  /// Collect device-specific data
  static Future<Map<String, dynamic>> _collectDeviceData() async {
    final data = <String, dynamic>{};

    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        data['platform'] = 'android';
        data['manufacturer'] = androidInfo.manufacturer;
        data['model'] = androidInfo.model;
        data['brand'] = androidInfo.brand;
        data['device'] = androidInfo.device;
        data['product'] = androidInfo.product;
        data['hardware'] = androidInfo.hardware;
        data['androidId'] = androidInfo.id;
        data['version'] = androidInfo.version.sdkInt.toString();
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        data['platform'] = 'ios';
        data['name'] = iosInfo.name;
        data['model'] = iosInfo.model;
        data['systemName'] = iosInfo.systemName;
        data['systemVersion'] = iosInfo.systemVersion;
        data['identifierForVendor'] = iosInfo.identifierForVendor;
      }

      // App information
      final packageInfo = await PackageInfo.fromPlatform();
      data['appName'] = packageInfo.appName;
      data['packageName'] = packageInfo.packageName;
      data['version'] = packageInfo.version;
      data['buildNumber'] = packageInfo.buildNumber;

      // Connectivity
      final connectivityResult = await Connectivity().checkConnectivity();
      data['connectivity'] = connectivityResult.toString();

      return data;
    } catch (e) {
      _logger.e('Error collecting device data: $e');
      return data;
    }
  }

  /// Create fingerprint string from device data
  static String _createFingerprintString(Map<String, dynamic> deviceData) {
    final parts = <String>[];

    // Add stable identifiers
    if (Platform.isAndroid) {
      parts.add(deviceData['androidId'] ?? '');
      parts.add(deviceData['manufacturer'] ?? '');
      parts.add(deviceData['model'] ?? '');
    } else if (Platform.isIOS) {
      parts.add(deviceData['identifierForVendor'] ?? '');
      parts.add(deviceData['model'] ?? '');
    }

    parts.add(deviceData['packageName'] ?? '');
    parts.add(deviceData['version'] ?? '');

    return parts.join('|');
  }

  /// Hash fingerprint for privacy
  static String _hashFingerprint(String fingerprintString) {
    final bytes = utf8.encode(fingerprintString);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Store fingerprint in Firestore
  static Future<void> _storeFingerprint(String fingerprint) async {
    try {
      // Check if Firebase is initialized
      if (Firebase.apps.isEmpty) {
        return; // Silently skip - Firebase not ready
      }

      // Safely check for user without throwing errors
      User? user;
      try {
        user = FirebaseService.auth.currentUser;
      } catch (e) {
        // Firebase services not ready yet
        return;
      }

      if (user == null) {
        return; // No user logged in yet
      }

      // Try to store fingerprint
      try {
        await FirebaseService.firestore
            .collection('device_fingerprints')
            .doc(user.uid)
            .set({
              'fingerprint': fingerprint,
              'deviceData': await _collectDeviceData(),
              'lastSeen': DateTime.now().toIso8601String(),
              'updatedAt': DateTime.now().toIso8601String(),
            }, SetOptions(merge: true));
      } catch (e) {
        // Firestore might not be ready, silently fail
        return;
      }
    } catch (e) {
      // Silently handle all errors - fingerprint storage is optional
      // It will be stored later when Firebase is ready and user logs in
    }
  }

  /// Verify device fingerprint matches stored one
  static Future<bool> verifyFingerprint() async {
    try {
      final currentFingerprint = await generateFingerprint();
      final user = FirebaseService.auth.currentUser;
      if (user == null) return false;

      final doc = await FirebaseService.firestore
          .collection('device_fingerprints')
          .doc(user.uid)
          .get();

      if (!doc.exists) {
        // First time, store it
        await _storeFingerprint(currentFingerprint);
        return true;
      }

      final storedFingerprint = doc.data()?['fingerprint'] as String?;
      final matches = storedFingerprint == currentFingerprint;

      if (matches) {
        // Update last seen
        await FirebaseService.firestore
            .collection('device_fingerprints')
            .doc(user.uid)
            .update({'lastSeen': DateTime.now().toIso8601String()});
      } else {
        _logger.w('Device fingerprint mismatch detected');
        // Log suspicious activity
        await _logSuspiciousActivity('fingerprint_mismatch', {
          'stored': storedFingerprint?.substring(0, 8),
          'current': currentFingerprint.substring(0, 8),
        });
      }

      return matches;
    } catch (e) {
      _logger.e('Error verifying device fingerprint: $e');
      return false;
    }
  }

  /// Log suspicious activity
  static Future<void> _logSuspiciousActivity(
    String type,
    Map<String, dynamic> data,
  ) async {
    try {
      final user = FirebaseService.auth.currentUser;
      if (user == null) return;

      await FirebaseService.firestore.collection('security_events').add({
        'userId': user.uid,
        'type': type,
        'data': data,
        'timestamp': DateTime.now().toIso8601String(),
        'ipAddress': 'unknown', // Would need to get from backend
      });
    } catch (e) {
      _logger.e('Error logging suspicious activity: $e');
    }
  }

  /// Get device info for display
  static Future<Map<String, dynamic>> getDeviceInfo() async {
    return await _collectDeviceData();
  }
}
