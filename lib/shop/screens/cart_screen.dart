
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/app_state.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/reusable_widgets.dart';
 
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
 
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
 
    return Column(children: [
      const CraveAppBar(title: 'My Cart'),
      Expanded(
        child: cart.isEmpty
            ? _Empty(onBrowse: () => context.read<AppState>().goTab(1))
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  const _AddressCard(),
                  Padding(
                    padding: const EdgeInsets.only(top: 18, bottom: 4),
                    child: Text('Your Order (${cart.count})',
                        style: AppText.heading(15)),
                  ),
                  for (final item in cart.items) _CartRow(item: item),
                  const SizedBox(height: 16),
                  _SummaryRow('Subtotal', money(cart.subtotal)),
                  _SummaryRow('Delivery fee', money(cart.deliveryFee)),
                  const Divider(height: 20, color: Color(0xFFCFD9D5)),
                  _SummaryRow('Total', money(cart.total), bold: true),
                ],
              ),
      ),
      if (!cart.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          child: SizedBox(
            width: double.infinity,
            child: CraveButton(
              label: 'Place Order',
              onPressed: () => Navigator.of(context).pushNamed('/checkout'),
            ),
          ),
        ),
    ]);
  }
}
 
class _AddressCard extends StatelessWidget {
  const _AddressCard();
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => Navigator.of(context).pushNamed('/location'),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: AppColors.yellow, borderRadius: BorderRadius.circular(24)),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Delivery to Home',
                  style: AppText.body(14, weight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text('House 12, University Road, Peshawar',
                  style: AppText.body(11)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: AppColors.ink, borderRadius: BorderRadius.circular(5)),
                child: Text('2.4 km',
                    style: AppText.body(10,
                        color: AppColors.yellow, weight: FontWeight.w700)),
              ),
            ]),
          ),
          const Icon(Icons.chevron_right),
        ]),
      ),
    );
  }
}
 
class _CartRow extends StatelessWidget {
  final CartItem item;
  const _CartRow({required this.item});
 
  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
            width: 62,
            height: 62,
            child: FoodPhoto(item.product)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.product.name,
                style: AppText.body(13, weight: FontWeight.w700)),
            if (item.options.isNotEmpty)
              Text(item.options, style: AppText.body(11, color: AppColors.muted)),
            const SizedBox(height: 10),
            Row(children: [
              QuantityStepper(
                qty: item.qty,
                onMinus: () => cart.changeQty(item, -1),
                onPlus: () => cart.changeQty(item, 1),
              ),
              const SizedBox(width: 16),
              Text(money(item.lineTotal), style: AppText.price),
            ]),
          ]),
        ),
        GestureDetector(
          onTap: () => cart.remove(item),
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(Icons.close, size: 18, color: AppColors.muted),
          ),
        ),
      ]),
    );
  }
}
 
class _SummaryRow extends StatelessWidget {
  final String label, value;
  final bool bold;
  const _SummaryRow(this.label, this.value, {this.bold = false});
  @override
  Widget build(BuildContext context) {
    final style = bold
        ? AppText.body(15, weight: FontWeight.w700)
        : AppText.body(13, color: AppColors.muted);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(label, style: style), Text(value, style: style)]),
    );
  }
}
 
class _Empty extends StatelessWidget {
  final VoidCallback onBrowse;
  const _Empty({required this.onBrowse});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.shopping_cart_outlined,
              size: 60, color: AppColors.muted),
          const SizedBox(height: 10),
          Text('Your cart is empty', style: AppText.heading(22)),
          const SizedBox(height: 4),
          Text('Add something tasty from the menu.', style: AppText.sub),
          const SizedBox(height: 18),
          CraveButton(label: 'Browse Menu', onPressed: onBrowse),
        ]),
      ),
    );
  }
}
 