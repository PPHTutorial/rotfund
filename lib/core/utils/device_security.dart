import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:local_auth/local_auth.dart';

/// Device Security Checks
/// Detects root/jailbreak and enforces security policies
class DeviceSecurity {
  static final Logger _logger = Logger();
  static final LocalAuthentication _localAuth = LocalAuthentication();

  /// Check if device is rooted/jailbroken
  static Future<bool> isDeviceCompromised() async {
    try {
      if (Platform.isAndroid) {
        return await _checkAndroidRoot();
      } else if (Platform.isIOS) {
        return await _checkIOSJailbreak();
      }
      return false;
    } catch (e) {
      _logger.e('Error checking device security: $e');
      // Fail secure - assume compromised if check fails
      return true;
    }
  }

  /// Check Android root
  static Future<bool> _checkAndroidRoot() async {
    try {
      // Check for common root indicators
      final rootIndicators = [
        '/system/app/Superuser.apk',
        '/sbin/su',
        '/system/bin/su',
        '/system/xbin/su',
        '/data/local/xbin/su',
        '/data/local/bin/su',
        '/system/sd/xbin/su',
        '/system/bin/failsafe/su',
        '/data/local/su',
        '/su/bin/su',
      ];

      for (final path in rootIndicators) {
        final file = File(path);
        if (await file.exists()) {
          _logger.w('Root indicator found: $path');
          return true;
        }
      }

      // Check for test-keys (indicates custom ROM)
      try {
        final buildTags = await _getBuildTags();
        if (buildTags.contains('test-keys')) {
          _logger.w('Test keys detected in build tags');
          return true;
        }
      } catch (e) {
        // Ignore errors
      }

      return false;
    } catch (e) {
      _logger.e('Error checking Android root: $e');
      return false;
    }
  }

  /// Check iOS jailbreak
  static Future<bool> _checkIOSJailbreak() async {
    try {
      // Check for common jailbreak indicators
      final jailbreakPaths = [
        '/Applications/Cydia.app',
        '/Library/MobileSubstrate/MobileSubstrate.dylib',
        '/bin/bash',
        '/usr/sbin/sshd',
        '/etc/apt',
        '/private/var/lib/apt/',
        '/private/var/lib/cydia',
        '/private/var/mobile/Library/SBSettings/Themes',
        '/private/var/tmp/cydia.log',
        '/Applications/MxTube.app',
        '/Applications/RockApp.app',
        '/Applications/Icy.app',
        '/usr/libexec/ssh-keysign',
        '/Applications/WinterBoard.app',
        '/Applications/SBSettings.app',
        '/Applications/MobileTerminal.app',
        '/Applications/IntelliScreen.app',
        '/Applications/FakeCarrier.app',
        '/Library/MobileSubstrate/DynamicLibraries/Veency.plist',
        '/Library/MobileSubstrate/DynamicLibraries/LiveClock.plist',
        '/private/var/lib/dpkg/info/openssh.list',
        '/private/var/lib/dpkg/info/openssh.postinst',
        '/private/var/lib/dpkg/info/openssh.prerm',
        '/private/var/lib/dpkg/info/openssh.postrm',
      ];

      for (final path in jailbreakPaths) {
        final file = File(path);
        if (await file.exists()) {
          _logger.w('Jailbreak indicator found: $path');
          return true;
        }
      }

      // Check if app can access restricted paths
      try {
        final testFile = File('/private/jailbreak.txt');
        await testFile.writeAsString('test');
        await testFile.delete();
        _logger.w('Can write to restricted path - device may be jailbroken');
        return true;
      } catch (e) {
        // Normal - cannot write to restricted path
      }

      return false;
    } catch (e) {
      _logger.e('Error checking iOS jailbreak: $e');
      return false;
    }
  }

  /// Get Android build tags
  static Future<String> _getBuildTags() async {
    // This would require platform channels to access Android system properties
    // For now, return empty string
    return '';
  }

  /// Check if biometric authentication is available
  static Future<bool> isBiometricAvailable() async {
    try {
      return await _localAuth.canCheckBiometrics ||
          await _localAuth.isDeviceSupported();
    } catch (e) {
      _logger.e('Error checking biometric availability: $e');
      return false;
    }
  }

  /// Require biometric authentication
  static Future<bool> requireBiometric({
    String reason = 'Please authenticate to continue',
  }) async {
    try {
      final isAvailable = await isBiometricAvailable();
      if (!isAvailable) {
        _logger.w('Biometric authentication not available');
        return false;
      }

      return await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (e) {
      _logger.e('Error during biometric authentication: $e');
      return false;
    }
  }

  /// Check if running in debug mode
  static bool isDebugMode() {
    return kDebugMode;
  }

  /// Check if running in release mode
  static bool isReleaseMode() {
    return kReleaseMode;
  }

  /// Enforce release mode for production
  static bool enforceReleaseMode() {
    if (kDebugMode) {
      _logger.e('App is running in debug mode - security risk');
      return false;
    }
    return true;
  }
}
