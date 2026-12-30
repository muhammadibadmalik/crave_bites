import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/rider_order.dart';

abstract final class RiderColors {
  static const accent = AppColors.yellow;
  static const softAccent = AppColors.yellowSoft;
  static const ink = AppColors.ink;
  static const muted = AppColors.muted;
  static const field = AppColors.field;
  static const line = AppColors.line;
  static const background = AppColors.background;
}

TextStyle riderText(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = RiderColors.ink,
}) => TextStyle(
  fontFamily: 'Poppins',
  fontSize: size,
  fontWeight: weight,
  color: color,
);

void riderMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class RiderOrderCard extends StatelessWidget {
  const RiderOrderCard({
    required this.order,
    this.onTap,
    this.action,
    this.secondaryAction,
    super.key,
  });

  final RiderOrder order;
  final VoidCallback? onTap;
  final Widget? action;
  final Widget? secondaryAction;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: RiderColors.line),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Order #${order.number}',
                    style: riderText(15, weight: FontWeight.w700),
                  ),
                ),
                Text(
                  'Rs ${order.deliveryFee}',
                  style: riderText(
                    14,
                    weight: FontWeight.w700,
                    color: RiderColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Pickup: Crave Bites, Hayatabad',
              style: riderText(12, color: RiderColors.muted),
            ),
            const SizedBox(height: 4),
            Text(
              'Drop-off: ${order.address.isEmpty ? 'Address unavailable' : order.address}',
              style: riderText(12, color: RiderColors.muted),
            ),
            const SizedBox(height: 4),
            Text(
              '${order.itemCount} ${order.itemCount == 1 ? 'item' : 'items'} · ${order.payment}',
              style: riderText(12, color: RiderColors.muted),
            ),
            if (action != null || secondaryAction != null) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  if (secondaryAction != null) ...[
                    Expanded(child: secondaryAction!),
                    const SizedBox(width: 8),
                  ],
                  if (action != null) Expanded(child: action!),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class RiderActionButton extends StatelessWidget {
  const RiderActionButton({
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.outlined = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final bool outlined;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 46,
    child: OutlinedButton(
      onPressed: busy ? null : onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: outlined ? Colors.white : RiderColors.accent,
        foregroundColor: RiderColors.ink,
        side: BorderSide(
          color: outlined ? RiderColors.line : RiderColors.accent,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: busy
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label, style: riderText(12, weight: FontWeight.w600)),
    ),
  );
}
