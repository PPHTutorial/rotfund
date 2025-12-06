import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/responsive.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms and Conditions'),
        backgroundColor: Theme.of(context).colorScheme.secondary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: Responsive.padding(all: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Terms and Conditions',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Responsive.spacing(height: 16),
              Text(
                'Last Updated: ${DateTime.now().year}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              Responsive.spacing(height: 24),
              // Placeholder content
              _buildSection(
                context,
                '1. Acceptance of Terms',
                'By accessing and using Rotfund, you accept and agree to be bound by the terms and provision of this agreement. If you do not agree to abide by the above, please do not use this service.',
              ),
              _buildSection(
                context,
                '2. Use License',
                'Permission is granted to temporarily use Rotfund for personal, non-commercial transitory viewing only. This is the grant of a license, not a transfer of title, and under this license you may not:\n\n• Modify or copy the materials\n• Use the materials for any commercial purpose\n• Attempt to decompile or reverse engineer any software\n• Remove any copyright or other proprietary notations',
              ),
              _buildSection(
                context,
                '3. Account Registration',
                'To access certain features of Rotfund, you must register for an account. You agree to:\n\n• Provide accurate, current, and complete information\n• Maintain and update your information to keep it accurate\n• Maintain the security of your password and identification\n• Accept all responsibility for activities that occur under your account',
              ),
              _buildSection(
                context,
                '4. Financial Services',
                'Rotfund provides financial services including but not limited to:\n\n• Wallet services for deposits and withdrawals\n• Group savings and contributions\n• Loan services\n\nAll transactions are subject to verification and approval. We reserve the right to refuse or cancel any transaction at our discretion.',
              ),
              _buildSection(
                context,
                '5. Privacy Policy',
                'Your use of Rotfund is also governed by our Privacy Policy. Please review our Privacy Policy to understand our practices regarding the collection and use of your personal information.',
              ),
              _buildSection(
                context,
                '6. Limitation of Liability',
                'In no event shall Rotfund or its suppliers be liable for any damages (including, without limitation, damages for loss of data or profit, or due to business interruption) arising out of the use or inability to use Rotfund, even if Rotfund or a Rotfund authorized representative has been notified orally or in writing of the possibility of such damage.',
              ),
              _buildSection(
                context,
                '7. Revisions',
                'Rotfund may revise these terms of service at any time without notice. By using Rotfund you are agreeing to be bound by the then current version of these terms of service.',
              ),
              _buildSection(
                context,
                '8. Contact Information',
                'If you have any questions about these Terms and Conditions, please contact us through our support channels.',
              ),
              Responsive.spacing(height: 32),
              // Accept Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.pop(true),
                  style: ElevatedButton.styleFrom(
                    padding: Responsive.padding(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        Responsive.radius(12),
                      ),
                    ),
                  ),
                  child: Text(
                    'I Accept',
                    style: TextStyle(
                      fontSize: Responsive.fontSize(16),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Responsive.spacing(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Padding(
      padding: Responsive.padding(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          Responsive.spacing(height: 8),
          Text(
            content,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }
}
