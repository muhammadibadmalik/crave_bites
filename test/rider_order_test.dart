import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crave_bites/features/rider/data/models/rider_order.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RiderOrderModel', () {
    test('maps an order document into rider delivery details', () {
      final createdAt = DateTime(2026, 12, 1);
      final deliveredAt = DateTime(2026, 12, 2);
      final order = RiderOrderModel.fromMap('order-1', {
        'number': 4821,
        'userName': ' Ayesha ',
        'address': {
          'phone': '+923001234567',
          'street': 'University Road',
          'city': 'Peshawar',
        },
        'total': 1560,
        'deliveryFee': 180,
        'payment': 'Cash on Delivery',
        'status': 'delivered',
        'riderStep': 3,
        'items': [{}, {}],
        'createdAt': Timestamp.fromDate(createdAt),
        'deliveredAt': Timestamp.fromDate(deliveredAt),
      });

      expect(order.id, 'order-1');
      expect(order.customerName, 'Ayesha');
      expect(order.address, 'University Road, Peshawar');
      expect(order.phone, '+923001234567');
      expect(order.itemCount, 2);
      expect(order.step, 3);
      expect(order.isDelivered, isTrue);
      expect(order.createdAt, createdAt);
      expect(order.deliveredAt, deliveredAt);
    });

    test('uses safe defaults for incomplete Firestore documents', () {
      final order = RiderOrderModel.fromMap('order-2', {
        'address': 'unexpected value',
        'riderStep': 99,
      });

      expect(order.customerName, 'Customer');
      expect(order.address, isEmpty);
      expect(order.payment, 'Payment details unavailable');
      expect(order.status, 'placed');
      expect(order.step, 3);
      expect(order.itemCount, 0);
      expect(order.createdAt, isNull);
    });
  });
}
