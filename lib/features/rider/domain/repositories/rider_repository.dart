import '../entities/rider_order.dart';

abstract interface class RiderRepository {
  Stream<bool> onlineStatus(String riderId);

  Stream<List<RiderOrder>> availableOrders();

  Stream<List<RiderOrder>> assignedOrders(String riderId);

  Stream<RiderOrder?> order(String orderId);

  Future<void> setOnline(String riderId, bool online);

  Future<void> acceptOrder({
    required String orderId,
    required String riderId,
    required String riderName,
  });

  Future<void> advanceDelivery({
    required String orderId,
    required String riderId,
    required int currentStep,
  });
}
