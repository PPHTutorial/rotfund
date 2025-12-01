import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/providers/loans_provider.dart';
import 'request_loan_dialog.dart';

class LoansPage extends ConsumerWidget {
  const LoansPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loansState = ref.watch(loansProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Loans'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(loansProvider),
            tooltip: 'Refresh',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showRequestLoanDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Request Loan'),
      ),
      body: loansState.when(
        data: (loans) {
          if (loans.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.credit_card_off,
                    size: Responsive.fontSize(80),
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  Responsive.spacing(height: 24),
                  Text(
                    'No Loans Yet',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Responsive.spacing(height: 8),
                  Text(
                    'Request an emergency loan when you need it',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Responsive.spacing(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => _showRequestLoanDialog(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('Request Loan'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.refresh(loansProvider),
            child: ListView.builder(
              padding: Responsive.padding(all: 16),
              itemCount: loans.length,
              itemBuilder: (context, index) {
                final loan = loans[index];
                return _LoanCard(loan: loan);
              },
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
                'Error loading loans',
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
                onPressed: () => ref.refresh(loansProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRequestLoanDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => RequestLoanDialog(
        onRequest: (groupId, cycleId, amount) async {
          await ref
              .read(loansProvider.notifier)
              .requestLoan(groupId: groupId, cycleId: cycleId, amount: amount);
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  final Map<String, dynamic> loan;

  const _LoanCard({required this.loan});

  @override
  Widget build(BuildContext context) {
    final amount = loan['requestedAmount'] as double? ?? 0.0;
    final status = loan['status'] as String? ?? 'pending';
    final totalAmount = loan['totalAmount'] as double? ?? amount;
    final remainingAmount = loan['remainingAmount'] as double? ?? totalAmount;
    final createdAt = loan['createdAt'] as DateTime?;

    final statusColor = status == 'approved'
        ? Colors.green
        : status == 'pending'
        ? Colors.orange
        : status == 'rejected'
        ? Colors.red
        : Colors.blue;

    return Card(
      margin: EdgeInsets.only(
        bottom: Responsive.spacing(height: 12).height ?? 12,
      ),
      child: Padding(
        padding: Responsive.padding(all: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '₦${amount.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      fontSize: Responsive.fontSize(12),
                      color: statusColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            Responsive.spacing(height: 16),
            Row(
              children: [
                Expanded(
                  child: _LoanInfoItem(
                    label: 'Total Amount',
                    value: '₦${totalAmount.toStringAsFixed(2)}',
                  ),
                ),
                Expanded(
                  child: _LoanInfoItem(
                    label: 'Remaining',
                    value: '₦${remainingAmount.toStringAsFixed(2)}',
                  ),
                ),
              ],
            ),
            if (createdAt != null) ...[
              Responsive.spacing(height: 8),
              Text(
                'Requested: ${createdAt.day}/${createdAt.month}/${createdAt.year}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (status == 'approved' && remainingAmount > 0) ...[
              Responsive.spacing(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Repay loan
                  },
                  child: const Text('Repay Loan'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LoanInfoItem extends StatelessWidget {
  final String label;
  final String value;

  const _LoanInfoItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        Responsive.spacing(height: 4),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
