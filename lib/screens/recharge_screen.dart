import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/data_repository.dart';

class RechargeScreen extends StatefulWidget {
  const RechargeScreen({super.key});

  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  final DataRepository _repository = DataRepository();
  Map<String, dynamic>? _selectedCustomer;
  List<Map<String, dynamic>> _searchResults = [];
  final _searchController = TextEditingController();
  final _amountController = TextEditingController();
  final _giftController = TextEditingController();
  bool _isLoading = false;
  bool _showSearchBox = true;
  String _paymentMethod = 'cash';
  Timer? _debounce;

  static const List<Map<String, dynamic>> _presetAmounts = [
    {'amount': 500.0},
    {'amount': 1000.0},
    {'amount': 2000.0},
    {'amount': 5000.0},
  ];

  static const List<int> _giftPercentages = [10, 20, 30, 40, 50];

  bool get _hasValidAmount {
    final text = _amountController.text.trim();
    if (text.isEmpty) return false;
    final amount = double.tryParse(text);
    return amount != null && amount > 0;
  }

  double get _currentAmount {
    return double.tryParse(_amountController.text.trim()) ?? 0;
  }

  double get _currentGift {
    return double.tryParse(_giftController.text.trim()) ?? 0;
  }

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_onAmountChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _amountController.dispose();
    _giftController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String keyword) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _doSearch(keyword);
    });
  }

  Future<void> _doSearch(String keyword) async {
    if (keyword.isEmpty) {
      if (mounted) {
        setState(() => _searchResults = []);
      }
      return;
    }
    setState(() => _isLoading = true);
    try {
      final results = await _repository.getCustomers(keyword: keyword);
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _searchResults = [];
        });
      }
    }
  }

  void _onAmountChanged() {
    if (_currentAmount <= 0) {
      _giftController.text = '';
    } else {
      final currentGift = double.tryParse(_giftController.text.trim()) ?? 0;
      if (currentGift > _currentAmount) {
        _giftController.text = '0';
      }
    }
    setState(() {});
  }

  void _setAmount(double amount) {
    _amountController.text = amount.toStringAsFixed(0);
    if (amount > 0) {
      _giftController.text = '0';
    } else {
      _giftController.text = '';
    }
    setState(() {});
  }

  void _setGift(double gift) {
    final maxGift = _currentAmount;
    if (gift > maxGift) {
      gift = maxGift;
    }
    _giftController.text = gift.toStringAsFixed(0);
    setState(() {});
  }

  void _selectCustomer(Map<String, dynamic> customer) {
    setState(() {
      _selectedCustomer = customer;
      _searchResults = [];
      _showSearchBox = false;
      _amountController.clear();
      _giftController.clear();
    });
    _searchController.clear();
  }

  void _clearCustomer() {
    setState(() {
      _selectedCustomer = null;
      _showSearchBox = true;
      _amountController.clear();
      _giftController.clear();
    });
  }

  Future<void> _submitRecharge() async {
    if (_selectedCustomer == null || !_hasValidAmount) return;

    final amount = double.parse(_amountController.text.trim());
    final gift = double.tryParse(_giftController.text.trim()) ?? 0;

    try {
      await _repository.createRecharge({
        'customer_id': _selectedCustomer!['id'],
        'amount': amount,
        'gift_amount': gift,
        'payment_method': _paymentMethod,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('充值成功'), backgroundColor: Colors.green),
        );
        _clearCustomer();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('充值失败: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '会员充值',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              if (_showSearchBox) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: '输入手机号或姓名搜索客户',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: _onSearchChanged,
                  onSubmitted: _doSearch,
                ),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                if (_searchResults.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    constraints: const BoxConstraints(maxHeight: 240),
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final customer = _searchResults[index];
                        return ListTile(
                          dense: true,
                          leading: CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.pink.shade100,
                            child: Text(
                              (customer['name'] ?? '?')[0],
                              style: const TextStyle(
                                color: Colors.pink,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            customer['name'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            '${customer['phone'] ?? ''}  |  余额: ¥${((customer['balance'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          onTap: () => _selectCustomer(customer),
                        );
                      },
                    ),
                  ),
              ],
            ],
          ),
        ),
        if (_selectedCustomer != null)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.pink.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.pink.shade200,
                              child: Text(
                                (_selectedCustomer!['name'] ?? '')[0],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedCustomer!['name'] ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    _selectedCustomer!['phone'] ?? '',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: _clearCustomer,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildBalanceChip(
                              '卡金',
                              '¥${((_selectedCustomer!['balance'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)}',
                              Colors.green.shade700,
                            ),
                            const SizedBox(width: 12),
                            _buildBalanceChip(
                              '赠送',
                              '¥${((_selectedCustomer!['gift_balance'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)}',
                              Colors.deepOrange,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    '充值金额',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _amountController,
                    decoration: const InputDecoration(
                      prefixText: '¥ ',
                      hintText: '输入充值金额',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}'),
                      ),
                    ],
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _presetAmounts.map((preset) {
                      return ActionChip(
                        label: Text(
                          '¥${(preset['amount'] as double).toStringAsFixed(0)}',
                        ),
                        onPressed: () => _setAmount(preset['amount'] as double),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    '赠送金额',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _giftController,
                    decoration: InputDecoration(
                      prefixText: '¥ ',
                      hintText: '输入赠送金额',
                      border: const OutlineInputBorder(),
                      enabled: _hasValidAmount,
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}'),
                      ),
                    ],
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  if (_hasValidAmount)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _giftPercentages.map((percentage) {
                        final giftAmount = (_currentAmount * percentage / 100)
                            .roundToDouble();
                        return ActionChip(
                          label: Text(
                            '$percentage%\n¥${giftAmount.toStringAsFixed(0)}',
                          ),
                          onPressed: () => _setGift(giftAmount),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 24),
                  const Text(
                    '支付方式',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'cash', label: Text('现金')),
                      ButtonSegment(value: 'wechat', label: Text('微信')),
                      ButtonSegment(value: 'alipay', label: Text('支付宝')),
                    ],
                    selected: {_paymentMethod},
                    onSelectionChanged: (selection) {
                      setState(() => _paymentMethod = selection.first);
                    },
                  ),
                  const SizedBox(height: 24),
                  if (_hasValidAmount)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Text(
                                '充值金额',
                                style: TextStyle(color: Colors.grey),
                              ),
                              Text(
                                '¥${_currentAmount.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              const Text(
                                '赠送金额',
                                style: TextStyle(color: Colors.grey),
                              ),
                              Text(
                                _currentGift > 0
                                    ? '+¥${_currentGift.toStringAsFixed(2)}'
                                    : '¥0',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: _currentGift > 0
                                      ? Colors.orange
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _hasValidAmount ? _submitRecharge : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        _hasValidAmount
                            ? '确认充值 ¥${_currentAmount.toStringAsFixed(2)}'
                            : '请输入充值金额',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          )
        else
          const Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_search, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    '搜索客户开始充值',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBalanceChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: TextStyle(color: color, fontSize: 12)),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
