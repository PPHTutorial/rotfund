import 'package:flutter/services.dart';

/// Phone number formatter utility for E.164 format
class PhoneFormatter {
  /// Format phone number to E.164 format
  /// E.164 format: +[country code][number] (e.g., +233123456789)
  /// Removes leading 0 after country code (common in many countries)
  static String formatToE164(String phoneNumber, String? countryCode) {
    // Remove all non-digit characters
    String digits = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');

    // If country code is provided
    if (countryCode != null && countryCode.isNotEmpty) {
      final cleanCountryCode = countryCode.replaceAll(RegExp(r'[^\d]'), '');

      // Check if number already starts with country code
      if (digits.startsWith(cleanCountryCode)) {
        // Remove country code to get the local number
        digits = digits.substring(cleanCountryCode.length);
        // Remove any leading zeros from the local number
        digits = digits.replaceFirst(RegExp(r'^0+'), '');
        // Re-add country code
        digits = '$cleanCountryCode$digits';
      } else {
        // Number doesn't start with country code
        // Remove leading zeros (common in local format like 0240841448)
        digits = digits.replaceFirst(RegExp(r'^0+'), '');
        // Add country code
        digits = '$cleanCountryCode$digits';
      }

      // Add + prefix
      return '+$digits';
    }

    // If no country code, remove leading zeros and add + if not present
    digits = digits.replaceFirst(RegExp(r'^0+'), '');
    if (!digits.startsWith('+')) {
      return '+$digits';
    }

    return digits;
  }

  /// Validate E.164 format
  /// E.164: + followed by 1-15 digits
  static bool isValidE164(String phoneNumber) {
    final regex = RegExp(r'^\+[1-9]\d{1,14}$');
    return regex.hasMatch(phoneNumber);
  }

  /// Extract country code from E.164 number
  static String? extractCountryCode(String e164Number) {
    if (!e164Number.startsWith('+')) return null;

    // Common country codes (1-3 digits)
    final match = RegExp(
      r'^\+(1|2[07-9]|3[0-9]|4[0-9]|5[0-9]|6[0-9]|7[0-9]|8[0-9]|9[0-9]|2[1-6])',
    ).firstMatch(e164Number);
    return match?.group(0);
  }

  /// Format phone number for display (with spaces)
  static String formatForDisplay(String e164Number) {
    if (!e164Number.startsWith('+')) return e164Number;

    final digits = e164Number.substring(1);

    // Format based on length
    if (digits.length <= 3) {
      return e164Number;
    } else if (digits.length <= 7) {
      return '+${digits.substring(0, 3)} ${digits.substring(3)}';
    } else if (digits.length <= 10) {
      return '+${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6)}';
    } else {
      return '+${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6, 10)} ${digits.substring(10)}';
    }
  }

  /// Text input formatter for E.164 phone numbers
  static TextInputFormatter e164Formatter(String? countryCode) {
    return _E164InputFormatter(countryCode);
  }
}

class _E164InputFormatter extends TextInputFormatter {
  final String? countryCode;

  _E164InputFormatter(this.countryCode);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text;

    // Remove all non-digit characters except +
    text = text.replaceAll(RegExp(r'[^\d+]'), '');

    // Extract digits (remove + if present)
    String digits = text.startsWith('+') ? text.substring(1) : text;

    // If country code is provided
    if (countryCode != null && countryCode!.isNotEmpty) {
      final code = countryCode!.replaceAll(RegExp(r'[^\d]'), '');

      // Check if digits already start with country code
      if (digits.startsWith(code)) {
        // Remove country code to get local number
        String localNumber = digits.substring(code.length);
        // Remove leading zero(s) - this is the key fix
        localNumber = localNumber.replaceFirst(RegExp(r'^0+'), '');
        // Reconstruct with country code
        digits = '$code$localNumber';
      } else {
        // Number doesn't start with country code
        // Remove leading zeros (local format like 0240841448)
        digits = digits.replaceFirst(RegExp(r'^0+'), '');
        // Add country code
        digits = '$code$digits';
      }

      // Ensure + prefix
      text = '+$digits';
    } else {
      // No country code provided
      // Remove leading zeros
      digits = digits.replaceFirst(RegExp(r'^0+'), '');
      // Add + if not present
      if (!text.startsWith('+')) {
        text = '+$digits';
      } else {
        text = '+$digits';
      }
    }

    // Limit to 15 digits after + (E.164 max length)
    final finalDigits = text.startsWith('+') ? text.substring(1) : text;
    if (finalDigits.length > 15) {
      text = '+${finalDigits.substring(0, 15)}';
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
