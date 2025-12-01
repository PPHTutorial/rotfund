import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/providers/groups_provider.dart';

class GroupDetailPage extends ConsumerWidget {
  final String groupId;

  const GroupDetailPage({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupState = ref.watch(groupDetailProvider(groupId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(groupDetailProvider(groupId)),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: groupState.when(
        data: (group) {
          if (group == null) {
            return Center(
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
                    'Group not found',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Responsive.spacing(height: 24),
                  ElevatedButton(
                    onPressed: () => context.pop(),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: Responsive.padding(all: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Group Info Card
                Card(
                  child: Padding(
                    padding: Responsive.padding(all: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group['name'] as String,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (group['description'] != null) ...[
                          Responsive.spacing(height: 8),
                          Text(
                            group['description'] as String,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                        Responsive.spacing(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _StatItem(
                                label: 'Members',
                                value: '${group['memberIds']?.length ?? 0}',
                                icon: Icons.people,
                              ),
                            ),
                            Expanded(
                              child: _StatItem(
                                label: 'Contribution',
                                value:
                                    '₦${(group['contributionAmount'] as double? ?? 0.0).toStringAsFixed(0)}',
                                icon: Icons.currency_exchange,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Responsive.spacing(height: 24),

                // Actions
                ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Navigate to contributions
                  },
                  icon: const Icon(Icons.payment),
                  label: const Text('Make Contribution'),
                  style: ElevatedButton.styleFrom(
                    padding: Responsive.padding(vertical: 16),
                  ),
                ),
                Responsive.spacing(height: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    // TODO: View members
                  },
                  icon: const Icon(Icons.people),
                  label: const Text('View Members'),
                ),
              ],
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
                'Error loading group',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Responsive.spacing(height: 24),
              ElevatedButton(
                onPressed: () => ref.refresh(groupDetailProvider(groupId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          size: Responsive.fontSize(24),
          color: Theme.of(context).colorScheme.primary,
        ),
        Responsive.spacing(height: 8),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        Responsive.spacing(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
