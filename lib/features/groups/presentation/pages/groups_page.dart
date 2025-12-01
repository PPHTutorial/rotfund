import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/providers/groups_provider.dart';
import 'create_group_dialog.dart';

class GroupsPage extends ConsumerWidget {
  const GroupsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsState = ref.watch(groupsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Groups'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showCreateGroupDialog(context, ref),
            tooltip: 'Create Group',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(groupsProvider),
            tooltip: 'Refresh',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateGroupDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Create Group'),
      ),
      body: groupsState.when(
        data: (groups) {
          if (groups.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.group_add,
                    size: Responsive.fontSize(80),
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  Responsive.spacing(height: 24),
                  Text(
                    'No Groups Yet',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Responsive.spacing(height: 8),
                  Text(
                    'Create or join a group to get started',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Responsive.spacing(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => _showCreateGroupDialog(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('Create Your First Group'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.refresh(groupsProvider),
            child: ListView.builder(
              padding: Responsive.padding(all: 16),
              itemCount: groups.length,
              itemBuilder: (context, index) {
                final group = groups[index];
                return _GroupCard(
                  group: group,
                  onTap: () {
                    context.push('/groups/${group['id']}');
                  },
                );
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
                'Error loading groups',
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
                onPressed: () => ref.refresh(groupsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreateGroupDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => CreateGroupDialog(
        onCreate: (name, description, cycleType, amount, cycleLength) async {
          await ref
              .read(groupsProvider.notifier)
              .createGroup(
                name: name,
                description: description,
                cycleType: cycleType,
                contributionAmount: amount,
                cycleLength: cycleLength,
              );
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final Map<String, dynamic> group;
  final VoidCallback onTap;

  const _GroupCard({required this.group, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final name = group['name'] as String;
    final description = group['description'] as String? ?? '';
    final memberCount = group['memberIds']?.length ?? 0;
    final contributionAmount = group['contributionAmount'] as double? ?? 0.0;
    final cycleType = group['cycleType'] as String? ?? 'monthly';
    final isActive = group['isActive'] as bool? ?? true;

    return Card(
      margin: EdgeInsets.only(
        bottom: Responsive.spacing(height: 12).height ?? 12,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Responsive.radius(12)),
        child: Padding(
          padding: Responsive.padding(all: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.green.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      isActive ? 'Active' : 'Inactive',
                      style: TextStyle(
                        fontSize: Responsive.fontSize(12),
                        color: isActive ? Colors.green : Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              if (description.isNotEmpty) ...[
                Responsive.spacing(height: 8),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              Responsive.spacing(height: 16),
              Row(
                children: [
                  _InfoChip(icon: Icons.people, label: '$memberCount members'),
                  Responsive.spacing(width: 12),
                  _InfoChip(
                    icon: Icons.currency_exchange,
                    label: '₦${contributionAmount.toStringAsFixed(0)}',
                  ),
                  Responsive.spacing(width: 12),
                  _InfoChip(
                    icon: Icons.calendar_today,
                    label: cycleType.replaceAll('_', ' '),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: Responsive.fontSize(16),
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        Responsive.spacing(width: 4),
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
