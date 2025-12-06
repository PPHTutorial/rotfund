import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart';
import 'package:rotfund/core/services/firebase_service.dart';
import 'package:rotfund/features/analytics/analytics.dart';
import 'package:rotfund/features/group/group.dart';
import 'package:rotfund/features/groups/presentation/pages/groups_page.dart';
import 'package:rotfund/features/notification/notification.dart';
import 'package:rotfund/features/profile/profile.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/auth_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    int _selectedIndex = ref.watch(navIndexProvider); // default is Home

    final List<Widget> pages = [
      GroupsPage(),
      AnalyticsPage(),
      GroupWidget(),
      NotificationsPage(),
      ProfilePage(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _selectedIndex,
        onTabSelected: (index) =>
            ref.read(navIndexProvider.notifier).state = index,
      ),
    );
  }
}

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabSelected;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: themeColor.secondary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_items.length, (index) {
          final item = _items[index];
          final bool isActive = index == currentIndex;

          return GestureDetector(
            onTap: () => onTabSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: isActive
                  ? BoxDecoration(
                      color: Colors.black.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14),
                    )
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    item["icon"],
                    width: 24,
                    height: 24,
                    color: isActive ? themeColor.primary : Colors.grey.shade700,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item["label"],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isActive
                          ? themeColor.primary
                          : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

final List<Map<String, dynamic>> _items = [
  {"icon": "assets/icons/groups.png", "label": "Groups"},
  {"icon": "assets/icons/analytics.png", "label": "Analytics"},
  {"icon": "assets/icons/home.png", "label": "Home"},
  {"icon": "assets/icons/notifications.png", "label": "Alerts"},
  {"icon": "assets/icons/profile.png", "label": "Profile"},
];
