import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/rider_order.dart';
import '../../domain/repositories/rider_repository.dart';
import '../widgets/rider_widgets.dart';

class RiderProfilePage extends StatelessWidget {
  const RiderProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) {
      return const Center(child: Text('Please sign in again.'));
    }
    return StreamBuilder<List<RiderOrder>>(
      stream: context.read<RiderRepository>().assignedOrders(user.id),
      builder: (context, snapshot) {
        final delivered = (snapshot.data ?? [])
            .where((order) => order.isDelivered)
            .toList();
        final weekAgo = DateTime.now().subtract(const Duration(days: 7));
        final recent = delivered.where(
          (order) =>
              order.deliveredAt != null && order.deliveredAt!.isAfter(weekAgo),
        );
        final weeklyEarnings = recent.fold<int>(
          0,
          (sum, order) => sum + order.deliveryFee,
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const SizedBox(height: 18),
            CircleAvatar(
              radius: 42,
              backgroundColor: RiderColors.accent,
              child: Text(
                user.name.isEmpty ? 'R' : user.name[0].toUpperCase(),
                style: riderText(
                  30,
                  weight: FontWeight.w700,
                  color: RiderColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              user.name,
              textAlign: TextAlign.center,
              style: riderText(20, weight: FontWeight.w700),
            ),
            Text(
              user.phone.isEmpty ? 'Rider account' : user.phone,
              textAlign: TextAlign.center,
              style: riderText(12, color: RiderColors.muted),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _ProfileStat(label: 'This week', value: 'Rs $weeklyEarnings'),
                _ProfileStat(label: 'Deliveries', value: '${delivered.length}'),
                const _ProfileStat(label: 'Rating', value: 'New'),
              ],
            ),
            const SizedBox(height: 20),
            _ProfileOption(
              icon: Icons.description_outlined,
              label: 'Documents',
              onTap: () => riderMessage(
                context,
                'Contact Crave Bites support to update your documents.',
              ),
            ),
            _ProfileOption(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Payout account',
              onTap: () => riderMessage(
                context,
                'Contact Crave Bites support to set up your payout account.',
              ),
            ),
            _ProfileOption(
              icon: Icons.two_wheeler_outlined,
              label: 'Vehicle details',
              onTap: () => riderMessage(
                context,
                'Contact Crave Bites support to update your vehicle details.',
              ),
            ),
            const SizedBox(height: 16),
            RiderActionButton(
              label: 'Log out',
              outlined: true,
              onPressed: () => _signOut(context),
            ),
            if (snapshot.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'Could not refresh delivery statistics.',
                  textAlign: TextAlign.center,
                  style: riderText(11, color: RiderColors.muted),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _signOut(BuildContext context) async {
    try {
      await context.read<AuthProvider>().signOut();
      if (!context.mounted) return;
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.role, (route) => false);
    } catch (_) {
      if (context.mounted) {
        riderMessage(context, 'Could not log out. Try again.');
      }
    }
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: RiderColors.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(value, style: riderText(14, weight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(label, style: riderText(10, color: RiderColors.muted)),
        ],
      ),
    ),
  );
}

class _ProfileOption extends StatelessWidget {
  const _ProfileOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    leading: Icon(icon, color: RiderColors.ink),
    title: Text(label, style: riderText(13, weight: FontWeight.w600)),
    trailing: const Icon(Icons.chevron_right, color: RiderColors.muted),
    onTap: onTap,
  );
}
