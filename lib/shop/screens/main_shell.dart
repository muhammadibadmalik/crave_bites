import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../orders/screens/inbox_screen.dart';
import '../../orders/order_service.dart';
import '../../orders/screens/tracking_screen.dart';
import '../providers/app_state.dart';
import '../providers/cart_provider.dart';
import '../providers/menu_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/reusable_widgets.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'menu_screen.dart';

/// Bottom-tab shell for the customer after login (Module B: Home, Menu, Cart).
/// Uses Ibad's AuthProvider for the user instead of FirebaseAuth directly.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  void initState() {
    super.initState();
    // Start listening to the Firestore menu (falls back to sample data on error).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MenuProvider>().start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<AppState>().tab;
    final user = context.watch<AuthProvider>().currentUser;
    final name = (user?.name.isNotEmpty ?? false) ? user!.name : 'Guest';

    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: [
          HomeScreen(userName: name),
          const MenuScreen(),
          const InboxScreen(),
          const CartScreen(),
          _ProfileTab(
            userId: user?.id ?? '',
            name: name,
            email: user?.email ?? '',
            phone: user?.phone ?? '',
          ),
        ],
      ),
      bottomNavigationBar: const CraveBottomNav(),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
  });

  final String userId;
  final String name;
  final String email;
  final String phone;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CraveAppBar(title: 'Profile'),
        Expanded(
          child: userId.isEmpty
              ? const Center(child: Text('Sign in to view your profile.'))
              : StreamBuilder<List<OrderInfo>>(
                  stream: OrdersService.I.myOrders(userId),
                  builder: (context, snapshot) {
                    final orders = snapshot.data ?? const <OrderInfo>[];
                    final spent = orders.fold<int>(
                      0,
                      (total, order) => total + order.total,
                    );
                    final delivered = orders
                        .where((order) => order.status == 'delivered')
                        .length;

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: AppColors.line),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                radius: 32,
                                backgroundColor: AppColors.yellow,
                                child: Icon(
                                  Icons.person,
                                  size: 32,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name, style: AppText.heading(18)),
                                    if (email.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        email,
                                        style: AppText.body(
                                          12,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            _ProfileStat(
                              label: 'Orders',
                              value: '${orders.length}',
                            ),
                            const SizedBox(width: 10),
                            _ProfileStat(
                              label: 'Delivered',
                              value: '$delivered',
                            ),
                            const SizedBox(width: 10),
                            _ProfileStat(label: 'Spent', value: money(spent)),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text('Account details', style: AppText.heading(16)),
                        const SizedBox(height: 8),
                        _AccountDetail(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: email.isEmpty ? 'Not provided' : email,
                        ),
                        _AccountDetail(
                          icon: Icons.phone_outlined,
                          label: 'Phone',
                          value: phone.isEmpty ? 'Not provided' : phone,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Recent orders',
                                style: AppText.heading(16),
                              ),
                            ),
                            if (orders.isNotEmpty)
                              Text(
                                'Latest ${orders.length < 3 ? orders.length : 3}',
                                style: AppText.body(11, color: AppColors.muted),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (snapshot.hasError)
                          const _ProfileNotice(
                            'Could not load your orders. Check your connection.',
                          )
                        else if (!snapshot.hasData)
                          const Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.ink,
                              ),
                            ),
                          )
                        else if (orders.isEmpty)
                          const _ProfileNotice(
                            'Your orders and delivery updates will appear here.',
                          )
                        else
                          for (final order in orders.take(3))
                            _RecentOrderCard(order: order),
                        const SizedBox(height: 18),
                        OutlinedButton.icon(
                          onPressed: () => _signOut(context),
                          icon: const Icon(Icons.logout),
                          label: const Text('Sign out'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.ink,
                            side: const BorderSide(color: AppColors.line),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    context.read<AppState>().goTab(0);
    context.read<CartProvider>().clear();
    try {
      await auth.signOut();
      if (!context.mounted) return;
      navigator.pushNamedAndRemoveUntil(AppRoutes.role, (route) => false);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not sign out. Please try again.')),
      );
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
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(13, weight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(label, style: AppText.body(10, color: AppColors.muted)),
        ],
      ),
    ),
  );
}

class _AccountDetail extends StatelessWidget {
  const _AccountDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: AppColors.ink),
    title: Text(label, style: AppText.body(11, color: AppColors.muted)),
    subtitle: Text(value, style: AppText.body(13, weight: FontWeight.w600)),
  );
}

class _RecentOrderCard extends StatelessWidget {
  const _RecentOrderCard({required this.order});

  final OrderInfo order;

  @override
  Widget build(BuildContext context) {
    final status = order.status.replaceAll('_', ' ');
    final displayStatus = status.isEmpty
        ? 'Order status unavailable'
        : '${status[0].toUpperCase()}${status.substring(1)}';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.line),
      ),
      child: ListTile(
        title: Text(
          'Order #${order.number}',
          style: AppText.body(13, weight: FontWeight.w700),
        ),
        subtitle: Text(
          '$displayStatus · ${money(order.total)}',
          style: AppText.body(11, color: AppColors.muted),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TrackingScreen(orderId: order.id),
          ),
        ),
      ),
    );
  }
}

class _ProfileNotice extends StatelessWidget {
  const _ProfileNotice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppColors.line),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: AppText.body(12, color: AppColors.muted),
    ),
  );
}

/// Placeholder for screens owned by Module C (Izaz): checkout, location, messages.
class ShopPlaceholder extends StatelessWidget {
  const ShopPlaceholder(this.name, {super.key, this.tab = false});
  final String name;
  final bool tab;

  @override
  Widget build(BuildContext context) {
    final body = Center(child: Text(name, style: AppText.heading(16)));
    return tab
        ? Column(
            children: [
              CraveAppBar(title: name),
              Expanded(child: body),
            ],
          )
        : Scaffold(
            body: Column(
              children: [
                CraveAppBar(title: name, showBack: true),
                Expanded(child: body),
              ],
            ),
          );
  }
}
