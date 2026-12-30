import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

/// 1560 -> "Rs 1,560"
String money(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return 'Rs $b';
}

/// One food line inside an order.
class OrderLine {
  const OrderLine(this.name, this.options, this.qty, this.unitPrice);
  final String name;
  final String options;
  final int qty;
  final int unitPrice;

  Map<String, dynamic> toMap() => {
    'name': name,
    'options': options,
    'qty': qty,
    'unitPrice': unitPrice,
  };
}

/// An order document: orders/{id}
class OrderInfo {
  const OrderInfo({
    required this.id,
    required this.number,
    required this.total,
    required this.payment,
    required this.status,
    required this.riderName,
    required this.lastMessage,
    required this.createdAt,
  });

  final String id;
  final int number; // short number shown to the user, e.g. #4821
  final int total;
  final String payment;
  final String status; // placed | preparing | on_the_way | delivered
  final String riderName;
  final String lastMessage;
  final DateTime? createdAt;

  factory OrderInfo.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? <String, dynamic>{};
    final created = m['createdAt'];
    return OrderInfo(
      id: d.id,
      number: ((m['number'] ?? 0) as num).toInt(),
      total: ((m['total'] ?? 0) as num).toInt(),
      payment: (m['payment'] ?? '') as String,
      status: (m['status'] ?? 'placed') as String,
      riderName: (m['riderName'] as String?)?.trim().isNotEmpty == true
          ? (m['riderName'] as String).trim()
          : 'Your rider',
      lastMessage: (m['lastMessage'] ?? '') as String,
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }
}

/// A chat message: orders/{id}/messages/{msgId}
class ChatMessage {
  const ChatMessage(this.senderId, this.text);
  final String senderId;
  final String text;
}

/// Module C data layer: orders, order status and rider chat in Firestore.
class OrdersService {
  OrdersService._();
  static final OrdersService I = OrdersService._();

  static const List<String> statuses = [
    'placed',
    'preparing',
    'on_the_way',
    'delivered',
  ];

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  /// Creates the order in Firestore and returns it.
  Future<OrderInfo> placeOrder({
    required String userId,
    required String userName,
    required List<OrderLine> lines,
    required int subtotal,
    required int deliveryFee,
    required String payment,
    required String street,
    required String city,
    required String phone,
  }) async {
    final ref = _db.collection('orders').doc();
    final number = 1000 + Random().nextInt(9000);
    final total = subtotal + deliveryFee;
    await ref
        .set({
          'number': number,
          'userId': userId,
          'userName': userName,
          'items': lines.map((l) => l.toMap()).toList(),
          'subtotal': subtotal,
          'deliveryFee': deliveryFee,
          'total': total,
          'payment': payment,
          'address': {'street': street, 'city': city, 'phone': phone},
          'status': 'placed',
          'riderId': null,
          'riderName': '',
          'riderStep': 0,
          'lastMessage': '',
          'createdAt': FieldValue.serverTimestamp(),
        })
        .timeout(const Duration(seconds: 20));
    return OrderInfo(
      id: ref.id,
      number: number,
      total: total,
      payment: payment,
      status: 'placed',
      riderName: 'Your rider',
      lastMessage: '',
      createdAt: DateTime.now(),
    );
  }

  /// Live updates of one order (status changes show up instantly).
  Stream<OrderInfo?> orderStream(String id) => _db
      .collection('orders')
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? OrderInfo.fromDoc(d) : null);

  /// All orders of one user, newest first.
  Stream<List<OrderInfo>> myOrders(String userId) => _db
      .collection('orders')
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((snap) {
        final list = snap.docs.map(OrderInfo.fromDoc).toList();
        list.sort(
          (a, b) => (b.createdAt ?? DateTime.now()).compareTo(
            a.createdAt ?? DateTime.now(),
          ),
        );
        return list;
      });

  /// Live chat of one order.
  Stream<List<ChatMessage>> messages(String orderId) => _db
      .collection('orders')
      .doc(orderId)
      .collection('messages')
      .orderBy('timestamp')
      .snapshots()
      .map(
        (snap) => snap.docs
            .map(
              (d) => ChatMessage(
                (d.data()['senderId'] ?? '') as String,
                (d.data()['text'] ?? '') as String,
              ),
            )
            .toList(),
      );

  Future<void> sendMessage(String orderId, String senderId, String text) async {
    final ref = _db.collection('orders').doc(orderId);
    await ref.collection('messages').add({
      'senderId': senderId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });
    await ref.update({'lastMessage': text});
  }
}
