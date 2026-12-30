import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/app_state.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/reusable_widgets.dart';

class ProductScreen extends StatefulWidget {
  final Product product;
  const ProductScreen({super.key, required this.product});
  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  int _sauce = 0;
  final Set<int> _toppings = {};
  int _qty = 1;

  bool get _hasSauce => widget.product.category != 'Dessert';

  int get _unitPrice =>
      widget.product.price +
      _toppings.fold(0, (n, i) => n + kToppings[i].price);

  String get _options => [
        if (_hasSauce) kSauces[_sauce].name,
        for (final i in (_toppings.toList()..sort())) kToppings[i].name,
      ].join(', ');

  void _addToCart() => context.read<CartProvider>().add(
      product: widget.product,
      options: _options,
      unitPrice: _unitPrice,
      qty: _qty);

  void _add() {
    _addToCart();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Added to cart')));
    Navigator.of(context).pop();
  }

  void _buyNow() {
    _addToCart();
    Navigator.of(context).pushReplacementNamed('/checkout');
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final fav = context.watch<AppState>().isFavorite(p.id);

    return Scaffold(
      body: Column(children: [
        const CraveAppBar(title: 'Details', showBack: true),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
          FoodPhoto(p, height: 210),
          const SizedBox(height: 16),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, style: AppText.heading(18)),
                Text(p.category, style: AppText.sub),
              ]),
            ),
            IconButton(
              tooltip: 'Favourite',
              onPressed: () => context.read<AppState>().toggleFavorite(p.id),
              icon: Icon(Icons.favorite,
                  size: 26,
                  color: fav ? AppColors.heart : const Color(0xFFC5CFCA)),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            QuantityStepper(
              qty: _qty,
              onMinus: () => setState(() {
                if (_qty > 1) _qty--;
              }),
              onPlus: () => setState(() => _qty++),
            ),
            const SizedBox(width: 16),
            Text(money(p.price), style: AppText.price),
          ]),
          if (_hasSauce) ...[
            _heading('Sauce'),
            _ChoiceBox(children: [
              for (var i = 0; i < kSauces.length; i++)
                _Choice(
                  label: kSauces[i].name,
                  price: kSauces[i].price,
                  selected: _sauce == i,
                  radio: true,
                  onTap: () => setState(() => _sauce = i),
                ),
            ]),
          ],
          _heading('Add a Topping?'),
          _ChoiceBox(children: [
            for (var i = 0; i < kToppings.length; i++)
              _Choice(
                label: kToppings[i].name,
                price: kToppings[i].price,
                selected: _toppings.contains(i),
                radio: false,
                onTap: () => setState(() =>
                    _toppings.contains(i) ? _toppings.remove(i) : _toppings.add(i)),
              ),
          ]),
            ],
          ),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          child: Row(children: [
            Expanded(child: CraveButton(label: 'Add to Cart', onPressed: _add)),
            const SizedBox(width: 10),
            Expanded(
              child: CraveButton(
                  yellow: true,
                  label: 'Buy Now · ${money(_unitPrice * _qty)}',
                  onPressed: _buyNow),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _heading(String t) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 10),
        child: Text(t, style: AppText.heading(15)),
      );
}

class _ChoiceBox extends StatelessWidget {
  final List<Widget> children;
  const _ChoiceBox({required this.children});
  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.line),
            children[i],
          ],
        ]),
      );
}

class _Choice extends StatelessWidget {
  final String label;
  final int price;
  final bool selected, radio;
  final VoidCallback onTap;
  const _Choice(
      {required this.label,
      required this.price,
      required this.selected,
      required this.radio,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final icon = radio
        ? (selected ? Icons.radio_button_checked : Icons.radio_button_off)
        : (selected ? Icons.check_box : Icons.check_box_outline_blank);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Icon(icon, size: 20, color: AppColors.ink),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppText.body(13))),
          Text(money(price), style: AppText.body(13, weight: FontWeight.w600)),
        ]),
      ),
    );
  }
}
