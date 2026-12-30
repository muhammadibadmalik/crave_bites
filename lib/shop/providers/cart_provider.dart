import 'package:flutter/foundation.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  final String options; // e.g. "Garlic Mayo, Cheese"
  final int unitPrice; // base price + toppings
  int qty;

  CartItem({
    required this.product,
    required this.options,
    required this.unitPrice,
    required this.qty,
  });

  int get lineTotal => unitPrice * qty;
}

/// Cart state (Provider): add, remove, change quantity, totals.
class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;
  int get count => _items.fold(0, (n, i) => n + i.qty);
  int get subtotal => _items.fold(0, (n, i) => n + i.lineTotal);
  int get deliveryFee => _items.isEmpty ? 0 : kDeliveryFee;
  int get total => subtotal + deliveryFee;

  void add({
    required Product product,
    required String options,
    required int unitPrice,
    required int qty,
  }) {
    final i = _items.indexWhere(
        (c) => c.product.id == product.id && c.options == options);
    if (i >= 0) {
      _items[i].qty += qty;
    } else {
      _items.add(CartItem(
          product: product, options: options, unitPrice: unitPrice, qty: qty));
    }
    notifyListeners();
  }

  void changeQty(CartItem item, int by) {
    item.qty = (item.qty + by).clamp(1, 99);
    notifyListeners();
  }

  void remove(CartItem item) {
    _items.remove(item);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
