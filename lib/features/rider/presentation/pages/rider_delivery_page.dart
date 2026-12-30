import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../orders/order_service.dart';
import '../../../../orders/widgets.dart' show MapView;
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/repositories/rider_repository.dart';
import '../widgets/rider_widgets.dart';
import 'rider_chat_page.dart';

class RiderDeliveryPage extends StatefulWidget {
  const RiderDeliveryPage({required this.orderId, super.key});

  final String orderId;

  @override
  State<RiderDeliveryPage> createState() => _RiderDeliveryPageState();
}

class _RiderDeliveryPageState extends State<RiderDeliveryPage> {
  static const _steps = [
    ('Head to the restaurant', 'Crave Bites, Hayatabad', 'Picked up order'),
    ('Deliver to customer', '', 'Arrived at customer'),
    ('Hand over the order', 'Collect cash on delivery', 'Mark as delivered'),
    ('Delivery completed', 'Great work!', 'Back to orders'),
  ];

  bool _busy = false;

  Future<void> _advance(int currentStep) async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    setState(() => _busy = true);
    try {
      await context.read<RiderRepository>().advanceDelivery(
        orderId: widget.orderId,
        riderId: user.id,
        currentStep: currentStep,
      );
      if (!mounted) return;
      if (currentStep == 2) {
        riderMessage(context, 'Delivery marked as complete.');
      }
    } on StateError catch (error) {
      if (mounted) riderMessage(context, error.message.toString());
    } catch (_) {
      if (mounted) {
        riderMessage(
          context,
          'Could not update this delivery. Check your connection.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _callCustomer(String phone) async {
    if (phone.isEmpty) {
      riderMessage(context, 'The customer did not provide a phone number.');
      return;
    }
    try {
      final launched = await launchUrl(Uri(scheme: 'tel', path: phone));
      if (!mounted) return;
      if (!launched) {
        riderMessage(context, 'Could not open the phone app.');
      }
    } catch (_) {
      if (mounted) riderMessage(context, 'Could not open the phone app.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) return const _DeliveryMessage('Please sign in again.');

    return Scaffold(
      backgroundColor: RiderColors.background,
      appBar: AppBar(
        backgroundColor: RiderColors.background,
        title: Text(
          'Active delivery',
          style: riderText(17, weight: FontWeight.w700),
        ),
      ),
      body: StreamBuilder(
        stream: context.read<RiderRepository>().order(widget.orderId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const _DeliveryMessage('Could not load this delivery.');
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: RiderColors.ink),
            );
          }
          final order = snapshot.data;
          if (order == null) {
            return const _DeliveryMessage(
              'This delivery is no longer available.',
            );
          }

          final step = order.step;
          final current = _steps[step];
          final description = current.$2.isEmpty
              ? (order.address.isEmpty ? 'Address unavailable' : order.address)
              : current.$2;
          final isDone = step == _steps.length - 1;
          final actionLabel = isDone ? 'Back to orders' : current.$3;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const MapView(),
                      const SizedBox(height: 14),
                      Text(
                        'Step ${step + 1} of ${_steps.length}',
                        style: riderText(
                          12,
                          weight: FontWeight.w600,
                          color: RiderColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        current.$1,
                        style: riderText(19, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: riderText(13, color: RiderColors.muted),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: List.generate(
                          _steps.length,
                          (index) => Expanded(
                            child: Container(
                              height: 5,
                              margin: const EdgeInsets.only(right: 5),
                              decoration: BoxDecoration(
                                color: index <= step
                                    ? RiderColors.accent
                                    : RiderColors.line,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: RiderColors.line),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: RiderColors.softAccent,
                              child: Icon(
                                Icons.person_outline,
                                color: RiderColors.ink,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.customerName,
                                    style: riderText(
                                      13,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Order #${order.number} · ${money(order.total)}',
                                    style: riderText(
                                      11,
                                      color: RiderColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Call customer',
                              onPressed: () => _callCustomer(order.phone),
                              icon: const Icon(Icons.phone_outlined),
                            ),
                            IconButton(
                              tooltip: 'Message customer',
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => RiderChatPage(
                                    orderId: order.id,
                                    customerName: order.customerName,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.chat_bubble_outline),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        order.payment == 'Cash on Delivery'
                            ? 'Collect cash on delivery · ${money(order.total)}'
                            : order.payment,
                        style: riderText(12, color: RiderColors.muted),
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: RiderActionButton(
                  label: actionLabel,
                  busy: _busy,
                  onPressed: isDone
                      ? () => Navigator.of(context).pop()
                      : () => _advance(step),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DeliveryMessage extends StatelessWidget {
  const _DeliveryMessage(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: RiderColors.background,
    body: Center(child: Text(message, style: riderText(14))),
  );
}
