import 'package:material_ui/material_ui.dart';

import '../../core/services/session_service.dart';
import '../../core/services/dashboard_service.dart';

class DashboardScreen extends StatefulWidget {
  final Map<String, dynamic> sessionData;
  final SessionService sessionService;

  const DashboardScreen({
    super.key,
    required this.sessionData,
    required this.sessionService,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DashboardService _dashboardService = DashboardService();

  Map<String, dynamic>? _dashboardData;
  List<Map<String, dynamic>> _stores = [];

  int? _selectedStoreId;
  bool _isLoading = true;
  String? _errorMessage;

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

    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    if (_selectedStoreId == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'No store is available for this account.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _dashboardService.getDashboard(
        storeId: _selectedStoreId!,
      );

      if (!mounted) return;

      setState(() {
        _dashboardData = data;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    await widget.sessionService.logout();
  }

  String _currency(dynamic value) {
    final amount = double.tryParse('$value') ?? 0;
    return '₹ ${amount.toStringAsFixed(2)}';
  }

  String _number(dynamic value) {
    return '${value ?? 0}';
  }

  Widget _buildCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return _DashboardCard(
      title: title,
      value: value,
      icon: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user =
        widget.sessionData['user'] as Map<String, dynamic>? ?? {};

    final organisation =
        widget.sessionData['organisation'] as Map<String, dynamic>? ?? {};

    final today =
        _dashboardData?['today'] as Map<String, dynamic>? ?? {};

    final inventory =
        _dashboardData?['inventory'] as Map<String, dynamic>? ?? {};

    final repairs =
        _dashboardData?['repairs'] as Map<String, dynamic>? ?? {};

    final permissions =
        _dashboardData?['permissions'] as Map<String, dynamic>? ?? {};

    final selectedStore = _stores.cast<Map<String, dynamic>>().where(
      (store) => int.tryParse('${store['id']}') == _selectedStoreId,
    ).firstOrNull;

    final storeName =
        selectedStore?['name'] ?? 'Select Store';

    final cards = <Widget>[];

    if (permissions['sales'] == true) {
      cards.add(
        _buildCard(
          title: "Today's Sales",
          value: _currency(today['sales']),
          icon: Icons.currency_rupee,
        ),
      );

      cards.add(
        _buildCard(
          title: "Today's Orders",
          value: _number(today['orders']),
          icon: Icons.receipt_long_outlined,
        ),
      );
    }

    if (permissions['products'] == true) {
      cards.add(
        _buildCard(
          title: 'Total Products',
          value: _number(inventory['total_products']),
          icon: Icons.diamond_outlined,
        ),
      );
    }

    if (permissions['stock'] == true) {
      cards.add(
        _buildCard(
          title: 'Stock Weight',
          value:
              '${inventory['total_stock_weight'] ?? 0} g',
          icon: Icons.inventory_2_outlined,
        ),
      );

      cards.add(
        _buildCard(
          title: 'Low Stock Items',
          value: _number(inventory['low_stock_count']),
          icon: Icons.warning_amber_outlined,
        ),
      );
    }

    if (permissions['repairs'] == true) {
      cards.add(
        _buildCard(
          title: 'Repair Jobs',
          value: _number(repairs['total']),
          icon: Icons.handyman_outlined,
        ),
      );

      cards.add(
        _buildCard(
          title: 'Ready for Delivery',
          value: _number(repairs['ready']),
          icon: Icons.check_circle_outline,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'JewelCraft',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _loadDashboard,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDashboard,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${user['name'] ?? 'User'}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  organisation['name'] ?? 'Your Organisation',
                  style: const TextStyle(
                    color: Color(0xFF777777),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 22),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF252525),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        color: Color(0xFFD6B46A),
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
                              storeName.toString(),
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
                        DropdownButton<int>(
                          value: _selectedStoreId,
                          dropdownColor: const Color(0xFF252525),
                          underline: const SizedBox(),
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.white,
                          ),
                          items: _stores.map((store) {
                            final id =
                                int.tryParse('${store['id']}');

                            return DropdownMenuItem<int>(
                              value: id,
                              child: Text(
                                store['name'].toString(),
                                style: const TextStyle(
                                  color: Colors.white,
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
                              _dashboardData = null;
                            });

                            _loadDashboard();
                          },
                        )
                      else
                        const Icon(
                          Icons.lock_outline,
                          color: Colors.white70,
                          size: 18,
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  "Today's Overview",
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 14),

                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_errorMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3F0),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 30,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadDashboard,
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  )
                else if (cards.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No dashboard metrics are available for your permissions.',
                    ),
                  )
                else
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.45,
                    children: cards,
                  ),

                const SizedBox(height: 28),

                if (!_isLoading &&
                    permissions['repairs'] == true) ...[
                  const Text(
                    'Repair Overview',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'In Progress: ${repairs['in_progress'] ?? 0}    '
                    'Overdue: ${repairs['overdue'] ?? 0}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                ],

                if (!_isLoading &&
                    permissions['repair_financials'] == true) ...[
                  const Text(
                    'Repair Financials',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _FinancialSummary(
                    data: _dashboardData?['repair_financials']
                        as Map<String, dynamic>?,
                  ),
                ],

                const SizedBox(height: 30),

                Text(
                  'Signed in as ${user['role_name'] ?? user['role'] ?? 'User'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF888888),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _DashboardCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFECE9E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: const Color(0xFFB8924B), size: 23),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF777777),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FinancialSummary extends StatelessWidget {
  final Map<String, dynamic>? data;

  const _FinancialSummary({this.data});

  String _currency(dynamic value) {
    final amount = double.tryParse('$value') ?? 0;
    return '₹ ${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const Text('Financial data unavailable.');
    }

    final items = {
      'Estimated': data!['estimated'],
      'Final': data!['final'],
      'Payments': data!['payments'],
      'Refunds': data!['refunds'],
      'Outstanding': data!['outstanding'],
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFECE9E2)),
      ),
      child: Column(
        children: items.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(entry.key),
                Text(
                  _currency(entry.value),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}