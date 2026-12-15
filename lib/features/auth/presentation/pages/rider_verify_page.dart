import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../providers/auth_provider.dart';
import '../widgets/code_entry_view.dart';

/// Screen 22: rider enters the 4-digit code (demo: any 4 digits).
class RiderVerifyPage extends StatelessWidget {
  const RiderVerifyPage({super.key});

  Future<void> _submit(BuildContext context, String code) async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.verifyRiderCode(code);
    if (!context.mounted) return;
    if (ok) {
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.riderHome, (route) => false);
    } else {
      showAppSnackBar(context, auth.error ?? 'Enter all 4 digits');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final phone = auth.pendingPhone.isEmpty ? 'your phone' : auth.pendingPhone;

    return CodeEntryView(
      title: 'Enter the code',
      subtitle: 'We sent a 4-digit code to\n+92 $phone\n(Demo: any 4 digits)',
      buttonLabel: 'Verify & Sign in',
      loading: auth.loading,
      onSubmit: (code) => _submit(context, code),
      onResend: () => showAppSnackBar(context, 'A new code has been sent (demo)'),
    );
  }
}
