import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/providers/wallet_provider.dart';
import 'widgets/deposit_dialog.dart';
import 'widgets/withdraw_dialog.dart';

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletState = ref.watch(walletProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wallet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(walletProvider),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: walletState.when(
        data: (data) {
          final balance = data['balance'] as double;
          final transactions = data['transactions'] as List;

          return RefreshIndicator(
            onRefresh: () async => ref.refresh(walletProvider),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: Responsive.padding(all: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Balance Card
                  Card(
                    elevation: 4,
                    child: Container(
                      padding: Responsive.padding(all: 32),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primary,
                            Theme.of(
                              context,
                            ).colorScheme.primary.withOpacity(0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(
                          Responsive.radius(16),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Available Balance',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary.withOpacity(0.9),
                                ),
                          ),
                          Responsive.spacing(height: 8),
                          Text(
                            '₦${balance.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.displayLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Responsive.spacing(height: 24),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _showDepositDialog(context, ref),
                          icon: const Icon(Icons.add),
                          label: const Text('Deposit'),
                          style: ElevatedButton.styleFrom(
                            padding: Responsive.padding(vertical: 16),
                          ),
                        ),
                      ),
                      Responsive.spacing(width: 16),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showWithdrawDialog(context, ref),
                          icon: const Icon(Icons.remove),
                          label: const Text('Withdraw'),
                          style: OutlinedButton.styleFrom(
                            padding: Responsive.padding(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Responsive.spacing(height: 32),

                  // Transactions Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Transactions',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // TODO: Navigate to full transaction history
                        },
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  Responsive.spacing(height: 16),

                  // Transactions List
                  if (transactions.isEmpty)
                    Card(
                      child: Padding(
                        padding: Responsive.padding(all: 48),
                        child: Column(
                          children: [
                            Icon(
                              Icons.receipt_long,
                              size: Responsive.fontSize(64),
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                            Responsive.spacing(height: 16),
                            Text(
                              'No transactions yet',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                            Responsive.spacing(height: 8),
                            Text(
                              'Your transaction history will appear here',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...transactions
                        .map(
                          (transaction) =>
                              _TransactionCard(transaction: transaction),
                        )
                        .toList(),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: Responsive.fontSize(64),
                color: Theme.of(context).colorScheme.error,
              ),
              Responsive.spacing(height: 16),
              Text(
                'Error loading wallet',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Responsive.spacing(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              Responsive.spacing(height: 24),
              ElevatedButton(
                onPressed: () => ref.refresh(walletProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDepositDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => DepositDialog(
        onDeposit: (amount, method) async {
          await ref.read(walletProvider.notifier).deposit(amount, method);
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  void _showWithdrawDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => WithdrawDialog(
        onWithdraw: (amount, accountDetails) async {
          await ref
              .read(walletProvider.notifier)
              .withdraw(amount, accountDetails);
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final Map<String, dynamic> transaction;

  const _TransactionCard({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final type = transaction['type'] as String;
    final amount = transaction['amount'] as double;
    final status = transaction['status'] as String;
    final date = transaction['createdAt'] as DateTime?;
    final description = transaction['description'] as String?;

    final isPositive = type.contains('deposit') || type.contains('payout');
    final statusColor = status == 'completed'
        ? Colors.green
        : status == 'pending'
        ? Colors.orange
        : Colors.red;

    return Card(
      margin: EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isPositive
              ? Colors.green.withOpacity(0.1)
              : Colors.red.withOpacity(0.1),
          child: Icon(
            isPositive ? Icons.arrow_downward : Icons.arrow_upward,
            color: isPositive ? Colors.green : Colors.red,
          ),
        ),
        title: Text(
          description ?? type.replaceAll('_', ' ').toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: date != null
            ? Text(
                '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}',
              )
            : null,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${isPositive ? '+' : '-'}₦${amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isPositive ? Colors.green : Colors.red,
              ),
            ),
            Responsive.spacing(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                status.toUpperCase(),
                style: TextStyle(
                  fontSize: Responsive.fontSize(10),
                  color: statusColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
