import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import '../services/firebase_service.dart';
import '../services/device_fingerprint_service.dart';

/// Fraud Detection Service - Detects suspicious patterns and activities
class FraudDetectionService {
  static final Logger _logger = Logger();
  static final FirebaseFirestore _firestore = FirebaseService.firestore;

  /// Check for suspicious transaction patterns
  static Future<FraudRisk> checkTransactionRisk({
    required String userId,
    required double amount,
    required String transactionType,
    String? recipientId,
  }) async {
    try {
      final riskFactors = <String>[];
      double riskScore = 0.0;

      // Check device fingerprint
      final fingerprintValid =
          await DeviceFingerprintService.verifyFingerprint();
      if (!fingerprintValid) {
        riskFactors.add('device_fingerprint_mismatch');
        riskScore += 30.0;
      }

      // Check transaction frequency
      final recentTransactions = await _getRecentTransactions(userId, hours: 1);
      if (recentTransactions.length > 10) {
        riskFactors.add('high_transaction_frequency');
        riskScore += 20.0;
      }

      // Check transaction amount (unusually large)
      final userDoc = await _firestore.collection('users').doc(userId).get();
      final user = userDoc.data();
      final averageTransaction = user?['averageTransactionAmount'] ?? 0.0;

      if (averageTransaction > 0 && amount > averageTransaction * 5) {
        riskFactors.add('unusually_large_amount');
        riskScore += 25.0;
      }

      // Check for rapid location changes (if implemented)
      // Check for multiple failed attempts
      final failedAttempts = await _getFailedAttempts(userId, hours: 24);
      if (failedAttempts > 5) {
        riskFactors.add('multiple_failed_attempts');
        riskScore += 15.0;
      }

      // Check trust score
      final trustScore = user?['trustScore'] ?? 50.0;
      if (trustScore < 30) {
        riskFactors.add('low_trust_score');
        riskScore += 20.0;
      }

      // Determine risk level
      FraudRisk risk;
      if (riskScore >= 70) {
        risk = FraudRisk.high;
      } else if (riskScore >= 40) {
        risk = FraudRisk.medium;
      } else {
        risk = FraudRisk.low;
      }

      // Log if medium or high risk
      if (risk != FraudRisk.low) {
        await _logFraudEvent(
          userId: userId,
          type: 'transaction_risk',
          riskLevel: risk,
          riskScore: riskScore,
          factors: riskFactors,
          transactionType: transactionType,
          amount: amount,
        );
      }

      _logger.w('Transaction risk assessment: $risk (score: $riskScore)');

      return risk;
    } catch (e) {
      _logger.e('Error checking transaction risk: $e');
      return FraudRisk.medium; // Default to medium on error
    }
  }

  /// Check for account takeover patterns
  static Future<bool> detectAccountTakeover({required String userId}) async {
    try {
      // Check for multiple device fingerprints
      final fingerprintsDoc = await _firestore
          .collection('device_fingerprints')
          .doc(userId)
          .get();

      if (fingerprintsDoc.exists) {
        final deviceData = fingerprintsDoc.data();
        final lastSeen = deviceData?['lastSeen'] as String?;
        if (lastSeen != null) {
          final lastSeenDate = DateTime.parse(lastSeen);
          final now = DateTime.now();
          final daysSinceLastSeen = now.difference(lastSeenDate).inDays;

          // If last seen was more than 30 days ago, might be account takeover
          if (daysSinceLastSeen > 30) {
            await _logFraudEvent(
              userId: userId,
              type: 'potential_account_takeover',
              riskLevel: FraudRisk.high,
              riskScore: 80.0,
              factors: ['long_inactivity_period'],
            );
            return true;
          }
        }
      }

      // Check for rapid password changes
      final recentPasswordChanges = await _getRecentPasswordChanges(userId);
      if (recentPasswordChanges > 3) {
        await _logFraudEvent(
          userId: userId,
          type: 'potential_account_takeover',
          riskLevel: FraudRisk.high,
          riskScore: 75.0,
          factors: ['rapid_password_changes'],
        );
        return true;
      }

      return false;
    } catch (e) {
      _logger.e('Error detecting account takeover: $e');
      return false;
    }
  }

  /// Check for suspicious login patterns
  static Future<FraudRisk> checkLoginRisk({
    required String userId,
    String? ipAddress,
    String? userAgent,
  }) async {
    try {
      double riskScore = 0.0;
      final riskFactors = <String>[];

      // Check device fingerprint
      final fingerprintValid =
          await DeviceFingerprintService.verifyFingerprint();
      if (!fingerprintValid) {
        riskFactors.add('new_device');
        riskScore += 25.0;
      }

      // Check login frequency
      final recentLogins = await _getRecentLogins(userId, hours: 1);
      if (recentLogins > 5) {
        riskFactors.add('frequent_logins');
        riskScore += 15.0;
      }

      // Check for failed login attempts
      final failedLogins = await _getFailedLogins(userId, hours: 24);
      if (failedLogins > 3) {
        riskFactors.add('multiple_failed_logins');
        riskScore += 20.0;
      }

      // Check IP address (if provided)
      if (ipAddress != null) {
        final suspiciousIP = await _checkSuspiciousIP(ipAddress);
        if (suspiciousIP) {
          riskFactors.add('suspicious_ip');
          riskScore += 30.0;
        }
      }

      FraudRisk risk;
      if (riskScore >= 50) {
        risk = FraudRisk.high;
      } else if (riskScore >= 25) {
        risk = FraudRisk.medium;
      } else {
        risk = FraudRisk.low;
      }

      if (risk != FraudRisk.low) {
        await _logFraudEvent(
          userId: userId,
          type: 'login_risk',
          riskLevel: risk,
          riskScore: riskScore,
          factors: riskFactors,
        );
      }

      return risk;
    } catch (e) {
      _logger.e('Error checking login risk: $e');
      return FraudRisk.medium;
    }
  }

