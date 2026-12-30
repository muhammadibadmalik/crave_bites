import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../shop/providers/cart_provider.dart';
import '../order_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'confirmed_screen.dart';

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue nw) {
    var d = nw.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 16) d = d.substring(0, 16);
    final b = StringBuffer();
    for (int i = 0; i < d.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(d[i]);
    }
    final s = b.toString();
    return TextEditingValue(
        text: s, selection: TextSelection.collapsed(offset: s.length));
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue nw) {
    var d = nw.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 4) d = d.substring(0, 4);
    final s = d.length > 2 ? '${d.substring(0, 2)}/${d.substring(2)}' : d;
    return TextEditingValue(
        text: s, selection: TextSelection.collapsed(offset: s.length));
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController street = TextEditingController();
  final TextEditingController city = TextEditingController(text: 'Peshawar');
  final TextEditingController phone = TextEditingController();
  final TextEditingController card = TextEditingController();
  final TextEditingController cname = TextEditingController();
  final TextEditingController exp = TextEditingController();
  final TextEditingController cvv = TextEditingController();

  String payment = 'Cash on Delivery';
  final Map<String, String> errors = {};
  bool _busy = false;
  bool _placed = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    if (user != null && user.phone.isNotEmpty) phone.text = user.phone;
  }

  @override
  void dispose() {
    for (final c in [street, city, phone, card, cname, exp, cvv]) {
      c.dispose();
    }
    super.dispose();
  }

  // Same validation rules as the HTML design
  String? _rule(String k, String v) {
    switch (k) {
      case 'street':
        return v.length >= 5 ? null : 'Enter your street address';
      case 'city':
        return v.length >= 2 ? null : 'Enter your city';
      case 'phone':
        return RegExp(r'^\+?\d{10,13}$').hasMatch(v.replaceAll(RegExp(r'[\s-]'), ''))
            ? null
            : 'Enter a valid phone number';
      case 'card':
        return RegExp(r'^\d{16}$').hasMatch(v.replaceAll(' ', ''))
            ? null
            : 'Enter a valid 16-digit card number';
      case 'cname':
        return v.length >= 2 ? null : 'Enter the name on the card';
      case 'exp':
        return RegExp(r'^(0[1-9]|1[0-2])/\d{2}$').hasMatch(v)
            ? null
            : 'Use MM/YY';
      case 'cvv':
        return RegExp(r'^\d{3,4}$').hasMatch(v) ? null : 'Invalid CVV';
    }
    return null;
  }

  bool _validate() {
    final vals = <String, String>{
      'street': street.text,
      'city': city.text,
      'phone': phone.text,
    };
    if (payment == 'Card') {
      vals['card'] = card.text;
      vals['cname'] = cname.text;
      vals['exp'] = exp.text;
      vals['cvv'] = cvv.text;
    }
    errors.clear();
    var ok = true;
    vals.forEach((k, v) {
      final r = _rule(k, v.trim());
      if (r != null) {
        errors[k] = r;
        ok = false;
      }
    });
    setState(() {});
    return ok;
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!_validate()) return;
    final cart = context.read<CartProvider>();
    final user = context.read<AuthProvider>().currentUser;
    if (cart.isEmpty) {
      toast(context, 'Your cart is empty');
      return;
    }
    if (user == null) {
      toast(context, 'Please log in again');
      return;
    }
    var pay = payment;
    if (payment == 'Card') {
      // Only the last 4 digits are stored. Card payment is a demo (no gateway).
      final digits = card.text.replaceAll(RegExp(r'\D'), '');
      pay = 'Card •••• ${digits.substring(digits.length - 4)}';
    }
    setState(() => _busy = true);
    try {
      final order = await OrdersService.I.placeOrder(
        userId: user.id,
        userName: user.name,
        lines: [
          for (final i in cart.items)
            OrderLine(i.product.name, i.options, i.qty, i.unitPrice),
        ],
        subtotal: cart.subtotal,
        deliveryFee: cart.deliveryFee,
        payment: pay,
        street: street.text.trim(),
        city: city.text.trim(),
        phone: phone.text.trim(),
      );
      _placed = true;
      cart.clear();
      if (!mounted) return;
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => ConfirmedScreen(order: order)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      toast(context, 'Could not place the order. Check your internet and try again.');
    }
  }

  Widget _field(String k, TextEditingController c, String hint,
      {TextInputType? type, List<TextInputFormatter>? fmt, bool pw = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppField(
        controller: c,
        hint: hint,
        error: errors[k],
        keyboardType: type,
        formatters: fmt,
        password: pw,
        onChanged: (_) {
          if (errors.containsKey(k)) setState(() => errors.remove(k));
        },
      ),
    );
  }

  Widget _choice(String value, String label, String emoji, {required bool last}) {
    final selected = payment == value;
    return InkWell(
      onTap: () => setState(() => payment = value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: last ? null : const Border(bottom: BorderSide(color: C.line)),
        ),
        child: Row(children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: C.ink, width: 1.6),
            ),
            alignment: Alignment.center,
            child: selected
                ? Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                        color: C.ink, shape: BoxShape.circle))
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: ts(13))),
          Text(emoji, style: const TextStyle(fontSize: 16)),
        ]),
      ),
    );
  }

  Widget _sumRow(String l, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(l, style: ts(13, color: C.muted)),
          Text(v, style: ts(13, color: C.muted)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    if (cart.isEmpty && !_placed) {
      return Scaffold(
        backgroundColor: C.bg,
        body: SafeArea(
          child: Column(children: [
            TopBar('Checkout', onBack: () => Navigator.maybePop(context)),
            Expanded(
              child: Center(
                  child: Text('Your cart is empty',
                      style: ts(16, w: FontWeight.w700))),
            ),
          ]),
        ),
      );
    }
    final sub = cart.subtotal;
    final fee = cart.deliveryFee;
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Column(children: [
          TopBar('Checkout', onBack: () => Navigator.maybePop(context)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const MapView(),
                const H3('Delivery Address'),
                _field('street', street, 'Street address'),
                _field('city', city, 'City'),
                _field('phone', phone, 'Phone', type: TextInputType.phone),
                const H3('Payment'),
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    border: Border.all(color: C.line),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(children: [
                    _choice('Cash on Delivery', 'Cash on Delivery', '💵', last: false),
                    _choice('Card', 'Credit / Debit Card', '💳', last: true),
                  ]),
                ),
                if (payment == 'Card') ...[
                  const SizedBox(height: 14),
                  _field('card', card, 'Card number',
                      type: TextInputType.number, fmt: [_CardNumberFormatter()]),
                  _field('cname', cname, 'Name on card'),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                        child: _field('exp', exp, 'MM/YY',
                            type: TextInputType.number,
                            fmt: [_ExpiryFormatter()])),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _field('cvv', cvv, 'CVV',
                            type: TextInputType.number,
                            pw: true,
                            fmt: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4)
                            ])),
                  ]),
                ],
                const SizedBox(height: 16),
                _sumRow('Subtotal', money(sub)),
                _sumRow('Delivery fee', money(fee)),
                const SizedBox(height: 6),
                const DashedLine(),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total', style: ts(15, w: FontWeight.w700)),
                        Text(money(sub + fee),
                            style: ts(15, w: FontWeight.w700)),
                      ]),
                ),
              ]),
            ),
          ),
          Footer(children: [
            AppButton(_busy ? 'Placing order...' : 'Confirm Order',
                onPressed: _submit)
          ]),
        ]),
      ),
    );
  }
}
