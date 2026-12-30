import 'package:flutter/material.dart';

class Product {
  final int id;
  final String name;
  final String category;
  final int price; // Rs
  final Color bg;
  final bool featured;
  final bool top;
  final String? imageAsset;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.bg,
    this.featured = false,
    this.top = false,
    this.imageAsset,
  });

  /// Firestore document -> Product
  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: (m['id'] as num).toInt(),
        name: m['name'] as String,
        category: m['category'] as String,
        price: (m['price'] as num).toInt(),
        bg: Color((m['bg'] as num?)?.toInt() ?? 0xFFF6ECE4),
        featured: (m['featured'] as bool?) ?? false,
        top: (m['top'] as bool?) ?? false,
        imageAsset: m['imageAsset'] as String?,
      );

  /// Product -> Firestore document
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'price': price,
        'bg': bg.toARGB32(),
        'featured': featured,
        'top': top,
        if (imageAsset != null) 'imageAsset': imageAsset,
      };
}

const kProducts = <Product>[
  Product(id: 1, name: 'Zinger Burger', category: 'Burgers', price: 450, bg: Color(0xFFFBE3C8), featured: true, top: true, imageAsset: 'assets/images/zinger_burger.jpg'),
  Product(id: 2, name: 'Double Beef Burger', category: 'Burgers', price: 650, bg: Color(0xFFF6D5CF), imageAsset: 'assets/images/double_beef_burger.jpg'),
  Product(id: 3, name: 'Pepperoni Pizza', category: 'Pizza', price: 1150, bg: Color(0xFFFDE7B8), featured: true, top: true, imageAsset: 'assets/images/pepperoni_pizza.jpg'),
  Product(id: 4, name: 'Chicken Tikka Pizza', category: 'Pizza', price: 1250, bg: Color(0xFFF9DCC4), top: true, imageAsset: 'assets/images/chicken_tikka_pizza.jpg'),
  Product(id: 5, name: 'Chicken Biryani', category: 'Rice', price: 380, bg: Color(0xFFFBE8B0), featured: true, top: true, imageAsset: 'assets/images/chicken_biryani.jpg'),
  Product(id: 6, name: 'Egg Fried Rice', category: 'Rice', price: 420, bg: Color(0xFFE8EDDC), imageAsset: 'assets/images/egg_fried_rice.jpg'),
  Product(id: 7, name: 'Hot and Sour Soup', category: 'Soup', price: 320, bg: Color(0xFFF5D9C6), featured: true, imageAsset: 'assets/images/hot_and_sour_soup.jpg'),
  Product(id: 8, name: 'Chicken Corn Soup', category: 'Soup', price: 290, bg: Color(0xFFFAECC0), imageAsset: 'assets/images/chicken_corn_soup.jpg'),
  Product(id: 9, name: 'Chocolate Cake', category: 'Dessert', price: 350, bg: Color(0xFFEAD9D1), featured: true, imageAsset: 'assets/images/chocolate_cake.jpg'),
  Product(id: 10, name: 'Ice Cream Cup', category: 'Dessert', price: 220, bg: Color(0xFFF8DFE8), imageAsset: 'assets/images/ice_cream_cup.jpg'),
];

/// (category name, picture used on the Home category chip)
const kCategories = <(String, String)>[
  ('Burgers', 'assets/images/zinger_burger.jpg'),
  ('Pizza', 'assets/images/pepperoni_pizza.jpg'),
  ('Rice', 'assets/images/chicken_biryani.jpg'),
  ('Soup', 'assets/images/hot_and_sour_soup.jpg'),
  ('Dessert', 'assets/images/chocolate_cake.jpg'),
];

const kDeliveryFee = 120;

class AddOn {
  final String name;
  final int price;
  const AddOn(this.name, this.price);
}

const kSauces = [AddOn('Garlic Mayo', 0), AddOn('Chilli Sauce', 0)];
const kToppings = [AddOn('Cheese', 80), AddOn('Egg', 60), AddOn('Extra Sauce', 40)];

String money(int n) {
  final s = n.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return 'Rs $buf';
}

Product productById(int id) => kProducts.firstWhere((p) => p.id == id);