  /// Get recent transactions
  static Future<List<Map<String, dynamic>>> _getRecentTransactions(
    String userId, {
    required int hours,
  }) async {
    try {
      final cutoff = DateTime.now().subtract(Duration(hours: hours));
      final snapshot = await _firestore
          .collection('wallet_transactions')
          .where('userId', isEqualTo: userId)
          .where('createdAt', isGreaterThan: Timestamp.fromDate(cutoff))
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      _logger.e('Error getting recent transactions: $e');
      return [];
    }
  }

  /// Get failed attempts
  static Future<int> _getFailedAttempts(
    String userId, {
    required int hours,
  }) async {
    try {
      final cutoff = DateTime.now().subtract(Duration(hours: hours));
      final snapshot = await _firestore
          .collection('security_events')
          .where('userId', isEqualTo: userId)
          .where('type', isEqualTo: 'failed_transaction')
          .where('timestamp', isGreaterThan: Timestamp.fromDate(cutoff))
          .get();

      return snapshot.docs.length;
    } catch (e) {
      _logger.e('Error getting failed attempts: $e');
      return 0;
    }
  }

  /// Get recent password changes
  static Future<int> _getRecentPasswordChanges(String userId) async {
    try {
      final cutoff = DateTime.now().subtract(const Duration(days: 7));
      final snapshot = await _firestore
          .collection('security_events')
          .where('userId', isEqualTo: userId)
          .where('type', isEqualTo: 'password_change')
          .where('timestamp', isGreaterThan: Timestamp.fromDate(cutoff))
          .get();

      return snapshot.docs.length;
    } catch (e) {
      _logger.e('Error getting password changes: $e');
      return 0;
    }
  }

  /// Get recent logins
  static Future<int> _getRecentLogins(
    String userId, {
    required int hours,
  }) async {
    try {
      final cutoff = DateTime.now().subtract(Duration(hours: hours));
      final snapshot = await _firestore
          .collection('security_events')
          .where('userId', isEqualTo: userId)
          .where('type', isEqualTo: 'login')
          .where('timestamp', isGreaterThan: Timestamp.fromDate(cutoff))
          .get();

      return snapshot.docs.length;
    } catch (e) {
      _logger.e('Error getting recent logins: $e');
      return 0;
    }
  }

  /// Get failed logins
  static Future<int> _getFailedLogins(
    String userId, {
    required int hours,
  }) async {
    try {
      final cutoff = DateTime.now().subtract(Duration(hours: hours));
      final snapshot = await _firestore
          .collection('security_events')
          .where('userId', isEqualTo: userId)
          .where('type', isEqualTo: 'failed_login')
          .where('timestamp', isGreaterThan: Timestamp.fromDate(cutoff))
          .get();

      return snapshot.docs.length;
    } catch (e) {
      _logger.e('Error getting failed logins: $e');
      return 0;
    }
  }

  /// Check if IP is suspicious
  static Future<bool> _checkSuspiciousIP(String ipAddress) async {
    // In production, this would check against known malicious IP databases
    // For now, we'll check if IP has been flagged before
    try {
      final snapshot = await _firestore
          .collection('suspicious_ips')
          .where('ipAddress', isEqualTo: ipAddress)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      _logger.e('Error checking suspicious IP: $e');
      return false;
    }
  }

  /// Log fraud event
  static Future<void> _logFraudEvent({
    required String userId,
    required String type,
    required FraudRisk riskLevel,
    required double riskScore,
    required List<String> factors,
    String? transactionType,
    double? amount,
  }) async {
    try {
      await _firestore.collection('fraud_events').add({
        'userId': userId,
        'type': type,
        'riskLevel': riskLevel.toString().split('.').last,
        'riskScore': riskScore,
        'factors': factors,
        if (transactionType != null) 'transactionType': transactionType,
        if (amount != null) 'amount': amount,
        'timestamp': FieldValue.serverTimestamp(),
        'reviewed': false,
      });

      _logger.w(
        'Fraud event logged: $type for user $userId (risk: $riskLevel)',
      );
    } catch (e) {
      _logger.e('Error logging fraud event: $e');
    }
  }

  /// Get fraud events for user
  static Future<List<Map<String, dynamic>>> getFraudEvents(
    String userId,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('fraud_events')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {'id': doc.id, ...data};
      }).toList();
    } catch (e) {
      _logger.e('Error getting fraud events: $e');
      return [];
    }
  }
}

/// Fraud risk levels
enum FraudRisk { low, medium, high }
