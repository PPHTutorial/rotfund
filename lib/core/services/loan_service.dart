import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';
import '../models/loan_model.dart';
import '../models/cycle_model.dart';
import '../models/contribution_model.dart';
import '../models/wallet_transaction_model.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';
import '../services/sms_service.dart';
import '../services/payment_service.dart';

/// Emergency Loan Service - Handles loan requests, approval, disbursement, and repayment
class LoanService {
  static final Logger _logger = Logger();
  static final FirebaseFirestore _firestore = FirebaseService.firestore;
  static const _uuid = Uuid();

  /// Request emergency loan (early payout)
  static Future<LoanModel?> requestLoan({
    required String userId,
    required String groupId,
    required String cycleId,
    required double requestedAmount,
    bool requiresGroupGuarantee = false,
    List<String>? guarantorIds,
  }) async {
    try {
      // Get user trust score
      final userDoc = await _firestore.collection('users').doc(userId).get();
      final user = UserModel.fromFirestore(userDoc);

      // Get cycle to verify eligibility
      final cycleDoc = await _firestore.collection('cycles').doc(cycleId).get();
      if (!cycleDoc.exists) {
        _logger.e('Cycle not found: $cycleId');
        return null;
      }

      final cycle = CycleModel.fromFirestore(cycleDoc);

      // Verify user is eligible for payout this cycle
      if (cycle.payoutUserId != userId) {
        _logger.w('User is not eligible for payout this cycle');
        return null;
      }

      // Calculate loan terms based on trust score
      final loanTerms = _calculateLoanTerms(user.trustScore, requestedAmount);

      // Create loan request
      final loanRef = _firestore.collection('loans').doc();
      final loan = LoanModel(
        id: loanRef.id,
        userId: userId,
        groupId: groupId,
        cycleId: cycleId,
        requestedAmount: requestedAmount,
        approvedAmount: requestedAmount, // Auto-approve if trust score is high
        interestRate: loanTerms['interestRate'] as double,
        convenienceFee: loanTerms['convenienceFee'] as double,
        totalAmount: loanTerms['totalAmount'] as double,
        status: user.trustScore >= 70
            ? LoanStatus.approved
            : LoanStatus.pending, // Auto-approve high trust scores
        trustScoreAtRequest: user.trustScore,
        requiresGroupGuarantee: requiresGroupGuarantee,
        guarantorIds: guarantorIds,
        repaymentMethod: LoanRepaymentMethod.auto_deduction,
        remainingAmount: loanTerms['totalAmount'] as double,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await loanRef.set(loan.toFirestore());

      // If auto-approved, process immediately
      if (loan.status == LoanStatus.approved) {
        await _disburseLoan(loan);
      } else {
        // Send notification to admins for approval
        await NotificationService.showLocalNotification(
          id: loanRef.id.hashCode,
          title: 'Loan Request Pending',
          body: 'Your loan request is pending approval.',
        );
      }

      _logger.i(
        'Loan requested: loanId=${loanRef.id}, userId=$userId, amount=$requestedAmount, status=${loan.statusString}',
      );

      return loan;
    } catch (e) {
      _logger.e('Error requesting loan: $e');
      return null;
    }
  }

  /// Approve loan (admin action)
  static Future<bool> approveLoan({
    required String loanId,
    required String adminId,
    double? approvedAmount,
  }) async {
    try {
      final loanDoc = await _firestore.collection('loans').doc(loanId).get();
      if (!loanDoc.exists) {
        return false;
      }

      final loan = LoanModel.fromFirestore(loanDoc);

      // Verify admin (should check if user is group admin)
      // For now, we'll allow approval

      final amount = approvedAmount ?? loan.requestedAmount;
      final totalAmount = _calculateTotalAmount(
        amount,
        loan.interestRate,
        loan.convenienceFee,
      );

      // Update loan
      await _firestore.collection('loans').doc(loanId).update({
        'status': 'approved',
        'approvedAmount': amount,
        'totalAmount': totalAmount,
        'remainingAmount': totalAmount,
        'approvedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Get updated loan and disburse
      final updatedLoanDoc = await _firestore
          .collection('loans')
          .doc(loanId)
          .get();
      final updatedLoan = LoanModel.fromFirestore(updatedLoanDoc);
      final disbursed = await _disburseLoan(updatedLoan);
      if (!disbursed) {
        _logger.e('Failed to disburse loan: $loanId');
      }

      return true;
    } catch (e) {
      _logger.e('Error approving loan: $e');
      return false;
    }
  }

  /// Reject loan
  static Future<bool> rejectLoan({
    required String loanId,
    required String reason,
  }) async {
    try {
      await _firestore.collection('loans').doc(loanId).update({
        'status': 'rejected',
        'rejectionReason': reason,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Send notification
      await NotificationService.showLocalNotification(
        id: loanId.hashCode,
        title: 'Loan Rejected',
        body: 'Your loan request has been rejected: $reason',
      );

      return true;
    } catch (e) {
      _logger.e('Error rejecting loan: $e');
      return false;
    }
  }

  /// Disburse loan to user
  static Future<bool> _disburseLoan(LoanModel loan) async {
    try {
      // Update loan status
      await _firestore.collection('loans').doc(loan.id).update({
        'status': 'active',
        'disbursedAt': FieldValue.serverTimestamp(),
        'dueDate': Timestamp.fromDate(
          DateTime.now().add(const Duration(days: 30)),
        ),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Get user MoMo number
      final userDoc = await _firestore
          .collection('users')
          .doc(loan.userId)
          .get();
      final user = UserModel.fromFirestore(userDoc);

      if (user.momoNumber == null) {
        _logger.e('User MoMo number not set');
        return false;
      }

      // Process payout to user's MoMo
      final payoutResult = await PaymentService.processPayout(
        payoutId: loan.id, // Using loan ID as payout reference
        momoNumber: user.momoNumber!,
        momoProvider: user.momoProvider ?? 'MTN',
      );

      if (payoutResult == null || !payoutResult['success']) {
        _logger.e('Failed to disburse loan');
        return false;
      }

      // Create wallet transaction
      await _createLoanTransaction(
        loan: loan,
        type: TransactionType.loan_disbursement,
        amount: loan.approvedAmount,
      );

      // Send notifications
      await NotificationService.showLocalNotification(
        id: loan.id.hashCode,
        title: 'Loan Disbursed',
        body:
            'Your loan of ${loan.approvedAmount.toStringAsFixed(2)} GHS has been disbursed to your MoMo account.',
      );

      // Send SMS
      final userPhone = user.phoneNumber ?? user.momoNumber;
      if (userPhone != null) {
        await SMSService.sendSMS(
          phoneNumber: userPhone,
          message:
              'Rotfund: Your loan of ${loan.approvedAmount.toStringAsFixed(2)} GHS has been disbursed. Total repayment: ${loan.totalAmount.toStringAsFixed(2)} GHS.',
        );
      }

      _logger.i(
        'Loan disbursed successfully: loanId=${loan.id}, userId=${loan.userId}, amount=${loan.approvedAmount}',
      );

      return true;
    } catch (e) {
      _logger.e('Error disbursing loan: $e');
      return false;
    }
  }

  /// Auto-deduct loan repayment from contribution
  static Future<void> autoDeductLoanRepayment({
    required String userId,
    required String contributionId,
  }) async {
    try {
      // Get user's active loans
      final loansSnapshot = await _firestore
          .collection('loans')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'active')
          .get();

      if (loansSnapshot.docs.isEmpty) {
        return; // No active loans
      }

      // Get contribution
      final contributionDoc = await _firestore
          .collection('contributions')
          .doc(contributionId)
          .get();
      final contribution = ContributionModel.fromFirestore(contributionDoc);

      // Deduct from each active loan
      for (final loanDoc in loansSnapshot.docs) {
        final loan = LoanModel.fromFirestore(loanDoc);

        if (loan.remainingAmount <= 0) {
          continue; // Loan already repaid
        }

        // Calculate deduction amount (can be partial or full)
        final deductionAmount = loan.remainingAmount <= contribution.amount
            ? loan.remainingAmount
            : contribution.amount;

        // Update loan
        final newRemaining = loan.remainingAmount - deductionAmount;
        final newAmountRepaid = loan.amountRepaid + deductionAmount;

        await _firestore.collection('loans').doc(loan.id).update({
          'amountRepaid': newAmountRepaid,
          'remainingAmount': newRemaining,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // If fully repaid
        if (newRemaining <= 0) {
          await _firestore.collection('loans').doc(loan.id).update({
            'status': 'repaid',
            'repaidAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });

          // Send notification
          await NotificationService.showLocalNotification(
            id: loan.id.hashCode,
            title: 'Loan Repaid',
            body: 'Your loan has been fully repaid.',
          );
        }

        // Create wallet transaction
        await _createLoanTransaction(
          loan: loan,
          type: TransactionType.loan_repayment,
          amount: deductionAmount,
        );

        _logger.i(
          'Loan repayment deducted: loanId=${loan.id}, amount=$deductionAmount, remaining=$newRemaining',
        );
      }
    } catch (e) {
      _logger.e('Error auto-deducting loan repayment: $e');
    }
  }

  /// Calculate loan terms based on trust score
  static Map<String, dynamic> _calculateLoanTerms(
    double trustScore,
    double requestedAmount,
  ) {
    double interestRate;
    double convenienceFee;

    if (trustScore >= 80) {
      interestRate = 5.0;
      convenienceFee = 3.0;
    } else if (trustScore >= 60) {
      interestRate = 8.0;
      convenienceFee = 5.0;
    } else if (trustScore >= 40) {
      interestRate = 12.0;
      convenienceFee = 8.0;
    } else {
      interestRate = 15.0;
      convenienceFee = 10.0;
    }

    final totalAmount = _calculateTotalAmount(
      requestedAmount,
      interestRate,
      convenienceFee,
    );

    return {
      'interestRate': interestRate,
      'convenienceFee': convenienceFee,
      'totalAmount': totalAmount,
    };
  }

  /// Calculate total loan amount
  static double _calculateTotalAmount(
    double principal,
    double interestRate,
    double convenienceFee,
  ) {
    final interest = principal * (interestRate / 100);
    final fee = principal * (convenienceFee / 100);
    return principal + interest + fee;
  }

  /// Create loan transaction record
  static Future<void> _createLoanTransaction({
    required LoanModel loan,
    required TransactionType type,
    required double amount,
  }) async {
    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(loan.userId)
          .get();
      final user = UserModel.fromFirestore(userDoc);

      final transactionRef = _firestore.collection('wallet_transactions').doc();
      final transaction = WalletTransactionModel(
        id: transactionRef.id,
        userId: loan.userId,
        groupId: loan.groupId,
        type: type,
        status: TransactionStatus.completed,
        amount: amount,
        balanceBefore: user.balance,
        balanceAfter: type == TransactionType.loan_disbursement
            ? user.balance + amount
            : user.balance - amount,
        reference: _uuid.v4(),
        description:
            'Loan ${type == TransactionType.loan_disbursement ? "disbursement" : "repayment"}',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        metadata: {'loanId': loan.id},
      );

      await transactionRef.set(transaction.toFirestore());
    } catch (e) {
      _logger.e('Error creating loan transaction: $e');
    }
  }

  /// Get loan calculator result
  static Map<String, dynamic> calculateLoan({
    required double requestedAmount,
    required double trustScore,
  }) {
    final terms = _calculateLoanTerms(trustScore, requestedAmount);
    return {
      'requestedAmount': requestedAmount,
      'interestRate': terms['interestRate'],
      'convenienceFee': terms['convenienceFee'],
      'totalAmount': terms['totalAmount'],
      'interestAmount':
          requestedAmount * ((terms['interestRate'] as double) / 100),
      'feeAmount':
          requestedAmount * ((terms['convenienceFee'] as double) / 100),
    };
  }
}
