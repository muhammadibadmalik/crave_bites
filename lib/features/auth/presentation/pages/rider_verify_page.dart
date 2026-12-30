import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../providers/auth_provider.dart';
import '../widgets/code_entry_view.dart';

/// Screen 22: rider enters the Firebase phone verification code.
class RiderVerifyPage extends StatelessWidget {
  const RiderVerifyPage({super.key});

  Future<void> _submit(BuildContext context, String code) async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.verifyRiderCode(code);
    if (!context.mounted) return;
    if (ok) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.riderHome, (route) => false);
    } else {
      showAppSnackBar(context, auth.error ?? 'Enter all 6 digits');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final phone = auth.pendingPhone.isEmpty
        ? 'your phone'
        : '+92 ${auth.pendingPhone}';

    return CodeEntryView(
      title: 'Enter the code',
      subtitle: 'We sent a 6-digit code to\n$phone',
      buttonLabel: 'Verify & Sign in',
      codeLength: 6,
      loading: auth.loading,
      onSubmit: (code) => _submit(context, code),
      onResend: () async {
        final ok = await auth.requestRiderCode(
          auth.pendingPhone,
          riderName: auth.pendingRiderName,
        );
        if (!context.mounted) return;
        showAppSnackBar(
          context,
          ok
              ? 'A new verification code was sent.'
              : auth.error ?? 'Could not resend the code.',
        );
      },
    );
  }
}
