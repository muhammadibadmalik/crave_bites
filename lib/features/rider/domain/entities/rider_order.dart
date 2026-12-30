class RiderOrder {
  const RiderOrder({
    required this.id,
    required this.number,
    required this.customerName,
    required this.phone,
    required this.street,
    required this.city,
    required this.total,
    required this.deliveryFee,
    required this.payment,
    required this.status,
    required this.step,
    required this.itemCount,
    required this.createdAt,
    required this.deliveredAt,
  });

  final String id;
  final int number;
  final String customerName;
  final String phone;
  final String street;
  final String city;
  final int total;
  final int deliveryFee;
  final String payment;
  final String status;
  final int step;
  final int itemCount;
  final DateTime? createdAt;
  final DateTime? deliveredAt;

  String get address =>
      [street, city].where((part) => part.isNotEmpty).join(', ');

  bool get isDelivered => status == 'delivered';
}
