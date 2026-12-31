import 'package:material_ui/material_ui.dart';

import '../../core/services/sales_service.dart';
import '../../core/services/invoice_file_service.dart';

class OrderDetailsScreen extends StatefulWidget {
  final int orderId;
  final int storeId;

  const OrderDetailsScreen({
    super.key,
    required this.orderId,
    required this.storeId,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final SalesService _salesService = SalesService();

  bool _isLoading = true;
  bool _isDownloadingInvoice = false;
  String? _errorMessage;
  Map<String, dynamic>? _data;

  static const Color _gold = Color(0xFFB8924B);
  static const Color _background = Color(0xFFF7F7F8);
  static const Color _dark = Color(0xFF252525);

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _salesService.getOrderDetails(
        storeId: widget.storeId,
        orderId: widget.orderId,
      );

      if (!mounted) return;

      setState(() {
        _data = result;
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

  Future<void> _downloadInvoice() async {
    if (_isDownloadingInvoice) return;

    setState(() => _isDownloadingInvoice = true);

    try {
      final bytes = await _salesService.downloadInvoice(
        storeId: widget.storeId,
        orderId: widget.orderId,
      );

      final order = _data?['order'];
      final orderNo = order is Map
          ? (order['order_no']?.toString() ?? widget.orderId.toString())
          : widget.orderId.toString();
      final safeOrderNo = orderNo.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');

      final message = await saveAndOpenInvoice(
        bytes,
        'Invoice-$safeOrderNo.pdf',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: const Color(0xFFCF4545),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isDownloadingInvoice = false);
      }
    }
  }

  String _currency(dynamic value) {
    final amount = double.tryParse(value?.toString() ?? '') ?? 0;
    return '₹${amount.toStringAsFixed(2)}';
  }

  String _date(dynamic value) {
    if (value == null) return '-';

    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) return value.toString();

    return '${parsed.day.toString().padLeft(2, '0')}/'
        '${parsed.month.toString().padLeft(2, '0')}/'
        '${parsed.year}';
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'completed':
      case 'ready':
        return const Color(0xFF16865B);
      case 'partial':
      case 'in_progress':
      case 'processing':
        return const Color(0xFFB7791F);
      case 'unpaid':
      case 'cancelled':
        return const Color(0xFFCF4545);
      default:
        return const Color(0xFF64748B);
    }
  }

  Widget _sectionTitle(String title, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 22),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _dark,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAEAEA)),
      ),
      child: child,
    );
  }

  Widget _infoRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF777777),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                color: _dark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String value) {
    final color = _statusColor(value);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        value.replaceAll('_', ' ').toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildOrderHeader(Map<String, dynamic> order) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'ORDER INFORMATION',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1,
                    color: Color(0xFF888888),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _statusBadge(order['status']?.toString() ?? '-'),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            order['order_no']?.toString() ?? '-',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _dark,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Order date: ${_date(order['order_date'])}',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF777777),
            ),
          ),
          const Divider(height: 25),
          _infoRow('Order status', order['status']?.toString() ?? '-'),
          _infoRow(
            'Payment status',
            order['payment_status']?.toString() ?? '-',
          ),
          _infoRow(
            'Payment method',
            order['payment_method']?.toString() ?? '-',
          ),
        ],
      ),
    );
  }

  Widget _buildCustomer(Map<String, dynamic>? customer) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            customer?['name']?.toString() ?? 'Walk-in Customer',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _dark,
            ),
          ),
          const SizedBox(height: 9),
          _infoRow('Phone', customer?['phone']?.toString() ?? '-'),
          _infoRow('Email', customer?['email']?.toString() ?? '-'),
        ],
      ),
    );
  }

  Widget _buildItems(List items) {
    if (items.isEmpty) {
      return _card(
        child: const Text(
          'No order items found.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      children: items.map<Widget>((item) {
        final product = item['product'];
        final name = product is Map
            ? product['name']?.toString() ?? 'Product'
            : 'Product';

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFEAEAEA)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _dark,
                ),
              ),
              if (product is Map &&
                  product['sku'] != null &&
                  product['sku'].toString().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    'SKU: ${product['sku']}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ),
              const Divider(height: 20),
              _infoRow('Quantity', '${item['quantity'] ?? '-'}'),
              _infoRow('Weight', '${item['weight'] ?? '-'}'),
              _infoRow('Unit price', _currency(item['unit_price'])),
              _infoRow('Making charges', _currency(item['making_charge_amount'])),
              _infoRow('Discount', _currency(item['discount_amount'])),
              _infoRow('GST', _currency(item['gst_amount'])),
              _infoRow('Subtotal', _currency(item['subtotal']), bold: true),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPaymentSummary(Map<String, dynamic> summary) {
    return _card(
      child: Column(
        children: [
          _infoRow('Order total', _currency(summary['total_amount'])),
          _infoRow(
            'Payments received',
            _currency(summary['payments_received']),
          ),
          _infoRow(
            'Exchange credit used',
            _currency(summary['exchange_credit_used']),
          ),
          _infoRow(
            'Exchange credit reversed',
            _currency(summary['exchange_credit_reversed']),
          ),
          const Divider(height: 20),
          _infoRow(
            'Settled amount',
            _currency(summary['settled_amount']),
            bold: true,
          ),
          _infoRow(
            'Outstanding amount',
            _currency(summary['outstanding_amount']),
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPayments(List payments, List exchangeTransactions) {
    final hasPayments = payments.isNotEmpty;
    final hasExchange = exchangeTransactions.isNotEmpty;

    if (!hasPayments && !hasExchange) {
      return _card(
        child: const Text(
          'No payment transactions found.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return _card(
      child: Column(
        children: [
          ...payments.map<Widget>((payment) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.payments_outlined,
                    color: _gold,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          payment['payment_mode']?.toString() ?? 'Payment',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _date(payment['payment_date']),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                        if (payment['reference_no'] != null)
                          Text(
                            'Ref: ${payment['reference_no']}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    _currency(payment['amount']),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF16865B),
                    ),
                  ),
                ],
              ),
            );
          }),
          ...exchangeTransactions.map<Widget>((transaction) {
            final type = transaction['type']?.toString() ?? 'Exchange credit';
            final isReversal = type.toLowerCase() == 'reversal';

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.swap_horiz,
                    color: isReversal
                        ? const Color(0xFFCF4545)
                        : _gold,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isReversal
                              ? 'Exchange credit reversal'
                              : 'Exchange credit used',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _date(transaction['transaction_date']),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${isReversal ? '-' : '+'}${_currency(transaction['amount'])}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isReversal
                          ? const Color(0xFFCF4545)
                          : const Color(0xFF16865B),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final data = _data!;
    final order = Map<String, dynamic>.from(data['order'] ?? {});
    final customer = data['customer'] is Map
        ? Map<String, dynamic>.from(data['customer'])
        : null;
    final items = data['items'] is List ? data['items'] as List : [];
    final summary = data['payment_summary'] is Map
        ? Map<String, dynamic>.from(data['payment_summary'])
        : <String, dynamic>{};
    final payments = data['payments'] is List ? data['payments'] as List : [];
    final exchangeTransactions =
        data['exchange_credit_transactions'] is List
            ? data['exchange_credit_transactions'] as List
            : [];

    return RefreshIndicator(
      onRefresh: _loadOrderDetails,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
        children: [
          _buildOrderHeader(order),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isDownloadingInvoice ? null : _downloadInvoice,
              icon: _isDownloadingInvoice
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.download_rounded),
              label: Text(
                _isDownloadingInvoice ? 'Preparing Invoice...' : 'Download Invoice',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: Colors.white,
                disabledBackgroundColor: _gold.withValues(alpha: 0.65),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
          _sectionTitle('Customer Details'),
          _buildCustomer(customer),
          _sectionTitle('Order Items', trailing: Text(
            '${items.length} items',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          )),
          _buildItems(items),
          _sectionTitle('Payment Summary'),
          _buildPaymentSummary(summary),
          _sectionTitle('Payment History'),
          _buildPayments(payments, exchangeTransactions),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Order Details',
          style: TextStyle(
            color: _dark,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: _dark),
        actions: [
          IconButton(
            onPressed: _loadOrderDetails,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: _gold),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 42,
                          color: Color(0xFFCF4545),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadOrderDetails,
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  ),
                )
              : _data == null
                  ? const Center(child: Text('No order details found.'))
                  : _buildContent(),
    );
  }
}