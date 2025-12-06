import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rotfund/core/utils/responsive.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart';
import 'package:rotfund/core/services/firebase_service.dart';
import 'package:rotfund/features/group/widgets/activegroups.dart';
import 'package:rotfund/features/group/widgets/cycle.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/auth_provider.dart';

class GroupWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(firebaseUserProvider);
    final user = userAsync.valueOrNull;
    final themeColor = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        toolbarHeight: Responsive.height(80),
        backgroundColor: themeColor.secondary,
        automaticallyImplyLeading: true,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: Responsive.height(16)),
            Text(
              "Hello, User",
              style: TextStyle(
                fontSize: Responsive.fontSize(26),
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: Responsive.height(1)),
            Text(
              'Rotfund',
              style: TextStyle(
                fontSize: Responsive.fontSize(16),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Responsive.height(8)),
          ],
        ),

        /* */
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              await FirebaseService.auth.signOut();
              if (context.mounted) {
                context.go('/welcome');
              }
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: Responsive.padding(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AnimatedContainer(
                  padding: Responsive.padding(all: 24),
                  alignment: Alignment.bottomCenter,
                  constraints: BoxConstraints(
                    minHeight: Responsive.height(100),
                    maxHeight: Responsive.height(270),
                  ),
                  decoration: BoxDecoration(
                    color: themeColor.onSecondaryContainer,
                    borderRadius: BorderRadius.circular(Responsive.radius(30)),
                  ),
                  duration: Duration(seconds: 1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _QuickWidgets(
                        themeColor: themeColor,
                        text: "Analytics",
                        icon: Icons.multiline_chart,
                      ),
                      Responsive.spacing(width: 35),
                      _QuickWidgets(
                        themeColor: themeColor,
                        text: "Users",
                        icon: Icons.verified_user_sharp,
                      ),
                      Responsive.spacing(width: 35),
                      _QuickWidgets(
                        themeColor: themeColor,
                        text: "Groups",
                        icon: Icons.supervised_user_circle_sharp,
                      ),
                      Responsive.spacing(width: 35),
                      _QuickWidgets(
                        themeColor: themeColor,
                        text: "Help",
                        icon: Icons.help,
                      ),
                    ],
                  ),
                ),
                Card(
                  margin: EdgeInsets.zero,
                  shadowColor: Colors.transparent,
                  color: themeColor.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(
                      Responsive.radius(30),
                    ),
                  ),
                  child: Padding(
                    padding: Responsive.padding(horizontal: 20, vertical: 25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Wallet Balance!',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: themeColor.onPrimary,
                              ),
                        ),
                        Responsive.spacing(height: 8),
                        Text(
                          'GHS 25 000 000',
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                fontSize: Responsive.fontSize(34),
                                color: themeColor.onPrimary,
                              ),
                        ),
                        Responsive.spacing(height: 12),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              '¢200 000',
                              style: Theme.of(context).textTheme.bodyLarge!
                                  .copyWith(
                                    fontSize: Responsive.fontSize(22),
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimary
                                        .withValues(alpha: .7),
                                  ),
                            ),
                            Responsive.spacing(width: 8),
                            Container(
                              padding: Responsive.padding(horizontal: 10),
                              height: Responsive.height(25),
                              decoration: BoxDecoration(
                                color: themeColor.secondary,
                                borderRadius: BorderRadius.circular(
                                  Responsive.radius(50),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.arrow_upward,
                                    size: 14,
                                    color: Colors.green,
                                  ),
                                  Responsive.spacing(width: 4),
                                  Text(
                                    "10%",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Welcome Section
            Responsive.spacing(height: 10),
            ContributionCycleProgress(
              totalMembers: 10,
              currentTurn: 3,
              progress: 3 / 10, // 30% done
            ),

            Responsive.spacing(height: 24),
            // Quick Actions
            Text(
              'Quick Actions',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            Responsive.spacing(height: 16),
            // Action Cards
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: Responsive.width(8),
              mainAxisSpacing: Responsive.width(8),
              childAspectRatio: 1,
              children: [
                _ActionCard(
                  icon: Icons.account_balance_wallet,
                  title: 'Wallet',
                  onTap: () {
                    context.push('/wallet');
                  },
                ),
                _ActionCard(
                  icon: Icons.group,
                  title: 'Groups',
                  onTap: () {
                    context.push('/groups');
                  },
                ),
                _ActionCard(
                  icon: Icons.credit_card,
                  title: 'Loans',
                  onTap: () {
                    context.push('/loans');
                  },
                ),
              ],
            ),
            Activegroups(pot: 500, group: "Family Name", progress: 60),
            /* Expanded(
              child: Row(
                children: [
                ],
              ),
            ), */
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = Theme.of(context).colorScheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Responsive.radius(50)),
          child: Container(
            height: Responsive.height(70),
            width: Responsive.width(70),
            padding: Responsive.padding(all: 8),
            decoration: BoxDecoration(
              color: themeColor.primary.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              icon,
              size: Responsive.fontSize(35),
              color: themeColor.secondary,
            ),
          ),
        ),
        Responsive.spacing(height: 8),
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _QuickWidgets extends StatelessWidget {
  const _QuickWidgets({
    super.key,
    required this.themeColor,
    required this.text,
    required this.icon,
  });

  final ColorScheme themeColor;
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Icon(icon, size: 25, color: themeColor.surface),
        Text(text, style: TextStyle(color: Colors.white)),
        // Responsive.spacing(width: 24),
      ],
    );
  }
}
