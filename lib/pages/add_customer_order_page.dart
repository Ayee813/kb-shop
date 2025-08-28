import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import '../gsheets_stup.dart';
import '../models/product.dart';
import '../models/customer_order_item.dart';
import '../app_color.dart';

class AddCustomerOrderPage extends StatefulWidget {
  const AddCustomerOrderPage({super.key});

  @override
  State<AddCustomerOrderPage> createState() => _AddCustomerOrderPageState();
}

class _AddCustomerOrderPageState extends State<AddCustomerOrderPage> {
  final GoogleSheetsService _sheetsService = GoogleSheetsService();
  final _formKey = GlobalKey<FormState>();
  
  // Form controllers
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _customerPhoneController = TextEditingController();
  final TextEditingController _productSearchController = TextEditingController();
  
  // Order data
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  List<OrderItemData> _orderItems = [];
  bool _isLoadingProducts = true;
  bool _showProductSuggestions = false;
  String _selectedStatus = 'pending';
  
  // Status options
  final List<String> _statusOptions = ['pending', 'delivering', 'completed', 'cancelled'];
  
  @override
  void initState() {
    super.initState();
    _loadProducts();
  }
  
  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _productSearchController.dispose();
    super.dispose();
  }
  
  void _loadProducts() async {
    try {
      final products = await _sheetsService.getProducts();
      setState(() {
        _allProducts = products;
        _filteredProducts = products;
        _isLoadingProducts = false;
      });
    } catch (e) {
      print('Error loading products: $e');
      setState(() {
        _isLoadingProducts = false;
      });
    }
  }
  
  void _filterProducts(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredProducts = _allProducts;
        _showProductSuggestions = false;
      });
      return;
    }
    
    setState(() {
      _filteredProducts = _allProducts.where((product) {
        return product.name.toLowerCase().contains(query.toLowerCase());
      }).toList();
      _showProductSuggestions = _filteredProducts.isNotEmpty;
    });
  }
  
  void _selectProduct(Product product) {
    setState(() {
      _productSearchController.clear();
      _showProductSuggestions = false;
      
      // Add product to order items
      final existingIndex = _orderItems.indexWhere((item) => item.product.id == product.id);
      if (existingIndex != -1) {
        _orderItems[existingIndex].quantity++;
        _orderItems[existingIndex].updateTotals();
      } else {
        _orderItems.add(OrderItemData(product: product));
      }
    });
  }
  
  void _removeOrderItem(int index) {
    setState(() {
      _orderItems.removeAt(index);
    });
  }
  
  void _updateQuantity(int index, int quantity) {
    if (quantity <= 0) {
      _removeOrderItem(index);
      return;
    }
    
    setState(() {
      _orderItems[index].quantity = quantity;
      _orderItems[index].updateTotals();
    });
  }
  
  double _getTotalPrice() {
    return _orderItems.fold(0.0, (sum, item) => sum + item.subtotal);
  }
  
  String _formatPrice(double price) {
    return NumberFormat('#,##0').format(price.toInt());
  }
  
  Future<void> _saveOrder() async {
    if (!_formKey.currentState!.validate() || _orderItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ກະລຸນາເພີ່ມສິນຄ້າໃສ່ໃນຄໍາສັ່ງ'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('ກຳລັງບັນທຶກ...'),
            ],
          ),
        );
      },
    );
    
    try {
      final success = await _sheetsService.addCustomerOrder(
        customerName: _customerNameController.text.trim(),
        customerPhone: _customerPhoneController.text.trim(),
        status: _selectedStatus,
        totalPrice: _getTotalPrice(),
        orderItems: _orderItems,
      );
      
      // Close loading dialog
      Navigator.of(context).pop();
      
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ບັນທຶກຄໍາສັ່ງສຳເລັດແລ້ວ'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ບໍ່ສາມາດບັນທຶກຄໍາສັ່ງໄດ້'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      Navigator.of(context).pop();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ເກີດຂໍ້ຜິດພາດ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  Widget _buildProductSearch() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ເພີ່ມສິນຄ້າ',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _productSearchController,
          onChanged: _filterProducts,
          decoration: InputDecoration(
            hintText: 'ຄົ້ນຫາສິນຄ້າເພື່ອເພີ່ມໃສ່ຄໍາສັ່ງ...',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
        if (_showProductSuggestions) ...[
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _filteredProducts.length > 5 ? 5 : _filteredProducts.length,
              itemBuilder: (context, index) {
                final product = _filteredProducts[index];
                return ListTile(
                  title: Text(product.name),
                  subtitle: Text('${_formatPrice(product.sellPrice)} kip'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: product.type.toLowerCase() == 'product'
                          ? Colors.blue[100]
                          : Colors.green[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      product.type.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        color: product.type.toLowerCase() == 'product'
                            ? Colors.blue[800]
                            : Colors.green[800],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  onTap: () => _selectProduct(product),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
  
  Widget _buildOrderItems() {
    if (_orderItems.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                'ຍັງບໍ່ມີສິນຄ້າໃນຄໍາສັ່ງ',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'ຄົ້ນຫາແລະເພີ່ມສິນຄ້າເຂົ້າໃສ່ຄໍາສັ່ງ',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ລາຍການສິນຄ້າ',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _orderItems.length,
          itemBuilder: (context, index) {
            final orderItem = _orderItems[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            orderItem.product.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_formatPrice(orderItem.product.sellPrice)} kip x ${orderItem.quantity}',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _updateQuantity(index, orderItem.quantity - 1),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '${orderItem.quantity}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: () => _updateQuantity(index, orderItem.quantity + 1),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${_formatPrice(orderItem.subtotal)} kip',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: () => _removeOrderItem(index),
                          icon: const Icon(Icons.delete, color: Colors.red),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green[200]!),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'ລາຄາລວມ',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '${_formatPrice(_getTotalPrice())} kip',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[700],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text('ສ້າງຄໍາສັ່ງໃໝ່'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoadingProducts
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Information
                    const Text(
                      'ຂໍ້ມູນລູກຄ້າ',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _customerNameController,
                      decoration: const InputDecoration(
                        labelText: 'ຊື່ລູກຄ້າ',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'ກະລຸນາປ້ອນຊື່ລູກຄ້າ';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _customerPhoneController,
                      decoration: const InputDecoration(
                        labelText: 'ເບີໂທລະສັບ',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'ກະລຸນາປ້ອນເບີໂທລະສັບ';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Status
                    DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'ສະຖານະ',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items: _statusOptions.map((String status) {
                        return DropdownMenuItem<String>(
                          value: status,
                          child: Text(status.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedStatus = newValue!;
                        });
                      },
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Product Search
                    _buildProductSearch(),
                    
                    const SizedBox(height: 24),
                    
                    // Order Items
                    _buildOrderItems(),
                    
                    const SizedBox(height: 32),
                    
                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'ບັນທຶກຄໍາສັ່ງ',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

// Helper class to manage order item data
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