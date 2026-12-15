import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/widgets/crave_logo.dart';
import '../../domain/entities/user_role.dart';
import '../providers/auth_provider.dart';

/// Screen 1: yellow splash. Restores a saved login from Firebase and sends a
/// signed-in user straight to their home, everyone else to onboarding.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _goNext();
  }

  Future<void> _goNext() async {
    final auth = context.read<AuthProvider>();
    await Future.wait<void>([
      Future<void>.delayed(const Duration(milliseconds: 2200)),
      auth.restoreSession(),
    ]);
    if (!mounted) return;
    final user = auth.currentUser;
    final route = user == null
        ? AppRoutes.onboarding
        : (user.role == UserRole.rider ? AppRoutes.riderHome : AppRoutes.home);
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.yellow,
      body: Center(child: CraveLogo(height: 130)),
    );
  }
}
