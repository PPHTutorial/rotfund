import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/error_handler.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/services/firebase_service.dart';

class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  bool _isLoading = false;

 

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final authNotifier = ref.read(authProvider.notifier);
      final success = await authNotifier.signInWithGoogle();

      if (mounted && success) {
        ErrorHandler.showSuccess(
          context,
          'Signed in with Google successfully!',
        );

        // Navigate to home screen
        if (mounted) {
          // The router will recognize authenticated state and allow navigation
          context.go('/home');
        }
      } else if (mounted && !success) {
        // User cancelled or sign-in failed
        // Don't show error for cancellation
        final error = ref.read(authProvider).error;
        if (error != null) {
          ErrorHandler.showError(context, ErrorHandler.getErrorMessage(error));
        }
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showError(context, ErrorHandler.getErrorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.width(24),
            vertical: Responsive.height(32),
          ),
          child: Column(
            children: [
              // Spacer to push content to center
              const Spacer(flex: 2),

              // Welcome Message
              Column(
                children: [
                  Icon(
                    Icons.account_balance_wallet_rounded,
                    size: Responsive.fontSize(250),
                  ),
                  Responsive.spacing(height: 24),
                  Text(
                    'Welcome to Rotfund',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: color.onSurface,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Responsive.spacing(height: 16),
                  Text(
                    'Your secure financial partner\nfor savings, loans, and more',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(height: 1.6),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),

              // Spacer to push buttons to bottom
              const Spacer(flex: 3),

              // Action Buttons
              Column(
                children: [
                  // Sign In Button
                  SizedBox(
                    width: double.infinity,
                    height: Responsive.height(56),
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : () => context.push('/login'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                      child: Text(
                        'Sign In with Email and Password',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: Responsive.fontSize(14),
                        ),
                      ),
                    ),
                  ),

                  Responsive.spacing(height: 16),

                  // Sign In with Google Button
                  SizedBox(
                    width: double.infinity,
                    height: Responsive.height(56),

                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _handleGoogleSignIn,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: color.primary, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                      icon: _isLoading
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : SvgPicture.asset(
                              'assets/icons/google.svg',
                              width: 24,
                              height: 24,
                            ),
                      label: Text(
                        'Sign In with Google',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              Responsive.spacing(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
