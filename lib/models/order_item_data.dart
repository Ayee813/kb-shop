//lib/models/order_item_data.dart

import 'product.dart';

class OrderItemData {
  final Product product;
  int quantity;
  double subtotal;
  double profit;
  
  OrderItemData({
    required this.product,
    this.quantity = 1,
  }) : subtotal = product.sellPrice,
       profit = product.sellPrice - product.costPrice;
  
  void updateTotals() {
    subtotal = product.sellPrice * quantity;
    profit = (product.sellPrice - product.costPrice) * quantity;
  }
}