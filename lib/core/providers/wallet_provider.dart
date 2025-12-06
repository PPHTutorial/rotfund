import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/wallet_service.dart';
import '../services/payment_service.dart';
import '../models/wallet_transaction_model.dart';
import '../models/contribution_model.dart';
import 'app_providers.dart';

/// Wallet state
class WalletState {
  final double balance;
  final List<WalletTransactionModel> transactions;
  final bool isLoading;
  final String? error;

  WalletState({
    required this.balance,
    required this.transactions,
    this.isLoading = false,
    this.error,
  });

  WalletState copyWith({
    double? balance,
    List<WalletTransactionModel>? transactions,
    bool? isLoading,
    String? error,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

/// Wallet provider
final walletProvider =
    StateNotifierProvider<WalletNotifier, AsyncValue<Map<String, dynamic>>>((
      ref,
    ) {
      final userAsync = ref.watch(firebaseUserProvider);
      final user = userAsync.valueOrNull;
      return WalletNotifier(user?.uid);
    });

class WalletNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  final String? userId;

  WalletNotifier(this.userId) : super(const AsyncValue.loading()) {
    if (userId != null) {
      loadWallet();
    } else {
      state = const AsyncValue.data({'balance': 0.0, 'transactions': []});
    }
  }

  Future<void> loadWallet() async {
    if (userId == null) return;

    try {
      state = const AsyncValue.loading();
      final balance = await WalletService.getWalletBalance(userId!);
      final transactions = await WalletService.getWalletTransactions(
        userId: userId!,
        limit: 20,
      );

      state = AsyncValue.data({
        'balance': balance,
        'transactions': transactions
            .map(
              (t) => {
                'id': t.id,
                'type': t.type.toString().split('.').last,
                'amount': t.amount,
                'status': t.status.toString().split('.').last,
                'description': t.description,
                'createdAt': t.createdAt,
              },
            )
            .toList(),
      });
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deposit(double amount, String method) async {
    if (userId == null) return;

    try {
      state = AsyncValue.loading();
      await PaymentService.depositToWallet(
        userId: userId!,
        amount: amount,
        paymentMethod: _parsePaymentMethod(method),
        momoNumber: method == 'momo' ? null : null, // TODO: Get from user input
      );
      await loadWallet();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> withdraw(
    double amount,
    Map<String, String> accountDetails,
  ) async {
    if (userId == null) return;

    try {
      state = AsyncValue.loading();
      final momoNumber =
          accountDetails['phoneNumber'] ??
          accountDetails['accountNumber'] ??
          '';
      final momoProvider = accountDetails['provider'] ?? 'MTN';

      await PaymentService.withdrawFromWallet(
        userId: userId!,
        amount: amount,
        momoNumber: momoNumber,
        momoProvider: momoProvider,
      );
      await loadWallet();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  PaymentMethod _parsePaymentMethod(String method) {
    switch (method) {
      case 'card':
        return PaymentMethod.card;
      case 'momo':
        return PaymentMethod.momo;
      case 'bank':
        return PaymentMethod.bank_transfer;
      default:
        return PaymentMethod.card;
    }
  }
}
