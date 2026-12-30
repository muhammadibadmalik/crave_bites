import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/rider_order.dart';

class RiderOrderModel extends RiderOrder {
  const RiderOrderModel({
    required super.id,
    required super.number,
    required super.customerName,
    required super.phone,
    required super.street,
    required super.city,
    required super.total,
    required super.deliveryFee,
    required super.payment,
    required super.status,
    required super.step,
    required super.itemCount,
    required super.createdAt,
    required super.deliveredAt,
  });

  factory RiderOrderModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      RiderOrderModel.fromMap(doc.id, doc.data() ?? const <String, dynamic>{});

  factory RiderOrderModel.fromMap(String id, Map<String, dynamic> data) {
    final address = data['address'];
    final addressData = address is Map
        ? Map<String, dynamic>.from(address)
        : const <String, dynamic>{};
    final items = data['items'];
    final deliveredAt = data['deliveredAt'];
    final createdAt = data['createdAt'];

    return RiderOrderModel(
      id: id,
      number: _int(data['number']),
      customerName: _string(data['userName'], fallback: 'Customer'),
      phone: _string(addressData['phone']),
      street: _string(addressData['street']),
      city: _string(addressData['city']),
      total: _int(data['total']),
      deliveryFee: _int(data['deliveryFee']),
      payment: _string(
        data['payment'],
        fallback: 'Payment details unavailable',
      ),
      status: _string(data['status'], fallback: 'placed'),
      step: _int(data['riderStep']).clamp(0, 3).toInt(),
      itemCount: items is List ? items.length : 0,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : null,
      deliveredAt: deliveredAt is Timestamp ? deliveredAt.toDate() : null,
    );
  }

  static int _int(Object? value) => value is num ? value.toInt() : 0;

  static String _string(Object? value, {String fallback = ''}) =>
      value is String && value.trim().isNotEmpty ? value.trim() : fallback;
}
