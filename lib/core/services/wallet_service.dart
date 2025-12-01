import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import '../models/wallet_transaction_model.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';

/// Wallet Service - Manages wallet balance and transaction ledger
class WalletService {
  static final Logger _logger = Logger();
  static final FirebaseFirestore _firestore = FirebaseService.firestore;

  /// Get user wallet balance
  static Future<double> getWalletBalance(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) {
        return 0.0;
      }

      final user = UserModel.fromFirestore(userDoc);
      return user.balance;
    } catch (e) {
      _logger.e('Error getting wallet balance: $e');
      return 0.0;
    }
  }

  /// Get wallet transactions
  static Future<List<WalletTransactionModel>> getWalletTransactions({
    required String userId,
    String? groupId,
    TransactionType? type,
    int limit = 50,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      // Build query - Note: Firestore requires composite indexes for multiple where clauses
      var query = _firestore
          .collection('wallet_transactions')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (groupId != null) {
        query = query.where('groupId', isEqualTo: groupId);
      }

      if (type != null) {
        final typeString = type.toString().split('.').last;
        query = query.where('type', isEqualTo: typeString);
      }

      if (startDate != null) {
        final startTimestamp = Timestamp.fromDate(startDate);
        query = query.where(
          'createdAt',
          isGreaterThanOrEqualTo: startTimestamp,
        );
      }

      if (endDate != null) {
        final endTimestamp = Timestamp.fromDate(endDate);
        query = query.where('createdAt', isLessThanOrEqualTo: endTimestamp);
      }

      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => WalletTransactionModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _logger.e('Error getting wallet transactions: $e');
      return [];
    }
  }

  /// Get transaction summary
  static Future<Map<String, dynamic>> getTransactionSummary({
    required String userId,
    String? groupId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      // Build query - Note: Firestore requires composite indexes
      var query = _firestore
          .collection('wallet_transactions')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'completed');

      if (groupId != null) {
        query = query.where('groupId', isEqualTo: groupId);
      }

      if (startDate != null) {
        final startTimestamp = Timestamp.fromDate(startDate);
        query = query.where(
          'createdAt',
          isGreaterThanOrEqualTo: startTimestamp,
        );
      }

      if (endDate != null) {
        final endTimestamp = Timestamp.fromDate(endDate);
        query = query.where('createdAt', isLessThanOrEqualTo: endTimestamp);
      }

      final snapshot = await query.get();
      final transactions = snapshot.docs
          .map((doc) => WalletTransactionModel.fromFirestore(doc))
          .toList();

      double totalDeposits = 0.0;
      double totalWithdrawals = 0.0;
      double totalContributions = 0.0;
      double totalPayouts = 0.0;
      double totalLoans = 0.0;
      double totalRepayments = 0.0;

      for (final transaction in transactions) {
        switch (transaction.type) {
          case TransactionType.deposit:
            totalDeposits += transaction.amount;
            break;
          case TransactionType.withdrawal:
            totalWithdrawals += transaction.amount;
            break;
          case TransactionType.contribution:
            totalContributions += transaction.amount;
            break;
          case TransactionType.payout:
            totalPayouts += transaction.amount;
            break;
          case TransactionType.loan_disbursement:
            totalLoans += transaction.amount;
            break;
          case TransactionType.loan_repayment:
            totalRepayments += transaction.amount;
            break;
          default:
            break;
        }
      }

      return {
        'totalDeposits': totalDeposits,
        'totalWithdrawals': totalWithdrawals,
        'totalContributions': totalContributions,
        'totalPayouts': totalPayouts,
        'totalLoans': totalLoans,
        'totalRepayments': totalRepayments,
        'netAmount':
            totalDeposits +
            totalPayouts -
            totalWithdrawals -
            totalContributions -
            totalRepayments,
        'transactionCount': transactions.length,
      };
    } catch (e) {
      _logger.e('Error getting transaction summary: $e');
      return {};
    }
  }

  /// Transfer between user wallet and group wallet
  static Future<bool> transferToGroupWallet({
    required String userId,
    required String groupId,
    required double amount,
  }) async {
    try {
      // Check user balance
      final userBalance = await getWalletBalance(userId);
      if (userBalance < amount) {
        _logger.w('Insufficient balance for transfer');
        return false;
      }

      // Deduct from user wallet
      await _firestore.collection('users').doc(userId).update({
        'balance': FieldValue.increment(-amount),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Add to group wallet
      await _firestore.collection('groups').doc(groupId).update({
        'groupBalance': FieldValue.increment(amount),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Create transaction record
      final userDoc = await _firestore.collection('users').doc(userId).get();
      final user = UserModel.fromFirestore(userDoc);

      final transactionRef = _firestore.collection('wallet_transactions').doc();
      final transaction = WalletTransactionModel(
        id: transactionRef.id,
        userId: userId,
        groupId: groupId,
        type: TransactionType.transfer,
        status: TransactionStatus.completed,
        amount: amount,
        balanceBefore: user.balance,
        balanceAfter: user.balance - amount,
        reference: transactionRef.id,
        description: 'Transfer to group wallet',
        completedAt: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await transactionRef.set(transaction.toFirestore());

      _logger.i(
        'Transfer to group wallet successful: userId=$userId, groupId=$groupId, amount=$amount',
      );

      return true;
    } catch (e) {
      _logger.e('Error transferring to group wallet: $e');
      return false;
    }
  }
}
