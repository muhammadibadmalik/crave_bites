import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../../../../core/widgets/primary_button.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_page_scaffold.dart';

/// Screen 6: real email verification. Firebase emails a link at sign up; the
/// user opens it, comes back and taps Continue.
class VerifyPage extends StatelessWidget {
  const VerifyPage({super.key});

  Future<void> _continue(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.checkEmailVerified();
    if (!context.mounted) return;
    if (ok) {
      showAppSnackBar(context, 'Email verified');
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
    } else {
      showAppSnackBar(
        context,
        auth.error ?? 'Not verified yet. Open the link in your email, then tap Continue.',
      );
    }
  }

  Future<void> _resend(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.sendEmailVerification();
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      ok ? 'Verification email sent again' : (auth.error ?? 'Could not send the email'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final email = auth.pendingEmail.isEmpty ? 'your email' : auth.pendingEmail;

    return AuthPageScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            'Verify your email',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            'We sent a verification link to\n$email\n\n'
            'Open the link, then come back and tap Continue. '
            'Check your spam folder if you cannot find it.',
            style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.5),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: auth.loading ? null : () => _resend(context),
            child: const Text('Resend email'),
          ),
        ],
      ),
      footer: PrimaryButton(
        label: 'Continue',
        loading: auth.loading,
        onPressed: () => _continue(context),
      ),
    );
  }
}
