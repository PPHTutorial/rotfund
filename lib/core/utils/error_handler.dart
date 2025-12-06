import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'api_client.dart';

/// Global error handler for the application
class ErrorHandler {
  static final Logger _logger = Logger();

  /// Handle and display errors to user
  static void handleError(
    BuildContext context,
    dynamic error, {
    String? customMessage,
    VoidCallback? onRetry,
  }) {
    _logger.e('Error occurred: $error');

    final message = customMessage ?? ApiClient.getErrorMessage(error);

    // Show error snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        action: onRetry != null
            ? SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: onRetry,
              )
            : null,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  /// Show success message
  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Show info message
  static void showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Show warning message
  static void showWarning(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Show error dialog
  static Future<void> showErrorDialog(
    BuildContext context,
    String title,
    String message, {
    VoidCallback? onRetry,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            if (onRetry != null)
              TextButton(
                child: const Text('Retry'),
                onPressed: () {
                  Navigator.of(context).pop();
                  onRetry();
                },
              ),
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  /// Log error for analytics
  static void logError(
    String error,
    StackTrace? stackTrace, {
    Map<String, dynamic>? errorContext,
  }) {
    _logger.e('Error: $error', error: error, stackTrace: stackTrace);

    // In production, send to error tracking service (Sentry, etc.)
    // Sentry.captureException(error, stackTrace: stackTrace, extra: errorContext);
  }

  /// Get error message from exception
  static String getErrorMessage(dynamic error) {
    if (error is String) {
      return error;
    }
    return ApiClient.getErrorMessage(error);
  }

  /// Show error message
  static void showError(BuildContext context, String message) {
    handleError(context, message, customMessage: message);
  }
}
