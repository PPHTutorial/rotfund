import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/error_handler.dart';
import '../../../../core/services/verification_service.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/models/user_model.dart';

class VerificationPage extends ConsumerStatefulWidget {
  const VerificationPage({super.key});

  @override
  ConsumerState<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends ConsumerState<VerificationPage> {
  final _emailCodeController = TextEditingController();
  final _phoneCodeController = TextEditingController();
  bool _isLoadingEmail = false;
  bool _isLoadingPhone = false;
  bool _isSendingEmail = false;
  bool _isSendingPhone = false;
  bool _emailVerified = false;
  bool _phoneVerified = false;
  String? _userEmail;
  String? _userPhone;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userAsync = ref.read(firebaseUserProvider);
    final user = userAsync.valueOrNull;
    if (user != null) {
      try {
        // Get user data from Firestore
        final userDoc = await FirebaseService.firestore
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          final userModel = UserModel.fromFirestore(userDoc);
          setState(() {
            _userEmail = userModel.email;
            _userPhone = userModel.phoneNumber;
            _emailVerified = userModel.isEmailVerified;
            _phoneVerified = userModel.isPhoneVerified;
          });
        } else {
          // Fallback to Firebase user
          setState(() {
            _userEmail = user.email;
            _userPhone = user.phoneNumber;
          });
        }
      } catch (e) {
        // Fallback to Firebase user on error
        setState(() {
          _userEmail = user.email;
          _userPhone = user.phoneNumber;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailCodeController.dispose();
    _phoneCodeController.dispose();
    super.dispose();
  }

  Future<void> _sendEmailVerification() async {
    if (_userEmail == null) return;

    setState(() => _isSendingEmail = true);

    try {
      await VerificationService.sendEmailVerification(_userEmail!);
      if (mounted) {
        ErrorHandler.showSuccess(
          context,
          'Verification code sent to your email!',
        );
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showError(context, ErrorHandler.getErrorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _isSendingEmail = false);
      }
    }
  }

  Future<void> _verifyEmail() async {
    if (_userEmail == null || _emailCodeController.text.isEmpty) {
      ErrorHandler.showError(context, 'Please enter the verification code');
      return;
    }

    setState(() => _isLoadingEmail = true);

    try {
      await VerificationService.verifyEmail(
        _userEmail!,
        _emailCodeController.text.trim(),
      );
      if (mounted) {
        setState(() => _emailVerified = true);
        ErrorHandler.showSuccess(context, 'Email verified successfully!');
        _checkAllVerified();
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showError(context, ErrorHandler.getErrorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingEmail = false);
      }
    }
  }

  Future<void> _sendPhoneVerification() async {
    if (_userPhone == null) return;

    setState(() => _isSendingPhone = true);

    try {
      await VerificationService.sendPhoneVerification(_userPhone!);
      if (mounted) {
        ErrorHandler.showSuccess(
          context,
          'Verification code sent to your phone!',
        );
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showError(context, ErrorHandler.getErrorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _isSendingPhone = false);
      }
    }
  }

  Future<void> _verifyPhone() async {
    if (_userPhone == null || _phoneCodeController.text.isEmpty) {
      ErrorHandler.showError(context, 'Please enter the verification code');
      return;
    }

    setState(() => _isLoadingPhone = true);

    try {
      await VerificationService.verifyPhone(
        _userPhone!,
        _phoneCodeController.text.trim(),
      );
      if (mounted) {
        setState(() => _phoneVerified = true);
        ErrorHandler.showSuccess(context, 'Phone verified successfully!');
        _checkAllVerified();
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showError(context, ErrorHandler.getErrorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingPhone = false);
      }
    }
  }

  void _checkAllVerified() {
    if (_emailVerified && _phoneVerified) {
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          ErrorHandler.showSuccess(context, 'All verifications complete!');
          context.go('/home');
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Your Account'),
        backgroundColor: Theme.of(context).colorScheme.secondary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: Responsive.padding(all: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Responsive.spacing(height: 24),
              // Header
              Icon(
                Icons.verified_user_outlined,
                size: Responsive.fontSize(80),
                color: Theme.of(context).colorScheme.primary,
              ),
              Responsive.spacing(height: 24),
              Text(
                'Verify Your Account',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              Responsive.spacing(height: 8),
              Text(
                'Please verify your email and phone number to continue',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              Responsive.spacing(height: 48),
              // Email Verification Section
              _buildVerificationSection(
                title: 'Email Verification',
                email: _userEmail,
                isVerified: _emailVerified,
                codeController: _emailCodeController,
                isLoading: _isLoadingEmail,
                isSending: _isSendingEmail,
                onSend: _sendEmailVerification,
                onVerify: _verifyEmail,
                icon: Icons.email_outlined,
              ),
              Responsive.spacing(height: 32),
              // Phone Verification Section
              _buildVerificationSection(
                title: 'Phone Verification',
                email: _userPhone,
                isVerified: _phoneVerified,
                codeController: _phoneCodeController,
                isLoading: _isLoadingPhone,
                isSending: _isSendingPhone,
                onSend: _sendPhoneVerification,
                onVerify: _verifyPhone,
                icon: Icons.phone_outlined,
              ),
              Responsive.spacing(height: 32),
              // Skip for now button (optional)
              TextButton(
                onPressed: () => context.go('/home'),
                child: const Text('Skip for now'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerificationSection({
    required String title,
    required String? email,
    required bool isVerified,
    required TextEditingController codeController,
    required bool isLoading,
    required bool isSending,
    required VoidCallback onSend,
    required VoidCallback onVerify,
    required IconData icon,
  }) {
    return Container(
      padding: Responsive.padding(all: 20),
      decoration: BoxDecoration(
        border: Border.all(
          color: isVerified
              ? Colors.green
              : Theme.of(context).colorScheme.outline,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(Responsive.radius(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: isVerified
                    ? Colors.green
                    : Theme.of(context).colorScheme.primary,
              ),
              Responsive.spacing(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              if (isVerified)
                Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: Responsive.fontSize(24),
                ),
            ],
          ),
          if (email != null) ...[
            Responsive.spacing(height: 8),
            Text(
              email,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (!isVerified) ...[
            Responsive.spacing(height: 16),
            TextFormField(
              controller: codeController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: 'Verification Code',
                hintText: 'Enter 6-digit code',
                prefixIcon: const Icon(Icons.lock_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Responsive.radius(12)),
                ),
              ),
            ),
            Responsive.spacing(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: isSending ? null : onSend,
                    child: isSending
                        ? SizedBox(
                            height: Responsive.fontSize(20),
                            width: Responsive.fontSize(20),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Send Code'),
                  ),
                ),
                Responsive.spacing(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : onVerify,
                    child: isLoading
                        ? SizedBox(
                            height: Responsive.fontSize(20),
                            width: Responsive.fontSize(20),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Verify'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
