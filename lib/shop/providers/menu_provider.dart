import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/product.dart';

/// Menu from Firestore (collection `products`), live-updating.
/// Falls back to the built-in sample list until the cloud data arrives.
class MenuProvider extends ChangeNotifier {
  List<Product> products = kProducts;
  bool fromCloud = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('products');

  /// Start listening. Call once after login.
  void start() {
    _sub?.cancel();
    _sub = _col.orderBy('id').snapshots().listen((snap) {
      if (snap.docs.isEmpty) return;
      products = snap.docs.map((d) => Product.fromMap(d.data())).toList();
      fromCloud = true;
      notifyListeners();
    }, onError: (e) => debugPrint('Menu stream error: $e'));
  }

  /// Uploads the sample menu if the collection is empty (development helper).
  Future<void> seedIfEmpty() async {
    try {
      final existing = await _col.limit(1).get();
      if (existing.docs.isNotEmpty) return;
      final batch = FirebaseFirestore.instance.batch();
      for (final p in kProducts) {
        batch.set(_col.doc('${p.id}'), p.toMap());
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Seeding skipped: $e');
    }
  }

  Product byId(int id) =>
      products.firstWhere((p) => p.id == id, orElse: () => productById(id));

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
