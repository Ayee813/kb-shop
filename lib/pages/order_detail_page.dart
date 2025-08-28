import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import '../gsheets_stup.dart';
import '../models/customer_order.dart';
import '../models/product.dart';
import '../app_color.dart';

// Add the CustomerOrderItem class here if it's not in a separate file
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

class OrderDetailPage extends StatefulWidget {
  final CustomerOrder order;

  const OrderDetailPage({super.key, required this.order});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  final GoogleSheetsService _sheetsService = GoogleSheetsService();
  late Future<List<CustomerOrderItem>> _orderItemsFuture;
  late Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _orderItemsFuture = _sheetsService.getOrderItems(widget.order.id);
    _productsFuture = _sheetsService.getProducts();
  }

  String _formatPrice(double price) {
    return NumberFormat('#,##0').format(price.toInt());
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'delivering':
        return Colors.orange;
      case 'pending':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getProductName(String productId, List<Product> products) {
    try {
      final product = products.firstWhere((p) => p.id == productId);
      return product.name;
    } catch (e) {
      return 'Product ID: $productId'; // Show product ID if name not found
    }
  }

  Widget _buildOrderHeader() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order #${widget.order.id}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor(widget.order.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.order.status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 14,
                    color: _getStatusColor(widget.order.status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Customer Information
          Text(
            'ຂໍ້ມູນລູກຄ້າ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          
          Row(
            children: [
              Icon(Icons.person, size: 18, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                widget.order.customerName,
                style: const TextStyle(fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 6),
          
          Row(
            children: [
              Icon(Icons.phone, size: 18, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                widget.order.customerPhone,
                style: const TextStyle(fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Order Information
          Text(
            'ຂໍ້ມູນຄໍາສັ່ງ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          
          Row(
            children: [
              Icon(Icons.calendar_today, size: 18, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                'ສ້າງເມື່ອ: ${_formatDate(widget.order.createdAt)}',
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 6),
          
          Row(
            children: [
              Icon(Icons.update, size: 18, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                'ອັບເດດເມື່ອ: ${_formatDate(widget.order.updatedAt)}',
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItems(List<CustomerOrderItem> items, List<Product> products) {
    double totalProfit = items.fold(0, (sum, item) => sum + item.profit);
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'ລາຍການສິນຄ້າ',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ),
          
          // Items list
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              color: Colors.grey[200],
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              final productName = _getProductName(item.productId, products);
              
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    // Product info
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            productName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ID: ${item.productId}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Quantity
                    Expanded(
                      flex: 1,
                      child: Column(
                        children: [
                          Text(
                            'ຈໍານວນ',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            '${item.quantity}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Price
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'ລາຄາ',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            '${_formatPrice(item.sellPrice)} kip',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Subtotal
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'ລວມ',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            '${_formatPrice(item.subtotal)} kip',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          
          // Summary section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ລາຄາລວມທັງໝົດ:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    Text(
                      '${_formatPrice(widget.order.totalPrice)} kip',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ກໍາໄລລວມ:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    Text(
                      '${_formatPrice(totalProfit)} kip',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[700],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Text('ລາຍລະອຽດ #${widget.order.id}'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Order header with customer info
            _buildOrderHeader(),
            
            const SizedBox(height: 16),
            
            // Order items
            FutureBuilder<List<dynamic>>(
              future: Future.wait([_orderItemsFuture, _productsFuture]),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text("Error: ${snapshot.error}"),
                    ),
                  );
                }
                
                final items = snapshot.data![0] as List<CustomerOrderItem>;
                final products = snapshot.data![1] as List<Product>;
                
                if (items.isEmpty) {
                  return Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'ບໍ່ມີລາຍການສິນຄ້າ',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                
                return _buildOrderItems(items, products);
              },
            ),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}