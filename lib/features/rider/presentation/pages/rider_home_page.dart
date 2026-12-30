import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/rider_order.dart';
import '../../domain/repositories/rider_repository.dart';
import '../widgets/rider_widgets.dart';
import 'rider_chat_page.dart';
import 'rider_delivery_page.dart';
import 'rider_profile_page.dart';

class RiderHomePage extends StatefulWidget {
  const RiderHomePage({super.key});

  @override
  State<RiderHomePage> createState() => _RiderHomePageState();
}

class _RiderHomePageState extends State<RiderHomePage> {
  int _selectedTab = 0;
  final Set<String> _declined = {};

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please sign in again to access rider tools.'),
        ),
      );
    }
    final pages = [
      _RiderDashboard(
        riderId: user.id,
        riderName: user.name,
        declined: _declined,
        onDecline: (order) {
          setState(() => _declined.add(order.id));
          riderMessage(context, 'Order #${order.number} declined.');
        },
        onAccept: _accept,
        onOpenOrder: _openOrder,
      ),
      _RiderOrdersTab(riderId: user.id, onOpenOrder: _openOrder),
      const RiderChatList(),
      const RiderProfilePage(),
    ];

    return Scaffold(
      backgroundColor: RiderColors.background,
      appBar: _selectedTab == 0
          ? null
          : AppBar(
              backgroundColor: RiderColors.background,
              title: Text(
                const ['Home', 'Orders', 'Chat', 'Profile'][_selectedTab],
                style: riderText(18, weight: FontWeight.w700),
              ),
            ),
      body: SafeArea(top: _selectedTab == 0, child: pages[_selectedTab]),
      bottomNavigationBar: _RiderBottomNavigation(
        selected: _selectedTab,
        onSelect: (index) => setState(() => _selectedTab = index),
      ),
    );
  }

  Future<void> _accept(
    RiderOrder order,
    String riderId,
    String riderName,
  ) async {
    try {
      await context.read<RiderRepository>().acceptOrder(
        orderId: order.id,
        riderId: riderId,
        riderName: riderName,
      );
      if (!mounted) return;
      riderMessage(context, 'Order #${order.number} accepted.');
      _openOrder(order);
    } on StateError catch (error) {
      if (mounted) riderMessage(context, error.message);
    } catch (_) {
      if (mounted) {
        riderMessage(
          context,
          'Could not accept the order. Check your connection.',
        );
      }
    }
  }

  void _openOrder(RiderOrder order) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RiderDeliveryPage(orderId: order.id),
      ),
    );
  }
}

class _RiderDashboard extends StatefulWidget {
  const _RiderDashboard({
    required this.riderId,
    required this.riderName,
    required this.declined,
    required this.onDecline,
    required this.onAccept,
    required this.onOpenOrder,
  });

  final String riderId;
  final String riderName;
  final Set<String> declined;
  final ValueChanged<RiderOrder> onDecline;
  final Future<void> Function(RiderOrder, String, String) onAccept;
  final ValueChanged<RiderOrder> onOpenOrder;

  @override
  State<_RiderDashboard> createState() => _RiderDashboardState();
}

class _RiderDashboardState extends State<_RiderDashboard> {
  bool _changingOnline = false;

