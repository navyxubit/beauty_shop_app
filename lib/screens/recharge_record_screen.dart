import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/data_repository.dart';

class RechargeRecordScreen extends StatefulWidget {
  const RechargeRecordScreen({super.key});

  @override
  State<RechargeRecordScreen> createState() => _RechargeRecordScreenState();
}

class _RechargeRecordScreenState extends State<RechargeRecordScreen> {
  final DataRepository _repository = DataRepository();
  List<Map<String, dynamic>> _records = [];
  bool _isLoading = false;
  int _currentPage = 1;
  int _totalCount = 0;
  final int _pageSize = 20;
  String? _selectedKeyword;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadRecords({int page = 1, String? keyword}) async {
    final kw = keyword ?? _selectedKeyword;
    setState(() => _isLoading = true);
    try {
      final result = await _repository.getRecharges(
        page: page,
        pageSize: _pageSize,
        keyword: kw?.isNotEmpty == true ? kw : null,
      );
      setState(() {
        _records = result['list'] as List<Map<String, dynamic>>;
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

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '¥');

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Autocomplete<Map<String, dynamic>>(
                  initialValue: _selectedKeyword != null
                      ? TextEditingValue(text: _selectedKeyword!)
                      : null,
                  optionsBuilder: (textEditingValue) async {
                    if (textEditingValue.text.length < 2) {
                      return const [];
                    }
                    try {
                      return await _repository.getCustomers(
                        keyword: textEditingValue.text,
                      );
                    } catch (_) {
                      return const [];
                    }
                  },
                  displayStringForOption: (customer) =>
                      '${customer['name']}  ${customer['phone'] ?? ''}',
                  fieldViewBuilder:
                      (context, controller, focusNode, onSubmitted) {
                        return TextField(
                          controller: controller,
                          focusNode: focusNode,
                          decoration: const InputDecoration(
                            hintText: '搜索客户姓名或手机号',
                            prefixIcon: Icon(Icons.search),
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.arrow_drop_down),
                          ),
                        );
                      },
                  optionsViewBuilder: (context, onSelected, options) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 8,
                        borderRadius: BorderRadius.circular(8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 300),
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: options.length,
                            itemBuilder: (context, index) {
                              final customer = options.elementAt(index);
                              return ListTile(
                                leading: CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Colors.pink.shade100,
                                  child: Text(
                                    (customer['name'] ?? '?')[0],
                                    style: const TextStyle(color: Colors.pink),
                                  ),
                                ),
                                title: Text(
                                  customer['name'] ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: Text(
                                  '${customer['phone'] ?? ''}  |  余额: ¥${((customer['balance'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                onTap: () => onSelected(customer),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                  onSelected: (customer) {
                    setState(() {
                      _selectedKeyword = customer['name'] as String?;
                    });
                    _loadRecords(keyword: _selectedKeyword);
                  },
                ),
              ),
              if (_selectedKeyword != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: '清除筛选',
                  onPressed: () {
                    setState(() => _selectedKeyword = null);
                    _loadRecords();
                  },
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _records.isEmpty
              ? const Center(child: Text('暂无充值记录'))
              : RefreshIndicator(
                  onRefresh: () => _loadRecords(),
                  child: ListView.builder(
                    itemCount: _records.length,
                    itemBuilder: (context, index) {
                      final record = _records[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.green.shade100,
                            child: const Icon(
                              Icons.savings,
                              color: Colors.green,
                            ),
                          ),
                          title: Text(
                            record['customer_name']?.toString() ?? '未知客户',
                          ),
                          subtitle: Text(
                            '${record['customer_phone'] ?? ''} | ${record['payment_method'] == 'cash'
                                ? '现金'
                                : record['payment_method'] == 'wechat'
                                ? '微信'
                                : '支付宝'}',
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '+${currencyFormat.format(record['amount'] ?? 0)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              if ((record['gift_amount'] ?? 0) > 0)
                                Text(
                                  '赠送 ${currencyFormat.format(record['gift_amount'] ?? 0)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                            ],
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
                      ? () => _loadRecords(page: _currentPage - 1)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('第 $_currentPage / ${(_totalCount / _pageSize).ceil()} 页'),
                IconButton(
                  onPressed: _currentPage < (_totalCount / _pageSize).ceil()
                      ? () => _loadRecords(page: _currentPage + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
