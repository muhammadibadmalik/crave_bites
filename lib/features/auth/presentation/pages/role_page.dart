import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/widgets/crave_logo.dart';
import '../widgets/role_card.dart';

/// Screen 3: choose Customer or Rider.
class RolePage extends StatelessWidget {
  const RolePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CraveLogo(height: 32),
              const SizedBox(height: 32),
              const Text(
                'How do you want to use Crave Bites?',
                style: TextStyle(fontSize: 26, height: 1.25, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose an option to continue.',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              RoleCard(
                label: 'CUSTOMER',
                headline: 'Order food, track your rider and chat',
                emoji: '🍔',
                background: AppColors.yellow,
                textColor: AppColors.ink,
                labelColor: AppColors.ink,
                arrowBackground: AppColors.ink,
                arrowColor: Colors.white,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.login),
              ),
              const SizedBox(height: 16),
              RoleCard(
                label: 'RIDER',
                headline: 'Accept orders, navigate and deliver',
                emoji: '🛵',
                background: AppColors.ink,
                textColor: Colors.white,
                labelColor: AppColors.yellow,
                arrowBackground: AppColors.yellow,
                arrowColor: AppColors.ink,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.riderWelcome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
