import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/data_repository.dart';

class OrderScreen extends StatefulWidget {
  final int? initialStatus;
  final VoidCallback? onNavigateToCheckout;

  const OrderScreen({super.key, this.initialStatus, this.onNavigateToCheckout});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _repository = DataRepository();
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = false;
  int _currentPage = 1;
  int _totalCount = 0;
  final int _pageSize = 20;
  int? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
    _loadOrders();
  }

  void setStatus(int status) {
    setState(() {
      _selectedStatus = status;
    });
    _loadOrders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders({int page = 1}) async {
    setState(() => _isLoading = true);
    try {
      final result = await _repository.getOrders(
        page: page,
        pageSize: _pageSize,
        status: _selectedStatus,
      );
      setState(() {
        _orders = result['list'] as List<Map<String, dynamic>>;
        _totalCount = result['total'] as int;
        _currentPage = page;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载失败: $e')));
      }
    }
  }

  String _getStatusText(dynamic status) {
    final statusStr = status?.toString() ?? '0';
    switch (statusStr) {
      case '1':
      case 'pending':
        return '待服务';
      case '2':
      case 'completed':
        return '已完成';
      case '3':
      case 'cancelled':
        return '已取消';
      default:
        return '未知';
    }
  }

  Color _getStatusColor(dynamic status) {
    final statusStr = status?.toString() ?? '0';
    switch (statusStr) {
      case '1':
      case 'pending':
        return Colors.orange;
      case '2':
      case 'completed':
        return Colors.green;
      case '3':
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  double _parseAmount(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '¥');

    return Stack(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: '搜索订单号/客户名',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  _loadOrders();
                                },
                              )
                            : null,
                      ),
                      onSubmitted: (_) => _loadOrders(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => _loadOrders(),
                    icon: const Icon(Icons.search),
                    label: const Text('搜索'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _orders.isEmpty
                  ? const Center(child: Text('暂无数据'))
                  : RefreshIndicator(
                      onRefresh: () => _loadOrders(),
                      child: ListView.builder(
                        itemCount: _orders.length,
                        itemBuilder: (context, index) {
                          final order = _orders[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: InkWell(
                              onTap: () => _showOrderDetail(order),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          order['order_no'] ?? '',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getStatusColor(
                                              order['status'] ?? 0,
                                            ).withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            _getStatusText(
                                              order['status'] ?? 0,
                                            ),
                                            style: TextStyle(
                                              color: _getStatusColor(
                                                order['status'] ?? 0,
                                              ),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      order['customer_name'] ?? '未知客户',
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      DateFormat('yyyy-MM-dd HH:mm').format(
                                        DateTime.parse(
                                          order['created_at'] ??
                                              DateTime.now().toIso8601String(),
                                        ),
                                      ),
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '原价: ${currencyFormat.format(_parseAmount(order['total_amount']))}',
                                          style: TextStyle(
                                            color: Colors.grey[500],
                                            fontSize: 12,
                                          ),
                                        ),
                                        Text(
                                          '实付: ${currencyFormat.format(_parseAmount(order['final_amount']))}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.pink,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
            if (_totalCount > _pageSize)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: _currentPage > 1
                          ? () => _loadOrders(page: _currentPage - 1)
                          : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text(
                      '第 $_currentPage / ${(_totalCount / _pageSize).ceil()} 页',
                    ),
                    IconButton(
                      onPressed: _currentPage < (_totalCount / _pageSize).ceil()
                          ? () => _loadOrders(page: _currentPage + 1)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            onPressed: () => widget.onNavigateToCheckout?.call(),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  Future<void> _showOrderDetail(Map<String, dynamic> order) async {
    final orderId = order['id'] as int?;
    if (orderId == null) return;

    final detail = await _repository.getOrderDetail(orderId);
    if (detail == null || !mounted) return;

    if (!mounted) return;
    final localCurrencyFormat = NumberFormat.currency(symbol: '¥');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => _OrderDetailSheet(
          order: detail,
          scrollController: scrollController,
          currencyFormat: localCurrencyFormat,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(
            value,
            style: TextStyle(
              fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
              color: highlight ? Colors.pink : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderDetailSheet extends StatelessWidget {
  final Map<String, dynamic> order;
  final ScrollController scrollController;
  final NumberFormat currencyFormat;

  const _OrderDetailSheet({
    required this.order,
    required this.scrollController,
    required this.currencyFormat,
  });

  double _parseAmount(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  String _getItemTypeText(String? itemType) {
    switch (itemType) {
      case 'project':
        return '项目';
      case 'package':
        return '套餐';
      default:
        return '其他';
    }
  }

  Color _getItemTypeColor(String? itemType) {
    switch (itemType) {
      case 'project':
        return Colors.blue;
      case 'package':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = (order['items'] as List?) ?? [];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('订单详情', style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection('基本信息', [
                    _buildRow('订单号', order['order_no'] ?? ''),
                    _buildRow('客户', order['customer_name'] ?? '未知'),
                    _buildRow('手机', order['customer_phone'] ?? '-'),
                    _buildRow('创建时间', _formatDate(order['created_at'])),
                    _buildRow(
                      '状态',
                      _getStatusText(order['status']),
                      valueColor: _getStatusColor(order['status']),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildSection('费用明细', [
                    _buildRow(
                      '原价',
                      currencyFormat.format(
                        _parseAmount(order['total_amount']),
                      ),
                    ),
                    _buildRow(
                      '优惠',
                      '-${currencyFormat.format(_parseAmount(order['discount_amount']))}',
                    ),
                    _buildRow(
                      '实付金额',
                      currencyFormat.format(
                        _parseAmount(order['final_amount']),
                      ),
                      isBold: true,
                      valueColor: Colors.pink,
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildSection('支付方式', [
                    _buildRow(
                      '卡金支付',
                      currencyFormat.format(
                        _parseAmount(order['use_card_amount']),
                      ),
                    ),
                    _buildRow(
                      '赠送金支付',
                      currencyFormat.format(
                        _parseAmount(order['use_gift_amount']),
                      ),
                    ),
                    _buildRow(
                      '现金支付',
                      currencyFormat.format(
                        _parseAmount(order['use_cash_amount']),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildSection('消费明细', [
                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            '暂无消费项目',
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                        ),
                      )
                    else
                      ...items.map((item) => _buildItemTile(item)),
                  ]),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateStr;
    }
  }

  String _getStatusText(dynamic status) {
    final statusStr = status?.toString() ?? '0';
    switch (statusStr) {
      case '1':
      case 'pending':
        return '待服务';
      case '2':
      case 'completed':
        return '已完成';
      case '3':
      case 'cancelled':
        return '已取消';
      default:
        return '未知';
    }
  }

  Color _getStatusColor(dynamic status) {
    final statusStr = status?.toString() ?? '0';
    switch (statusStr) {
      case '1':
      case 'pending':
        return Colors.orange;
      case '2':
      case 'completed':
        return Colors.green;
      case '3':
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemTile(Map<String, dynamic> item) {
    final itemType = item['item_type'] as String?;
    final itemName =
        item['item_name'] ??
        item['project_name'] ??
        item['package_name'] ??
        '未知项目';
    final quantity = item['quantity'] ?? 1;
    final unitPrice = _parseAmount(item['unit_price']);
    final subtotal = _parseAmount(item['subtotal']);
    final technician = item['technician_name'] as String?;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getItemTypeColor(itemType).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _getItemTypeText(itemType),
                  style: TextStyle(
                    color: _getItemTypeColor(itemType),
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  itemName,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '数量: $quantity × ${currencyFormat.format(unitPrice)}',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              Text(
                currencyFormat.format(subtotal),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.pink,
                ),
              ),
            ],
          ),
          if (technician != null && technician.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '技师: $technician',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}
