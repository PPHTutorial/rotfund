import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Security utilities for encryption, hashing, and secure storage
class SecurityUtils {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  /// Hash a string using SHA-256
  static String hashString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Encrypt sensitive data
  static String encryptData(String data, String key) {
    final encryptionKey = encrypt.Key.fromBase64(key);
    final iv = encrypt.IV.fromLength(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(encryptionKey));
    final encrypted = encrypter.encrypt(data, iv: iv);
    return '${iv.base64}:${encrypted.base64}';
  }

  /// Decrypt sensitive data
  static String decryptData(String encryptedData, String key) {
    final parts = encryptedData.split(':');
    final iv = encrypt.IV.fromBase64(parts[0]);
    final encrypted = encrypt.Encrypted.fromBase64(parts[1]);
    final encryptionKey = encrypt.Key.fromBase64(key);
    final encrypter = encrypt.Encrypter(encrypt.AES(encryptionKey));
    return encrypter.decrypt(encrypted, iv: iv);
  }

  /// Store secure data
  static Future<void> storeSecure(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  /// Retrieve secure data
  static Future<String?> getSecure(String key) async {
    return await _storage.read(key: key);
  }

  /// Delete secure data
  static Future<void> deleteSecure(String key) async {
    await _storage.delete(key: key);
  }

  /// Clear all secure data
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  /// Validate email format
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  /// Validate phone number format
  static bool isValidPhone(String phone) {
    final phoneRegex = RegExp(r'^\+?[1-9]\d{1,14}$');
    return phoneRegex.hasMatch(phone);
  }

  /// Generate secure random string
  static String generateSecureRandom(int length) {
    final key = encrypt.Key.fromSecureRandom(length);
    return key.base64;
  }

  /// Mask sensitive data (e.g., card numbers, phone numbers)
  static String maskSensitiveData(String data, {int visibleChars = 4}) {
    if (data.length <= visibleChars) return data;
    final masked = '*' * (data.length - visibleChars);
    return masked + data.substring(data.length - visibleChars);
  }
}
