import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../constants/app_colors.dart';
import '../routes/app_routes.dart';
import 'crave_logo.dart';
import 'primary_button.dart';

/// Temporary page for screens that belong to other modules.
/// Delete a route from AppRouter's placeholder cases when its real page exists.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title, required this.note});

  final String title;
  final String note;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CraveLogo(),
              const Spacer(),
              Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(note, style: const TextStyle(color: AppColors.muted)),
              if (user != null) ...[
                const SizedBox(height: 16),
                Text('Signed in as ${user.name} (${user.role.name})'),
              ],
              const Spacer(),
              PrimaryButton(
                label: 'Log out',
                onPressed: () async {
                  await auth.signOut();
                  if (context.mounted) {
                    Navigator.of(context)
                        .pushNamedAndRemoveUntil(AppRoutes.role, (route) => false);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
