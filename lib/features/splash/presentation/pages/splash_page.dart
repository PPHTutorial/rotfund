import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/providers/app_providers.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    // Wait for app initialization
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Wait for Firebase to be ready (with timeout)
    int attempts = 0;
    while (attempts < 10) {
      try {
        final currentUserAsync = ref.read(firebaseUserProvider);
        final currentUser = currentUserAsync.valueOrNull;
        if (!mounted) return;

        if (currentUser != null) {
          context.go('/home');
          return;
        } else {
          context.go('/welcome');
          return;
        }
      } catch (e) {
        // Firebase might not be ready yet
        attempts++;
        await Future.delayed(const Duration(milliseconds: 300));
      }
    }

    // Fallback: navigate to welcome if we can't determine auth state
    if (!mounted) return;
    context.go('/welcome');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Logo
            Container(
              width: Responsive.width(120),
              height: Responsive.width(120),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                Icons.account_balance_wallet,
                size: Responsive.fontSize(60),
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
            Responsive.spacing(height: 32),
            Text(
              'Rotfund',
              style: Theme.of(
                context,
              ).textTheme.displayMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Responsive.spacing(height: 8),
            Text(
              'Secure Financial Services',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            Responsive.spacing(height: 48),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
