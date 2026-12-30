import 'package:flutter/material.dart';

import '../order_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'chat_screen.dart';

/// Order status screen. The status comes live from Firestore (StreamBuilder).
class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key, required this.orderId});
  final String orderId;

  static const steps = [
    ['Order placed', 'We have received your order'],
    ['Preparing', 'The kitchen is cooking your food'],
    ['On the way', 'Your rider has picked up the order'],
    ['Delivered', 'Enjoy your meal!'],
  ];

  Widget _stepRow(int i, int step) {
    final done = i <= step;
    final last = i == steps.length - 1;
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 24,
          child: Column(children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: done ? C.ink : C.line, shape: BoxShape.circle),
              child: done
                  ? Text('✓', style: ts(12, color: Colors.white))
                  : null,
            ),
            if (!last)
              Expanded(child: Container(width: 2, color: done ? C.ink : C.line)),
          ]),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(steps[i][0],
                  style: ts(13,
                      w: FontWeight.w700, color: done ? C.ink : C.muted)),
              Text(steps[i][1], style: ts(11, color: C.muted)),
            ]),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Column(children: [
          TopBar('Track Order', onBack: () => Navigator.maybePop(context)),
          Expanded(
            child: StreamBuilder<OrderInfo?>(
              stream: OrdersService.I.orderStream(orderId),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(
                      child: Text('Could not load the order.',
                          style: ts(13, color: C.muted)));
                }
                if (!snap.hasData) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(color: C.ink));
                  }
                  return Center(
                      child: Text('No active order',
                          style: ts(16, w: FontWeight.w700)));
                }
                final order = snap.data!;
                final step = OrdersService.statuses
                    .indexOf(order.status)
                    .clamp(0, steps.length - 1)
                    .toInt();
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const MapView(),
                        H3('Order #${order.number}'),
                        for (int i = 0; i < steps.length; i++) _stepRow(i, step),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              color: C.field,
                              borderRadius: BorderRadius.circular(14)),
                          child: Row(children: [
                            const RoundIcon('🛵'),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(order.riderName,
                                        style: ts(13, w: FontWeight.w700)),
                                    Text('Chat in the app. Your number stays private.',
                                        style: ts(11, color: C.muted)),
                                  ]),
                            ),
                            IconButton(
                              onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => ChatScreen(
                                          orderId: order.id,
                                          title: order.riderName))),
                              icon: const Icon(Icons.chat_bubble_outline,
                                  size: 22),
                            ),
                          ]),
                        ),
                      ]),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
