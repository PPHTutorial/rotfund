import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/loan_service.dart';
import '../services/firebase_service.dart';
import 'app_providers.dart';

/// Loans provider
final loansProvider =
    StateNotifierProvider<
      LoansNotifier,
      AsyncValue<List<Map<String, dynamic>>>
    >((ref) {
      final userAsync = ref.watch(firebaseUserProvider);
      final user = userAsync.valueOrNull;
      return LoansNotifier(user?.uid);
    });

class LoansNotifier
    extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final String? userId;
  final FirebaseFirestore _firestore = FirebaseService.firestore;

  LoansNotifier(this.userId) : super(const AsyncValue.loading()) {
    if (userId != null) {
      loadLoans();
    } else {
      state = const AsyncValue.data([]);
    }
  }

  Future<void> loadLoans() async {
    if (userId == null) return;

    try {
      state = const AsyncValue.loading();

      // Get user loans from Firestore
      final loansSnapshot = await _firestore
          .collection('loans')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      final loans = loansSnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'userId': data['userId'],
          'groupId': data['groupId'],
          'cycleId': data['cycleId'],
          'requestedAmount': (data['requestedAmount'] ?? 0.0).toDouble(),
          'approvedAmount': (data['approvedAmount'] ?? 0.0).toDouble(),
          'totalAmount': (data['totalAmount'] ?? 0.0).toDouble(),
          'remainingAmount': (data['remainingAmount'] ?? 0.0).toDouble(),
          'status': data['status'] ?? 'pending',
          'interestRate': (data['interestRate'] ?? 0.0).toDouble(),
          'createdAt': (data['createdAt'] as Timestamp?)?.toDate(),
          'updatedAt': (data['updatedAt'] as Timestamp?)?.toDate(),
        };
      }).toList();

      state = AsyncValue.data(loans);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> requestLoan({
    required String groupId,
    required String cycleId,
    required double amount,
  }) async {
    if (userId == null) return;

    try {
      state = const AsyncValue.loading();

      await LoanService.requestLoan(
        userId: userId!,
        groupId: groupId,
        cycleId: cycleId,
        requestedAmount: amount,
      );

      await loadLoans();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> repayLoan(String loanId, String contributionId) async {
    if (userId == null) return;

    try {
      state = const AsyncValue.loading();

      // Repay loan (auto-deduct from contribution)
      await LoanService.autoDeductLoanRepayment(
        userId: userId!,
        contributionId: contributionId,
      );

      await loadLoans();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
