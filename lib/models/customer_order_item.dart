
// models/customer_order_item.dart
class CustomerOrderItem {
  final String id;
  final String orderId;
  final String productId;
  final int quantity;
  final double costPrice;
  final double sellPrice;
  final double subtotal;
  final double profit;

  CustomerOrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    required this.costPrice,
    required this.sellPrice,
    required this.subtotal,
    required this.profit,
  });

  factory CustomerOrderItem.fromRow(List<dynamic> row) {
    return CustomerOrderItem(
      id: row[0]?.toString() ?? '',
      orderId: row[1]?.toString() ?? '',
      productId: row[2]?.toString() ?? '',
      quantity: int.tryParse(row[3]?.toString() ?? '0') ?? 0,
      costPrice: double.tryParse(row[4]?.toString() ?? '0') ?? 0.0,
      sellPrice: double.tryParse(row[5]?.toString() ?? '0') ?? 0.0,
      subtotal: double.tryParse(row[6]?.toString() ?? '0') ?? 0.0,
      profit: double.tryParse(row[7]?.toString() ?? '0') ?? 0.0,
    );
  }
}