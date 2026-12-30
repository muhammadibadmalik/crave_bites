import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../order_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'chat_screen.dart';
import 'tracking_screen.dart';

/// "Messages" tab: one rider chat per order, with a shortcut to tracking.
class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().currentUser?.id;
    return SafeArea(
      bottom: false,
      child: Column(children: [
        const TopBar('Messages'),
        Expanded(
          child: uid == null
              ? _empty('Log in to see your messages')
              : StreamBuilder<List<OrderInfo>>(
                  stream: OrdersService.I.myOrders(uid),
                  builder: (context, snap) {
                    if (snap.hasError) return _empty('Could not load messages');
                    if (!snap.hasData) {
                      return const Center(
                          child: CircularProgressIndicator(color: C.ink));
                    }
                    final orders = snap.data!;
                    if (orders.isEmpty) {
                      return _empty(
                          'No chats yet.\nPlace an order to chat with your rider.');
                    }
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      children: [
                        for (final o in orders)
                          InkWell(
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => ChatScreen(
                                        orderId: o.id, title: o.riderName))),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: const BoxDecoration(
                                  border: Border(
                                      bottom: BorderSide(color: C.line))),
                              child: Row(children: [
                                const RoundIcon('🛵', size: 20, color: C.soft),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                            '${o.riderName} (Rider) · Order #${o.number}',
                                            style: ts(13, w: FontWeight.w700)),
                                        Text(
                                            o.lastMessage.isEmpty
                                                ? 'Say hello to your rider'
                                                : o.lastMessage,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: ts(12, color: C.muted)),
                                      ]),
                                ),
                                IconButton(
                                  tooltip: 'Track order',
                                  onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              TrackingScreen(orderId: o.id))),
                                  icon: const Icon(Icons.local_shipping_outlined,
                                      size: 22),
                                ),
                              ]),
                            ),
                          ),
                      ],
                    );
                  },
                ),
        ),
      ]),
    );
  }

  Widget _empty(String msg) => Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Text(msg,
              textAlign: TextAlign.center,
              style: ts(13, color: C.muted, height: 1.6)),
        ),
      );
}
