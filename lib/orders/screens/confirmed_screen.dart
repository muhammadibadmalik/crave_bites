import 'package:flutter/material.dart';

import '../nav.dart';
import '../order_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'tracking_screen.dart';

class ConfirmedScreen extends StatelessWidget {
  const ConfirmedScreen({super.key, required this.order});
  final OrderInfo order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('✅', style: TextStyle(fontSize: 90)),
                  const SizedBox(height: 18),
                  Text('Order Confirmed!',
                      style: ts(22, w: FontWeight.w700, spacing: -0.4)),
                  const SizedBox(height: 4),
                  Text(
                    'Order #${o.number}\n${money(o.total)} · ${o.payment}\nEstimated delivery: 30 minutes',
                    textAlign: TextAlign.center,
                    style: ts(13, color: C.muted, height: 1.6),
                  ),
                ]),
              ),
            ),
          ),
          Footer(children: [
            AppButton('Track Order',
                onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => TrackingScreen(orderId: o.id)))),
            AppButton('Back to Home',
                kind: BtnKind.yellow, onPressed: () => goHome(context)),
          ]),
        ]),
      ),
    );
  }
}
