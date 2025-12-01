import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';
import '../models/contribution_model.dart';
import '../models/payout_model.dart';
import '../models/wallet_transaction_model.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';
import '../services/flutterwave_service.dart';
import '../services/notification_service.dart';
import '../services/sms_service.dart';
import '../services/user_management_service.dart';

/// Payment Service - Handles all payment operations (MoMo, Cards, Bank Transfer)
class PaymentService {
  static final Logger _logger = Logger();
  static final FirebaseFirestore _firestore = FirebaseService.firestore;
  static const _uuid = Uuid();

  /// Pay contribution (MoMo, Card, or Bank Transfer)
  static Future<Map<String, dynamic>?> payContribution({
    required String contributionId,
    required String userId,
    required PaymentMethod paymentMethod,
    String? momoNumber,
    String? momoProvider,
  }) async {
    try {
      // Get contribution
      final contributionDoc = await _firestore
          .collection('contributions')
          .doc(contributionId)
          .get();

      if (!contributionDoc.exists) {
        _logger.e('Contribution not found: $contributionId');
        return null;
      }

      final contribution = ContributionModel.fromFirestore(contributionDoc);

      // Verify user owns this contribution
      if (contribution.userId != userId) {
        _logger.e('User does not own this contribution');
        return null;
      }

      // Check if already paid
      if (contribution.isPaid) {
        _logger.w('Contribution already paid');
        return {'success': true, 'alreadyPaid': true};
      }

      // Generate transaction reference
      final txRef = FlutterwaveService.generateTxRef();

      // Initialize payment based on method
      Map<String, dynamic>? paymentResult;

      switch (paymentMethod) {
        case PaymentMethod.momo:
          paymentResult = await _processMoMoPayment(
            amount: contribution.amount,
            momoNumber: momoNumber ?? '',
            momoProvider: momoProvider ?? 'MTN',
            txRef: txRef,
            userId: userId,
          );
          break;

        case PaymentMethod.card:
        case PaymentMethod.bank_transfer:
          // These should be handled through Flutterwave UI
          final flutterwaveResult = await FlutterwaveService.initializePayment(
            amount: contribution.amount.toString(),
            currency: 'GHS',
            email: await _getUserEmail(userId),
            phoneNumber: momoNumber ?? '',
            fullName: await _getUserFullName(userId),
            txRef: txRef,
          );
          paymentResult = flutterwaveResult;
          break;
      }

      if (paymentResult == null || paymentResult['status'] != 'successful') {
        _logger.e('Payment failed');
        return {'success': false, 'message': 'Payment failed'};
      }

      // Update contribution
      final transactionId = paymentResult['transactionId'] ?? txRef;
      await _firestore.collection('contributions').doc(contributionId).update({
        'status': 'paid',
        'paymentMethod': paymentMethod.toString().split('.').last,
        'transactionId': transactionId,
        'momoNumber': momoNumber,
        'paidAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update cycle paid count
      await _updateCyclePaidCount(contribution.cycleId);

      // Update user wallet (deduct from balance if using wallet)
      if (paymentMethod == PaymentMethod.momo) {
        // MoMo payments go directly, no wallet deduction needed
      }

      // Create wallet transaction record
      await _createWalletTransaction(
        userId: userId,
        groupId: contribution.groupId,
        type: TransactionType.contribution,
        amount: contribution.amount,
        transactionId: transactionId,
        reference: txRef,
        description: 'Contribution payment for cycle',
      );

      // Update user contribution streak
      final isOnTime =
          contribution.deadline == null ||
          DateTime.now().isBefore(contribution.deadline!);
      await UserManagementService.updateContributionStreak(userId, isOnTime);

      // Send notifications
      await NotificationService.showLocalNotification(
        id: contributionId.hashCode,
        title: 'Payment Successful',
        body:
            'Your contribution of ${contribution.amount.toStringAsFixed(2)} has been paid successfully.',
      );

      // Send SMS
      final userPhone = await _getUserPhone(userId);
      if (userPhone != null) {
        await SMSService.sendTransactionNotification(
          phoneNumber: userPhone,
          transactionType: 'Contribution',
          amount: contribution.amount.toStringAsFixed(2),
          currency: 'GHS',
          transactionId: transactionId,
        );
      }

      _logger.i(
        'Contribution paid successfully: contributionId=$contributionId, userId=$userId, amount=${contribution.amount}',
      );

      return {'success': true, 'transactionId': transactionId, 'txRef': txRef};
    } catch (e) {
      _logger.e('Error paying contribution: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Process MoMo payment
  static Future<Map<String, dynamic>?> _processMoMoPayment({
    required double amount,
    required String momoNumber,
    required String momoProvider,
    required String txRef,
    required String userId,
  }) async {
    try {
      // Initialize Flutterwave MoMo payment
      await FlutterwaveService.initializePayment(
        amount: amount.toString(),
        currency: 'GHS',
        email: await _getUserEmail(userId),
        phoneNumber: momoNumber,
        fullName: await _getUserFullName(userId),
        txRef: txRef,
        meta: {'paymentMethod': 'momo', 'momoProvider': momoProvider},
      );

      // In production, this would wait for webhook confirmation
      // For now, we'll simulate success
      return {'status': 'successful', 'transactionId': txRef, 'txRef': txRef};
    } catch (e) {
      _logger.e('Error processing MoMo payment: $e');
      return null;
    }
  }

  /// Process payout to user's MoMo
  static Future<Map<String, dynamic>?> processPayout({
    required String payoutId,
    required String momoNumber,
    required String momoProvider,
  }) async {
    try {
      final payoutDoc = await _firestore
          .collection('payouts')
          .doc(payoutId)
          .get();
      if (!payoutDoc.exists) {
        _logger.e('Payout not found: $payoutId');
        return null;
      }

      final payout = PayoutModel.fromFirestore(payoutDoc);

      if (payout.status != PayoutStatus.pending) {
        _logger.w('Payout already processed');
        return {'success': false, 'message': 'Payout already processed'};
      }

      // Update payout status to processing
      await _firestore.collection('payouts').doc(payoutId).update({
        'status': 'processing',
        'momoNumber': momoNumber,
        'momoProvider': momoProvider,
        'processedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Generate transaction reference
      final txRef = FlutterwaveService.generateTxRef();

      // Process Flutterwave payout (this should use Flutterwave Transfer API)
      // For now, we'll simulate success
      final transactionId = txRef;

      // Update payout status
      await _firestore.collection('payouts').doc(payoutId).update({
        'status': 'completed',
        'transactionId': transactionId,
        'completedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update user wallet balance
      await _updateUserBalance(payout.userId, payout.amount, isCredit: true);

      // Create wallet transaction
      await _createWalletTransaction(
        userId: payout.userId,
        groupId: payout.groupId,
        type: TransactionType.payout,
        amount: payout.amount,
        transactionId: transactionId,
        reference: txRef,
        description: 'Payout for cycle',
        momoNumber: momoNumber,
        momoProvider: momoProvider,
      );

      // Send notifications
      await NotificationService.showLocalNotification(
        id: payoutId.hashCode,
        title: 'Payout Received',
        body:
            'You have received ${payout.amount.toStringAsFixed(2)} GHS in your MoMo account.',
      );

      // Send SMS
      final userPhone = await _getUserPhone(payout.userId);
      if (userPhone != null) {
        await SMSService.sendTransactionNotification(
          phoneNumber: userPhone,
          transactionType: 'Payout',
          amount: payout.amount.toStringAsFixed(2),
          currency: 'GHS',
          transactionId: transactionId,
        );
      }

      _logger.i(
        'Payout processed successfully: payoutId=$payoutId, userId=${payout.userId}, amount=${payout.amount}',
      );

      return {'success': true, 'transactionId': transactionId, 'txRef': txRef};
    } catch (e) {
      _logger.e('Error processing payout: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Deposit to wallet
  static Future<Map<String, dynamic>?> depositToWallet({
    required String userId,
    required double amount,
    required PaymentMethod paymentMethod,
    String? momoNumber,
  }) async {
    try {
      final txRef = FlutterwaveService.generateTxRef();

      // Process payment
      final paymentResult = await FlutterwaveService.initializePayment(
        amount: amount.toString(),
        currency: 'GHS',
        email: await _getUserEmail(userId),
        phoneNumber: momoNumber ?? '',
        fullName: await _getUserFullName(userId),
        txRef: txRef,
      );

      if (paymentResult == null) {
        return {'success': false, 'message': 'Payment failed'};
      }

      final transactionId = paymentResult['transactionId'] ?? txRef;

      // Get current balance
      final userDoc = await _firestore.collection('users').doc(userId).get();
      final user = UserModel.fromFirestore(userDoc);
      final newBalance = user.balance + amount;

      // Update user balance
      await _firestore.collection('users').doc(userId).update({
        'balance': newBalance,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Create wallet transaction
      await _createWalletTransaction(
        userId: userId,
        type: TransactionType.deposit,
        amount: amount,
        transactionId: transactionId,
        reference: txRef,
        description: 'Wallet deposit',
        balanceBefore: user.balance,
        balanceAfter: newBalance,
      );

      _logger.i(
        'Wallet deposit successful: userId=$userId, amount=$amount, newBalance=$newBalance',
      );

      return {
        'success': true,
        'transactionId': transactionId,
        'newBalance': newBalance,
      };
    } catch (e) {
      _logger.e('Error depositing to wallet: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Withdraw from wallet
  static Future<Map<String, dynamic>?> withdrawFromWallet({
    required String userId,
    required double amount,
    required String momoNumber,
    required String momoProvider,
  }) async {
    try {
      // Get current balance
      final userDoc = await _firestore.collection('users').doc(userId).get();
      final user = UserModel.fromFirestore(userDoc);

      if (user.balance < amount) {
        return {'success': false, 'message': 'Insufficient balance'};
      }

      final newBalance = user.balance - amount;
      final txRef = FlutterwaveService.generateTxRef();

      // Process withdrawal (Flutterwave Transfer)
      // In production, this would use Flutterwave Transfer API
      final transactionId = txRef;

      // Update user balance
      await _firestore.collection('users').doc(userId).update({
        'balance': newBalance,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Create wallet transaction
      await _createWalletTransaction(
        userId: userId,
        type: TransactionType.withdrawal,
        amount: amount,
        transactionId: transactionId,
        reference: txRef,
        description: 'Wallet withdrawal',
        momoNumber: momoNumber,
        momoProvider: momoProvider,
        balanceBefore: user.balance,
        balanceAfter: newBalance,
      );

      _logger.i(
        'Wallet withdrawal successful: userId=$userId, amount=$amount, newBalance=$newBalance',
      );

      return {
        'success': true,
        'transactionId': transactionId,
        'newBalance': newBalance,
      };
    } catch (e) {
      _logger.e('Error withdrawing from wallet: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// Create wallet transaction record
  static Future<void> _createWalletTransaction({
    required String userId,
    String? groupId,
    required TransactionType type,
    required double amount,
    String? transactionId,
    String? reference,
    String? description,
    String? momoNumber,
    String? momoProvider,
    double? balanceBefore,
    double? balanceAfter,
  }) async {
    try {
      // Get current balance if not provided
      if (balanceBefore == null || balanceAfter == null) {
        final userDoc = await _firestore.collection('users').doc(userId).get();
        final user = UserModel.fromFirestore(userDoc);
        balanceBefore ??= user.balance;
        balanceAfter ??= type == TransactionType.deposit
            ? user.balance + amount
            : user.balance - amount;
      }

      final transactionRef = _firestore.collection('wallet_transactions').doc();
      final transaction = WalletTransactionModel(
        id: transactionRef.id,
        userId: userId,
        groupId: groupId,
        type: type,
        status: TransactionStatus.completed,
        amount: amount,
        balanceBefore: balanceBefore,
        balanceAfter: balanceAfter,
        transactionId: transactionId,
        reference: reference ?? _uuid.v4(),
        description: description,
        momoNumber: momoNumber,
        momoProvider: momoProvider,
        completedAt: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await transactionRef.set(transaction.toFirestore());
    } catch (e) {
      _logger.e('Error creating wallet transaction: $e');
    }
  }

  /// Update user balance
  static Future<void> _updateUserBalance(
    String userId,
    double amount, {
    required bool isCredit,
  }) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'balance': FieldValue.increment(isCredit ? amount : -amount),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      _logger.e('Error updating user balance: $e');
    }
  }

  /// Update cycle paid count
  static Future<void> _updateCyclePaidCount(String cycleId) async {
    try {
      await _firestore.collection('cycles').doc(cycleId).update({
        'paidMembers': FieldValue.increment(1),
        'totalContributions': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      _logger.e('Error updating cycle paid count: $e');
    }
  }

  /// Get user email
  static Future<String> _getUserEmail(String userId) async {
    final userDoc = await _firestore.collection('users').doc(userId).get();
    final user = UserModel.fromFirestore(userDoc);
    return user.email ?? '';
  }

  /// Get user full name
  static Future<String> _getUserFullName(String userId) async {
    final userDoc = await _firestore.collection('users').doc(userId).get();
    final user = UserModel.fromFirestore(userDoc);
    return user.fullName ?? 'User';
  }

  /// Get user phone
  static Future<String?> _getUserPhone(String userId) async {
    final userDoc = await _firestore.collection('users').doc(userId).get();
    final user = UserModel.fromFirestore(userDoc);
    return user.phoneNumber ?? user.momoNumber;
  }
}