  Future<void> _toggleOnline(bool online) async {
    setState(() => _changingOnline = true);
    try {
      await context.read<RiderRepository>().setOnline(widget.riderId, online);
    } catch (_) {
      if (mounted) riderMessage(context, 'Could not update your availability.');
    } finally {
      if (mounted) setState(() => _changingOnline = false);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<bool>(
    stream: context.read<RiderRepository>().onlineStatus(widget.riderId),
    builder: (context, onlineSnapshot) {
      final isOnline = onlineSnapshot.data ?? false;
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greeting(),
                      style: riderText(12, color: RiderColors.muted),
                    ),
                    Text(
                      widget.riderName,
                      style: riderText(22, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              _OnlineSwitch(
                online: isOnline,
                busy: _changingOnline,
                onChanged: _toggleOnline,
              ),
            ],
          ),
          if (onlineSnapshot.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Could not load your availability.',
                style: riderText(11, color: Colors.red),
              ),
            ),
          const SizedBox(height: 18),
          StreamBuilder<List<RiderOrder>>(
            stream: context.read<RiderRepository>().assignedOrders(
              widget.riderId,
            ),
            builder: (context, snapshot) {
              final assigned = snapshot.data ?? const <RiderOrder>[];
              final today = DateTime.now();
              final todayDelivered = assigned.where(
                (order) =>
                    order.isDelivered &&
                    order.deliveredAt?.year == today.year &&
                    order.deliveredAt?.month == today.month &&
                    order.deliveredAt?.day == today.day,
              );
              final earnings = todayDelivered.fold<int>(
                0,
                (sum, order) => sum + order.deliveryFee,
              );
              return Row(
                children: [
                  _DashboardStat(label: 'Today', value: 'Rs $earnings'),
                  _DashboardStat(
                    label: 'Deliveries',
                    value: '${todayDelivered.length}',
                  ),
                  const _DashboardStat(label: 'Rating', value: 'New'),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          Text(
            'Delivery requests',
            style: riderText(16, weight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          if (!isOnline)
            _OfflineNotice(onGoOnline: () => _toggleOnline(true))
          else
            StreamBuilder<List<RiderOrder>>(
              stream: context.read<RiderRepository>().availableOrders(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const _InlineNotice(
                    'Could not load delivery requests. Check Firestore settings.',
                    icon: Icons.cloud_off_outlined,
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(color: RiderColors.ink),
                    ),
                  );
                }
                final available = (snapshot.data ?? [])
                    .where((order) => !widget.declined.contains(order.id))
                    .toList();
                if (available.isEmpty) {
                  return const _InlineNotice(
                    'No new requests right now. We will show them here.',
                    icon: Icons.delivery_dining_outlined,
                  );
                }
                return Column(
                  children: [
                    for (final order in available)
                      RiderOrderCard(
                        order: order,
                        secondaryAction: RiderActionButton(
                          label: 'Decline',
                          outlined: true,
                          onPressed: () => widget.onDecline(order),
                        ),
                        action: RiderActionButton(
                          label: 'Accept',
                          onPressed: () => widget.onAccept(
                            order,
                            widget.riderId,
                            widget.riderName,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      );
    },
  );

  String _greeting() {
    final hour = TimeOfDay.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _RiderOrdersTab extends StatelessWidget {
  const _RiderOrdersTab({required this.riderId, required this.onOpenOrder});

  final String riderId;
  final ValueChanged<RiderOrder> onOpenOrder;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<RiderOrder>>(
    stream: context.read<RiderRepository>().assignedOrders(riderId),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const _InlineNotice(
          'Could not load your orders.',
          icon: Icons.cloud_off_outlined,
        );
      }
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(
          child: CircularProgressIndicator(color: RiderColors.ink),
        );
      }
      final orders = snapshot.data ?? const <RiderOrder>[];
      if (orders.isEmpty) {
        return const _InlineNotice(
          'Orders you accept will appear here.',
          icon: Icons.receipt_long_outlined,
        );
      }
      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
        children: [
          for (final order in orders)
            RiderOrderCard(
              order: order,
              onTap: () => onOpenOrder(order),
              action: RiderActionButton(
                label: order.isDelivered
                    ? 'View delivery'
                    : 'Continue delivery',
                onPressed: () => onOpenOrder(order),
              ),
            ),
        ],
      );
    },
  );
}

class _OnlineSwitch extends StatelessWidget {
  const _OnlineSwitch({
    required this.online,
    required this.busy,
    required this.onChanged,
  });

  final bool online;
  final bool busy;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(22),
    onTap: busy ? null : () => onChanged(!online),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: online ? RiderColors.softAccent : Colors.white,
        border: Border.all(
          color: online ? RiderColors.accent : RiderColors.line,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          if (busy)
            const SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(
              Icons.circle,
              size: 10,
              color: online ? RiderColors.ink : RiderColors.muted,
            ),
          const SizedBox(width: 7),
          Text(
            online ? 'Online' : 'Offline',
            style: riderText(12, weight: FontWeight.w600),
          ),
        ],
      ),
    ),
  );
}

class _DashboardStat extends StatelessWidget {
  const _DashboardStat({required this.label, required this.value});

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

class _OfflineNotice extends StatelessWidget {
  const _OfflineNotice({required this.onGoOnline});

  final VoidCallback onGoOnline;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: RiderColors.line),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        const Icon(Icons.bedtime_outlined, size: 30, color: RiderColors.muted),
        const SizedBox(height: 8),
        Text("You're offline", style: riderText(15, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          'Go online to start receiving delivery requests.',
          textAlign: TextAlign.center,
          style: riderText(12, color: RiderColors.muted),
        ),
        const SizedBox(height: 12),
        RiderActionButton(label: 'Go online', onPressed: onGoOnline),
      ],
    ),
  );
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice(this.message, {required this.icon});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: RiderColors.line),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Icon(icon, size: 30, color: RiderColors.muted),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: riderText(12, color: RiderColors.muted),
        ),
      ],
    ),
  );
}

class _RiderBottomNavigation extends StatelessWidget {
  const _RiderBottomNavigation({
    required this.selected,
    required this.onSelect,
  });

  final int selected;
  final ValueChanged<int> onSelect;

  static const _items = [
    (Icons.home_outlined, 'Home'),
    (Icons.receipt_long_outlined, 'Orders'),
    (Icons.chat_bubble_outline, 'Chat'),
    (Icons.person_outline, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: RiderColors.line)),
    ),
    child: SafeArea(
      top: false,
      child: Row(
        children: [
          for (var index = 0; index < _items.length; index++)
            Expanded(
              child: InkWell(
                onTap: () => onSelect(index),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: index == selected
                        ? RiderColors.accent
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _items[index].$1,
                        color: index == selected
                            ? RiderColors.ink
                            : AppColors.muted,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _items[index].$2,
                        style: riderText(
                          10,
                          weight: index == selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: index == selected
                              ? RiderColors.ink
                              : AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
