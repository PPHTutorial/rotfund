/// App-wide constants
class AppConstants {
  // App Info
  static const String appName = 'Rotfund';
  static const String appVersion = '1.0.0';

  // API Endpoints (Backend Server)
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.rotfund.com',
  );

  // Storage Keys
  static const String keyIsFirstLaunch = 'is_first_launch';
  static const String keyIsDarkMode = 'is_dark_mode';
  static const String keyUserToken = 'user_token';
  static const String keyBiometricEnabled = 'biometric_enabled';

  // KYC Status
  static const String kycStatusPending = 'pending';
  static const String kycStatusApproved = 'approved';
  static const String kycStatusRejected = 'rejected';

  // Transaction Types
  static const String transactionTypeDeposit = 'deposit';
  static const String transactionTypeWithdrawal = 'withdrawal';
  static const String transactionTypeTransfer = 'transfer';
  static const String transactionTypePayment = 'payment';

  // Notification Channels
  static const String notificationChannelId = 'rotfund_notifications';
  static const String notificationChannelName = 'Rotfund Notifications';

  // Timeouts
  static const int apiTimeoutSeconds = 30;
  static const int otpExpiryMinutes = 5;

  // Limits
  static const double minTransactionAmount = 50.00;
  static const double maxTransactionAmount = 1000000.0;

  // File Sizes (in bytes)
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const int maxDocumentSize = 10 * 1024 * 1024; // 10MB
}
