import 'package:gsheets/gsheets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:kb_shop/pages/add_customer_order_page.dart';
import 'package:kb_shop/pages/order_detail_page.dart';
import 'models/product.dart';
import 'models/customer_order.dart';

class GoogleSheetsService {
  late final GSheets _gsheets;
  Spreadsheet? _spreadsheet;

  GoogleSheetsService() {
    final credentials = dotenv.env['CREDENTIALS']!;
    _gsheets = GSheets(credentials);
  }

  Future<Spreadsheet> _getSpreadsheet() async {
    if (_spreadsheet != null) return _spreadsheet!;
    final sheetId = dotenv.env['SHEET_ID']!;
    _spreadsheet = await _gsheets.spreadsheet(sheetId);
    return _spreadsheet!;
  }


  
  // Existing product methods...
  Future<List<Product>> getProducts() async {
    try {
      final ss = await _getSpreadsheet();
      final ws = ss.worksheetByTitle('products');
      if (ws == null) return [];

      final values = await ws.values.allRows();
      if (values == null || values.isEmpty) return [];

      return values.skip(1).map((row) => Product.fromRow(row)).toList();
    } catch (e) {
      print('Error getting products: $e');
      return [];
    }
  }

  Future<bool> addProduct({
    required String name,
    required String type,
    required double costPrice,
    required double sellPrice,
    required String imageUrl,
  }) async {
    try {
      final ss = await _getSpreadsheet();
      final ws = ss.worksheetByTitle('products');
      if (ws == null) return false;

      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final now = DateTime.now().toIso8601String();

      final success = await ws.values.appendRow([
        id,
        name,
        type,
        costPrice.toString(),
        sellPrice.toString(),
        imageUrl,
        now,
        now,
      ]);

      return success;
    } catch (e) {
      print('Error adding product: $e');
      return false;
    }
  }

  Future<bool> updateProduct({
    required String id,
    required String name,
    required String type,
    required double costPrice,
    required double sellPrice,
    required String imageUrl,
  }) async {
    try {
      final ss = await _getSpreadsheet();
      final ws = ss.worksheetByTitle('products');
      if (ws == null) return false;

      final values = await ws.values.allRows();
      if (values == null || values.isEmpty) return false;

      for (int i = 1; i < values.length; i++) {
        if (values[i].isNotEmpty && values[i][0].toString() == id) {
          final rowIndex = i + 1;
          final now = DateTime.now().toIso8601String();
          
          final success = await ws.values.insertRow(rowIndex, [
            id,
            name,
            type,
            costPrice.toString(),
            sellPrice.toString(),
            imageUrl,
            values[i].length > 6 ? values[i][6].toString() : now,
            now,
          ]);

          return success;
        }
      }
      return false;
    } catch (e) {
      print('Error updating product: $e');
      return false;
    }
  }

  Future<bool> deleteProduct(String id) async {
    try {
      final ss = await _getSpreadsheet();
      final ws = ss.worksheetByTitle('products');
      if (ws == null) return false;

      final values = await ws.values.allRows();
      if (values == null || values.isEmpty) return false;

      for (int i = 1; i < values.length; i++) {
        if (values[i].isNotEmpty && values[i][0].toString() == id) {
          final rowIndex = i + 1;
          final success = await ws.deleteRow(rowIndex);
          return success;
        }
      }
      return false;
    } catch (e) {
      print('Error deleting product: $e');
      return false;
    }
  }

  // Customer Orders methods
  Future<List<CustomerOrder>> getCustomerOrders() async {
    try {
      final ss = await _getSpreadsheet();
      final ws = ss.worksheetByTitle('customers_order');
      if (ws == null) return [];

      final values = await ws.values.allRows();
      if (values == null || values.isEmpty) return [];

      return values.skip(1).map((row) => CustomerOrder.fromRow(row)).toList();
    } catch (e) {
      print('Error getting customer orders: $e');
      return [];
    }
  }

  Future<List<CustomerOrderItem>> getOrderItems(String orderId) async {
    try {
      final ss = await _getSpreadsheet();
      final ws = ss.worksheetByTitle('customer_order_items');
      if (ws == null) return [];

      final values = await ws.values.allRows();
      if (values == null || values.isEmpty) return [];

      // Filter items by orderId
      final items = values.skip(1)
          .map((row) => CustomerOrderItem.fromRow(row))
          .where((item) => item.orderId == orderId)
          .toList();

      return items;
    } catch (e) {
      print('Error getting order items: $e');
      return [];
    }
  }

