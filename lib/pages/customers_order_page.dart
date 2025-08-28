import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import '../gsheets_stup.dart';
import '../models/customer_order.dart';
import '../app_color.dart';
import 'order_detail_page.dart';
import 'add_customer_order_page.dart';

class CustomersOrderPage extends StatefulWidget {
  const CustomersOrderPage({super.key});

  @override
  State<CustomersOrderPage> createState() => _CustomersOrderPageState();
}

class _CustomersOrderPageState extends State<CustomersOrderPage>
    with AutomaticKeepAliveClientMixin {
  final GoogleSheetsService _sheetsService = GoogleSheetsService();
  late Future<List<CustomerOrder>> _ordersFuture;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  List<CustomerOrder> _allOrders = [];
  List<CustomerOrder> _filteredOrders = [];
  bool _isSearching = false;
  
  // Add status filter variables
  String _selectedStatusFilter = 'all';
  static const List<String> _statusOptions = [
    'all',
    'completed',
    'delivering',
    'pending',
    'cancelled'
  ];

  // Cache for formatted prices and dates to avoid repeated formatting
  final Map<double, String> _priceCache = {};
  final Map<DateTime, String> _dateCache = {};

  // Keep alive to maintain scroll position and cache
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _ordersFuture = _sheetsService.getCustomerOrders();
    _loadOrders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadOrders() async {
    try {
      final orders = await _sheetsService.getCustomerOrders();
      setState(() {
        _allOrders = orders;
        _filteredOrders = orders;
      });
    } catch (e) {
      print('Error loading orders: $e');
    }
  }

  void _refreshOrders() {
    setState(() {
      _ordersFuture = _sheetsService.getCustomerOrders();
    });
    _loadOrders();
  }

  // Updated filter method to handle both search and status filter
  void _filterOrders(String query) {
    setState(() {
      _isSearching = query.isNotEmpty;
      
      List<CustomerOrder> searchFiltered = _allOrders;
      
      // Apply search filter
      if (query.isNotEmpty) {
        final lowerQuery = query.toLowerCase();
        searchFiltered = _allOrders.where((order) {
          return order.id.toLowerCase().contains(lowerQuery) ||
                 order.customerName.toLowerCase().contains(lowerQuery) ||
                 order.customerPhone.contains(query) ||
                 order.status.toLowerCase().contains(lowerQuery) ||
                 order.totalPrice.toString().contains(query);
        }).toList();
      }
      
      // Apply status filter
      if (_selectedStatusFilter != 'all') {
        final selectedStatus = _selectedStatusFilter.toLowerCase();
        searchFiltered = searchFiltered.where((order) {
          return order.status.toLowerCase() == selectedStatus;
        }).toList();
      }
      
      _filteredOrders = searchFiltered;
    });
  }

  // New method for status filter
  void _filterByStatus(String status) {
    setState(() {
      _selectedStatusFilter = status;
    });
    _filterOrders(_searchController.text);
  }

  void _clearSearch() {
    _searchController.clear();
    _filterOrders('');
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _selectedStatusFilter = 'all';
      _isSearching = false;
      _filteredOrders = _allOrders;
    });
  }

  // Cached formatting methods
  String _formatPrice(double price) {
    return _priceCache.putIfAbsent(price, () {
      return NumberFormat('#,##0').format(price.toInt());
    });
  }

  String _formatDate(DateTime date) {
    return _dateCache.putIfAbsent(date, () {
      return DateFormat('dd/MM/yyyy').format(date);
    });
  }

  // Static color mapping for better performance
  static const Map<String, Color> _statusColors = {
    'completed': Colors.green,
    'delivering': Colors.orange,
    'pending': Colors.blue,
    'cancelled': Colors.red,
  };

  Color _getStatusColor(String status) {
    return _statusColors[status.toLowerCase()] ?? Colors.grey;
  }

  // Static display name mapping
  static const Map<String, String> _statusDisplayNames = {
    'all': 'ທັງໝົດ',
    'completed': 'ສຳເລັດ',
    'delivering': 'ກຳລັງສົ່ງ',
    'pending': 'ລໍຖ້າ',
    'cancelled': 'ຍົກເລີກ',
  };

  String _getStatusDisplayName(String status) {
    return _statusDisplayNames[status.toLowerCase()] ?? status;
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.all(16),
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
      child: TextField(
        controller: _searchController,
        onChanged: _filterOrders,
        decoration: InputDecoration(
          hintText: 'ຄົ້ນຫາຄໍາສັ່ງ...',
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: _isSearching
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: _clearSearch,
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  // New method for status filter dropdown
  Widget _buildStatusFilter() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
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
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedStatusFilter,
                  isExpanded: true,
                  icon: const Icon(Icons.filter_list, color: Colors.grey),
                  hint: const Text('ເລືອກສະຖານະ'),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      HapticFeedback.selectionClick();
                      _filterByStatus(newValue);
                    }
                  },
                  items: _statusOptions.map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Row(
                        children: [
                          if (value != 'all')
                            Container(
                              width: 12,
                              height: 12,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: _getStatusColor(value),
                                shape: BoxShape.circle,
                              ),
                            ),
                          Text(_getStatusDisplayName(value)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          if (_selectedStatusFilter != 'all' || _isSearching)
            Container(
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  _clearAllFilters();
                },
                icon: Icon(Icons.clear, color: Colors.red[700]),
                tooltip: 'ລຶບຟິວເຕີ',
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOrdersList() {
    if ((_isSearching || _selectedStatusFilter != 'all') && _filteredOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'ບໍ່ພົບຄໍາສັ່ງທີ່ຄົ້ນຫາ',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ລອງຄົ້ນຫາດ້ວຍຄຳສັບອື່ນ ຫຼື ປ່ຽນຟິວເຕີ',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    if (_filteredOrders.isEmpty && !_isSearching && _selectedStatusFilter == 'all') {
      return const Center(child: Text("No orders found."));
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      // Performance optimizations
      physics: const AlwaysScrollableScrollPhysics(),
      cacheExtent: 1000, // Cache more items for smoother scrolling
      addAutomaticKeepAlives: true,
      addRepaintBoundaries: true,
      addSemanticIndexes: false, // Disable for better performance
      itemCount: _filteredOrders.length,
      itemBuilder: (context, index) {
        final order = _filteredOrders[index];
        return _OrderCard(
          key: ValueKey(order.id), // Stable key for better performance
          order: order,
          formatPrice: _formatPrice,
          formatDate: _formatDate,
          getStatusColor: _getStatusColor,
          onTap: () {
            HapticFeedback.selectionClick();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OrderDetailPage(order: order),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          HapticFeedback.lightImpact();
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddCustomerOrderPage()),
          );
          if (result == true) {
            _refreshOrders();
          }
        },
        backgroundColor: AppColors.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          // Search bar at the top
          _buildSearchBar(),
          
          // Status filter dropdown
          _buildStatusFilter(),
          
          // Orders list
          Expanded(
            child: FutureBuilder<List<CustomerOrder>>(
              future: _ordersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                
                // Update orders when future completes
                if (snapshot.hasData && !_isSearching) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() {
                        _allOrders = snapshot.data!;
                        if (!_isSearching && _selectedStatusFilter == 'all') {
                          _filteredOrders = snapshot.data!;
                        } else {
                          // Reapply current filters
                          _filterOrders(_searchController.text);
                        }
                      });
                    }
                  });
                }
                
                return _buildOrdersList();
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Separate widget for order cards to improve performance
class _OrderCard extends StatelessWidget {
  final CustomerOrder order;
  final String Function(double) formatPrice;
  final String Function(DateTime) formatDate;
  final Color Function(String) getStatusColor;
  final VoidCallback onTap;

  const _OrderCard({
    super.key,
    required this.order,
    required this.formatPrice,
    required this.formatDate,
    required this.getStatusColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary( // Isolate repaints for better performance
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row with order ID and status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Order #${order.id}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: getStatusColor(order.status).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        order.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          color: getStatusColor(order.status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Customer info
                Row(
                  children: [
                    Icon(Icons.person, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        order.customerName,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                
                Row(
                  children: [
                    Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      order.customerPhone,
                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Bottom row with price and date
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ລາຄາລວມ',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                        Text(
                          "${formatPrice(order.totalPrice)} kip",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'ວັນທີ',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                        Text(
                          formatDate(order.createdAt),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}