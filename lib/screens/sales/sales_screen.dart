import 'package:material_ui/material_ui.dart';

import '../../core/services/sales_service.dart';
import 'order_details_screen.dart';

class SalesScreen extends StatefulWidget {
  final Map<String, dynamic> sessionData;

  const SalesScreen({
    super.key,
    required this.sessionData,
  });

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final SalesService _salesService = SalesService();
  final TextEditingController _searchController =
      TextEditingController();

  Map<String, dynamic> _salesData = {};

  List<Map<String, dynamic>> _stores = [];

  int? _selectedStoreId;

  bool _isLoading = true;
  String? _errorMessage;

  String _paymentFilter = 'All';

  int get _storeId => _selectedStoreId ?? 0;

  @override
  void initState() {
    super.initState();

    final rawStores = widget.sessionData['stores'] as List? ?? [];

    _stores = rawStores
        .whereType<Map>()
        .map((store) => Map<String, dynamic>.from(store))
        .toList();

    _selectedStoreId =
        int.tryParse('${widget.sessionData['default_store_id']}');

    if (_selectedStoreId == null && _stores.isNotEmpty) {
      _selectedStoreId =
          int.tryParse('${_stores.first['id']}');
    }

    _loadSales();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSales() async {
    if (_storeId <= 0) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'No store is assigned to your account.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _salesService.getSales(
        storeId: _storeId,
        search: _searchController.text,
        paymentStatus:
            _paymentFilter == 'All' ? null : _paymentFilter,
      );

      if (!mounted) return;

      setState(() {
        _salesData = data;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage =
            error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  String _currency(dynamic value) {
    final amount = double.tryParse('$value') ?? 0;
    return '₹${amount.toStringAsFixed(2)}';
  }

  Color _paymentColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return const Color(0xFF23865B);
      case 'partial':
        return const Color(0xFFCC8A28);
      default:
        return const Color(0xFFD9534F);
    }
  }

  Widget _buildStoreSelector() {
    final selectedStore = _stores.where(
      (store) =>
          int.tryParse('${store['id']}') == _selectedStoreId,
    ).firstOrNull;

    final storeName =
        selectedStore?['name']?.toString() ?? 'Select Store';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      margin: const EdgeInsets.only(bottom: 22),
      decoration: BoxDecoration(
        color: const Color(0xFF252525),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.storefront_outlined,
            color: Color(0xFFD6B46A),
            size: 23,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CURRENT STORE',
                  style: TextStyle(
                    color: Color(0xFFBDBDBD),
                    fontSize: 10,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  storeName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          if (_stores.length > 1)
            DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _selectedStoreId,
                dropdownColor: const Color(0xFF252525),
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Colors.white,
                ),
                items: _stores.map((store) {
                  final id = int.tryParse('${store['id']}');

                  return DropdownMenuItem<int>(
                    value: id,
                    child: Text(
                      store['name'].toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  );
                }).where((item) => item.value != null).toList(),
                onChanged: (value) {
                  if (value == null ||
                      value == _selectedStoreId) {
                    return;
                  }

                  setState(() {
                    _selectedStoreId = value;
                    _salesData = {};
                  });

                  _loadSales();
                },
              ),
            )
          else
            const Icon(
              Icons.lock_outline,
              color: Colors.white70,
              size: 18,
            ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFECE9E2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: const Color(0xFFB8924B),
              size: 23,
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: Color(0xFF252525),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF888888),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label) {
    final selected = _paymentFilter == label;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: const Color(0xFFEFE5D2),
      backgroundColor: Colors.white,
      side: BorderSide(
        color: selected
            ? const Color(0xFFB8924B)
            : const Color(0xFFECE9E2),
      ),
      labelStyle: TextStyle(
        color: selected
            ? const Color(0xFF8B682C)
            : const Color(0xFF666666),
        fontWeight:
            selected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 12,
      ),
      onSelected: (_) {
        setState(() {
          _paymentFilter = label;
        });
        _loadSales();
      },
    );
  }

  Widget _orderCard(Map<String, dynamic> order) {
    final paymentStatus =
        (order['payment_status'] ?? 'Unpaid').toString();

    final customerName =
        (order['customer_name'] ?? 'Walk-in Customer').toString();

    final orderNumber = (order['order_no'] ?? '').toString();

    final amount = _currency(order['total_amount']);

    final orderDate = (order['order_date'] ?? '').toString();

    final orderId = int.tryParse('${order['id']}');

  return InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: orderId == null
        ? null
        : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OrderDetailsScreen(
                  orderId: orderId,
                  storeId: _storeId,
                ),
              ),
            );
          },
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFECE9E2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  orderNumber,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF292929),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _paymentColor(paymentStatus)
                      .withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  paymentStatus,
                  style: TextStyle(
                    color: _paymentColor(paymentStatus),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 18,
                color: Color(0xFF999999),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  customerName,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF555555),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(
            color: Color(0xFFF0EEE9),
            height: 1,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Order date',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF999999),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    orderDate.isEmpty ? '-' : orderDate,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Total amount',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF999999),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    amount,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFB8924B),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );
  }

  @override
  Widget build(BuildContext context) {
    final summary =
        _salesData['summary'] as Map<String, dynamic>? ?? {};

    final orders = (_salesData['orders'] as List?) ?? [];

    final todaySales = _currency(summary['today_sales']);

    final todayOrders = '${summary['today_orders'] ?? 0}';

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Sales',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF252525),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadSales,
            icon: const Icon(
              Icons.refresh_rounded,
              color: Color(0xFFB8924B),
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFB8924B),
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          size: 48,
                          color: Color(0xFFB8924B),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton(
                          onPressed: _loadSales,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  color: const Color(0xFFB8924B),
                  onRefresh: _loadSales,
                  child: ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      _buildStoreSelector(),

                      Row(
                        children: [
                          _summaryCard(
                            title: "Today's Sales",
                            value: todaySales,
                            icon: Icons.currency_rupee_rounded,
                          ),
                          const SizedBox(width: 12),
                          _summaryCard(
                            title: "Today's Orders",
                            value: todayOrders,
                            icon: Icons.receipt_long_outlined,
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'Orders',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF252525),
                        ),
                      ),

                      const SizedBox(height: 13),

                      TextField(
                        controller: _searchController,
                        onSubmitted: (_) => _loadSales(),
                        decoration: InputDecoration(
                          hintText: 'Search order or customer...',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: Color(0xFFB8924B),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () {
                              _searchController.clear();
                              _loadSales();
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFECE9E2),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFECE9E2),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 13),

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _filterChip('All'),
                            const SizedBox(width: 8),
                            _filterChip('Paid'),
                            const SizedBox(width: 8),
                            _filterChip('Partial'),
                            const SizedBox(width: 8),
                            _filterChip('Unpaid'),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      if (orders.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(35),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFECE9E2),
                            ),
                          ),
                          child: const Column(
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 42,
                                color: Color(0xFFB8924B),
                              ),
                              SizedBox(height: 12),
                              Text(
                                'No orders found',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Your sales orders will appear here.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF888888),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...orders.map(
                          (order) => _orderCard(
                            Map<String, dynamic>.from(order as Map),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}