  Future<CustomerOrder?> getOrderById(String orderId) async {
    try {
      final orders = await getCustomerOrders();
      return orders.firstWhere(
        (order) => order.id == orderId,
        orElse: () => throw Exception('Order not found'),
      );
    } catch (e) {
      print('Error getting order by id: $e');
      return null;
    }
  }
  // Add this method to your GoogleSheetsService class in gsheets_stup.dart

Future<bool> addCustomerOrder({
  required String customerName,
  required String customerPhone,
  required String status,
  required double totalPrice,
  required List<OrderItemData> orderItems,
}) async {
  try {
    final ss = await _getSpreadsheet();
    
    // Add to customers_order sheet
    final orderWs = ss.worksheetByTitle('customers_order');
    if (orderWs == null) {
      print('customers_order worksheet not found');
      return false;
    }
    
    final orderId = DateTime.now().millisecondsSinceEpoch.toString();
    final now = DateTime.now().toIso8601String();
    
    print('Adding order with ID: $orderId');
    
    final orderSuccess = await orderWs.values.appendRow([
      orderId,
      customerName,
      customerPhone,
      status,
      totalPrice.toString(),
      now,
      now,
    ]);
    
    if (!orderSuccess) {
      print('Failed to add order to customers_order sheet');
      return false;
    }
    
    print('Order added successfully, now adding order items...');
    
    // Add order items to customer_order_items sheet
    final itemsWs = ss.worksheetByTitle('customer_order_items');
    if (itemsWs == null) {
      print('customer_order_items worksheet not found');
      return false;
    }
    
    for (int i = 0; i < orderItems.length; i++) {
      final item = orderItems[i];
      final itemId = '${orderId}_${item.product.id}_$i';
      
      print('Adding item: ${item.product.name} x ${item.quantity}');
      
      final itemSuccess = await itemsWs.values.appendRow([
        itemId,
        orderId,
        item.product.id,
        item.quantity.toString(),
        item.product.costPrice.toString(),
        item.product.sellPrice.toString(),
        item.subtotal.toString(),
        item.profit.toString(),
      ]);
      
      if (!itemSuccess) {
        print('Failed to add order item: ${item.product.name}');
        // Continue with other items even if one fails
      }
    }
    
    print('Order and items added successfully');
    return true;
  } catch (e) {
    print('Error adding customer order: $e');
    return false;
  }
}

// Add these methods to your GoogleSheetsService class in gsheets_stup.dart

Future<bool> updateCustomerOrder({
  required String orderId,
  required String customerName,
  required String customerPhone,
  required String status,
  required double totalPrice,
}) async {
  try {
    final ss = await _getSpreadsheet();
    final ws = ss.worksheetByTitle('customers_order');
    if (ws == null) return false;

    final values = await ws.values.allRows();
    if (values == null || values.isEmpty) return false;

    for (int i = 1; i < values.length; i++) {
      if (values[i].isNotEmpty && values[i][0].toString() == orderId) {
        final rowIndex = i + 1;
        final now = DateTime.now().toIso8601String();
        
        await ws.values.insertRow(rowIndex, [
          orderId,
          customerName,
          customerPhone,
          status,
          totalPrice.toString(),
          values[i].length > 5 ? values[i][5].toString() : now, // Keep original createdAt
          now, // Update updatedAt
        ]);

        return true;
      }
    }
    return false;
  } catch (e) {
    print('Error updating customer order: $e');
    return false;
  }
}


// Add this method to your GoogleSheetsService class in gsheets_stup.dart

Future<bool> deleteCustomerOrder(String orderId) async {
  try {
    final ss = await _getSpreadsheet();
    
    // Delete from customers_order sheet
    final orderWs = ss.worksheetByTitle('customers_order');
    if (orderWs == null) return false;

    final orderValues = await orderWs.values.allRows();
    if (orderValues == null || orderValues.isEmpty) return false;

    // Find and delete the order
    for (int i = 1; i < orderValues.length; i++) {
      if (orderValues[i].isNotEmpty && orderValues[i][0].toString() == orderId) {
        final rowIndex = i + 1;
        await orderWs.deleteRow(rowIndex);
        break;
      }
    }

    // Delete related order items from customer_order_items sheet
    final itemsWs = ss.worksheetByTitle('customer_order_items');
    if (itemsWs == null) return true; // Order deleted, but items sheet not found

    final itemValues = await itemsWs.values.allRows();
    if (itemValues == null || itemValues.isEmpty) return true;

    // Delete items in reverse order to avoid index shifting issues
    for (int i = itemValues.length - 1; i >= 1; i--) {
      if (itemValues[i].length > 1 && itemValues[i][1].toString() == orderId) {
        final rowIndex = i + 1;
        await itemsWs.deleteRow(rowIndex);
      }
    }

    return true;
  } catch (e) {
    print('Error deleting customer order: $e');
    return false;
  }
}


}