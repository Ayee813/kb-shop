// models/customer_order.dart
class CustomerOrder {
  final String id;
  final String customerName;
  final String customerPhone;
  final String status;
  final double totalPrice;
  final DateTime createdAt;
  final DateTime updatedAt;

  CustomerOrder({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.status,
    required this.totalPrice,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CustomerOrder.fromRow(List<dynamic> row) {
    return CustomerOrder(
      id: row[0]?.toString() ?? '',
      customerName: row[1]?.toString() ?? '',
      customerPhone: row[2]?.toString() ?? '',
      status: row[3]?.toString() ?? '',
      totalPrice: double.tryParse(row[4]?.toString() ?? '0') ?? 0.0,
      createdAt: DateTime.tryParse(row[5]?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(row[6]?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
