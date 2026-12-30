import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/repositories/rider_repository.dart';
import '../../domain/entities/rider_order.dart';
import '../models/rider_order.dart';

class FirebaseRiderRepository implements RiderRepository {
  FirebaseRiderRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _orders =>
      _firestore.collection('orders');

  @override
  Stream<bool> onlineStatus(String riderId) => _firestore
      .collection('users')
      .doc(riderId)
      .snapshots()
      .map((snapshot) => snapshot.data()?['isOnline'] == true);

  @override
  Stream<List<RiderOrder>> availableOrders() => _orders
      .where('status', isEqualTo: 'placed')
      .where('riderId', isNull: true)
      .snapshots()
      .map(_ordersFromSnapshot);

  @override
  Stream<List<RiderOrder>> assignedOrders(String riderId) => _orders
      .where('riderId', isEqualTo: riderId)
      .snapshots()
      .map(_ordersFromSnapshot);

  @override
  Stream<RiderOrder?> order(String orderId) => _orders
      .doc(orderId)
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.exists ? RiderOrderModel.fromDoc(snapshot) : null,
      );

  @override
  Future<void> setOnline(String riderId, bool online) => _firestore
      .collection('users')
      .doc(riderId)
      .update({'isOnline': online, 'updatedAt': FieldValue.serverTimestamp()});

  @override
  Future<void> acceptOrder({
    required String orderId,
    required String riderId,
    required String riderName,
  }) => _firestore.runTransaction((transaction) async {
    final reference = _orders.doc(orderId);
    final snapshot = await transaction.get(reference);
    final data = snapshot.data();
    if (data == null || data['status'] != 'placed' || data['riderId'] != null) {
      throw StateError('This delivery is no longer available.');
    }

    transaction.update(reference, {
      'riderId': riderId,
      'riderName': riderName,
      'riderStep': 0,
      'acceptedAt': FieldValue.serverTimestamp(),
    });
  });

  @override
  Future<void> advanceDelivery({
    required String orderId,
    required String riderId,
    required int currentStep,
  }) => _firestore.runTransaction((transaction) async {
    final reference = _orders.doc(orderId);
    final snapshot = await transaction.get(reference);
    final data = snapshot.data();
    if (data == null ||
        data['riderId'] != riderId ||
        data['status'] == 'delivered') {
      throw StateError('This delivery is no longer active.');
    }

    final savedStep = data['riderStep'];
    final actualStep = savedStep is num ? savedStep.toInt() : 0;
    if (actualStep != currentStep || currentStep < 0 || currentStep >= 3) {
      throw StateError('The delivery has changed. Refresh and try again.');
    }

    final nextStep = currentStep + 1;
    final updates = <String, Object?>{'riderStep': nextStep};
    if (nextStep == 1) updates['status'] = 'on_the_way';
    if (nextStep == 3) {
      updates['status'] = 'delivered';
      updates['deliveredAt'] = FieldValue.serverTimestamp();
    }
    transaction.update(reference, updates);
  });

  List<RiderOrder> _ordersFromSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final orders = snapshot.docs.map(RiderOrderModel.fromDoc).toList()
      ..sort((a, b) {
        final aDate = a.createdAt;
        final bDate = b.createdAt;
        if (aDate == null) return bDate == null ? 0 : 1;
        if (bDate == null) return -1;
        return bDate.compareTo(aDate);
      });
    return orders;
  }
}
