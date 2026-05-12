import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/data_repository.dart';
import 'cart_page.dart';

class CartItem {
  int itemType;
  int? projectId;
  int? purchaseId;
  String name;
  double unitPrice;
  int quantity;
  int? technicianId;
  String? technicianName;
  int? remainingTimes;
  List<Map<String, dynamic>>? subItems;

  CartItem({
    required this.itemType,
    this.projectId,
    this.purchaseId,
    required this.name,
    required this.unitPrice,
    this.quantity = 1,
    this.technicianId,
    this.technicianName,
    this.remainingTimes,
    this.subItems,
  });

  double get subtotal => unitPrice * quantity;

  Map<String, dynamic> toJson() => {
    'item_type': itemType == 1
        ? 'project'
        : (itemType == 2 ? 'package' : 'package_usage'),
    'item_id': projectId ?? purchaseId ?? 0,
    'item_name': name,
    'unit_price': unitPrice,
    'quantity': quantity,
    'subtotal': subtotal,
    'technician_id': technicianId,
    'technician_name': technicianName,
    'remaining_times': remainingTimes,
    'selected_project_ids':
        subItems?.map((e) => e['project_id']).toList() ?? [],
  };
}

class CheckoutScreen extends StatefulWidget {
  final int? customerId;
  final int? orderId;

  const CheckoutScreen({super.key, this.customerId, this.orderId});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen>
    with WidgetsBindingObserver {
  final _repository = DataRepository();
  final currencyFormat = NumberFormat.currency(symbol: '¥');

  Map<String, dynamic>? _selectedCustomer;
  List<Map<String, dynamic>> _projects = [];
  List<Map<String, dynamic>> _packages = [];
  List<Map<String, dynamic>> _customerPackages = [];
  List<CartItem> _cart = [];
  List<Map<String, dynamic>> _technicians = [];
  bool _isLoading = false;
  bool _showCart = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _repository.getProjects(),
        _repository.getPackages(),
        _repository.getEmployees(),
      ]);
      final technicians = (results[2] as List)
          .where((e) => e['role_code'] == 'technician')
          .cast<Map<String, dynamic>>()
          .toList();
      setState(() {
        _projects = results[0];
        _packages = results[1];
        _technicians = technicians;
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

  Widget _buildTechnicianDropdown(CartItem item, int index) {
    return DropdownButtonFormField<int?>(
      value: item.technicianId,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Colors.white,
      ),
      hint: const Text('选择技师'),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('未选择', style: TextStyle(color: Colors.grey)),
        ),
        ..._technicians.map(
          (t) => DropdownMenuItem<int?>(
            value: t['id'] as int?,
            child: Text(t['emp_name'] ?? t['name'] ?? ''),
          ),
        ),
      ],
      onChanged: (value) {
        final tech = value != null
            ? _technicians.firstWhere((t) => t['id'] == value, orElse: () => {})
            : <String, dynamic>{};
        _updateTechnician(
          index,
          value,
          tech['emp_name'] as String? ?? tech['name'] as String?,
        );
      },
    );
  }

  Future<void> _selectCustomer(Map<String, dynamic> customer) async {
    setState(() => _selectedCustomer = customer);
    await _loadCustomerPackages(customer['id']);
  }

  Future<void> _loadCustomerPackages(int customerId) async {
    try {
      final packages = await _repository.getCustomerPackages(customerId);
      setState(() {
        _customerPackages = packages
            .where((p) => p['status'] == 'active')
            .toList();
      });
    } catch (e) {
      debugPrint('加载客户套餐失败: $e');
    }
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

  int get _availablePackageCount => _customerPackages
      .where((p) => ((p['remaining_times'] as int?) ?? 0) > 0)
      .length;

  void _clearCustomer() {
    setState(() {
      _selectedCustomer = null;
      _customerPackages = [];
      _cart = [];
    });
  }

  void _addToCart(CartItem item) {
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请先选择客户')));
      return;
    }

    setState(() {
      final existingIndex = _cart.indexWhere(
        (c) =>
            c.itemType == item.itemType &&
            c.projectId == item.projectId &&
            c.purchaseId == item.purchaseId,
      );

      if (existingIndex >= 0) {
        _cart[existingIndex].quantity += 1;
      } else {
        _cart.add(item);
      }
    });
  }

  void _addProject(Map<String, dynamic> project) {
    final discount = (_selectedCustomer?['project_discount'] ?? 100) as int;
    final price = (project['price'] as num?)?.toDouble() ?? 0.0;
    final discountedPrice = price * discount / 100;

    _addToCart(
      CartItem(
        itemType: 1,
        projectId: project['id'],
        name: project['name'] ?? '',
        unitPrice: discountedPrice,
        subItems: null,
      ),
    );
  }

  void _addPackage(Map<String, dynamic> package) {
    final discount = (_selectedCustomer?['package_discount'] ?? 100) as int;
    final price = (package['price'] as num?)?.toDouble() ?? 0.0;
    final discountedPrice = price * discount / 100;

    _addToCart(
      CartItem(
        itemType: 2,
        purchaseId: package['id'],
        name: package['name'] ?? '',
        unitPrice: discountedPrice,
      ),
    );
  }

  void _showPackageDetail(Map<String, dynamic> package) {
    final type = package['type'] as String? ?? 'times';
    final times = package['times'] as int?;
    final price = (package['price'] as num?)?.toDouble() ?? 0;
    final originalPrice = (package['original_price'] as num?)?.toDouble() ?? 0;
    final validDays = package['valid_days'] as int?;
    final description = package['description'] as String?;

    final isWideScreen = MediaQuery.of(context).size.width >= 600;

    if (isWideScreen) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.card_giftcard, color: Colors.purple),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  package['name'] ?? '',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (originalPrice > 0 && originalPrice != price)
                    _detailRow(
                      '原价',
                      '¥${originalPrice.toStringAsFixed(2)}',
                      valueStyle: TextStyle(
                        decoration: TextDecoration.lineThrough,
                        color: Colors.grey[500],
                      ),
                    ),
                  _detailRow(
                    '售价',
                    currencyFormat.format(price),
                    valueStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.pink,
                    ),
                  ),
                  _detailRow('类型', type == 'times' ? '次卡' : '储值'),
                  if (type == 'times' && times != null)
                    _detailRow('总次数', '$times 次'),
                  if (validDays != null) _detailRow('有效期', '$validDays 天'),
                  if (description != null && description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Divider(),
                    Text(
                      '套餐说明',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('关闭'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _addPackage(package);
              },
              icon: const Icon(Icons.add_shopping_cart, size: 18),
              label: const Text('加入购物车'),
            ),
          ],
        ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (ctx) => DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.3,
          maxChildSize: 0.8,
          expand: false,
          builder: (ctx, scrollController) => SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(20),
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
                Row(
                  children: [
                    const Icon(
                      Icons.card_giftcard,
                      color: Colors.purple,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        package['name'] ?? '',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (originalPrice > 0 && originalPrice != price)
                  _detailRow(
                    '原价',
                    '¥${originalPrice.toStringAsFixed(2)}',
                    valueStyle: TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: Colors.grey[500],
                    ),
                  ),
                _detailRow(
                  '售价',
                  currencyFormat.format(price),
                  valueStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.pink,
                  ),
                ),
                _detailRow('类型', type == 'times' ? '次卡' : '储值'),
                if (type == 'times' && times != null)
                  _detailRow('总次数', '$times 次'),
                if (validDays != null) _detailRow('有效期', '$validDays 天'),
                if (description != null && description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Divider(),
                  Text(
                    '套餐说明',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _addPackage(package);
                    },
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('加入购物车'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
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

  void _showCustomerPackageDetail(Map<String, dynamic> cp) {
    final remaining = ((cp['remaining_times'] as int?) ?? 0);
    final totalTimes = (cp['total_times'] as int?) ?? 0;
    final usedTimes = (cp['used_times'] as int?) ?? 0;
    final packageType = cp['package_type'] as String? ?? 'times';

    final isWideScreen = MediaQuery.of(context).size.width >= 600;

    if (isWideScreen) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.card_membership, color: Colors.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  cp['package_name'] ?? '',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _detailRow('类型', packageType == 'times' ? '次卡' : '储值'),
                  if (packageType == 'times') ...[
                    _detailRow('总次数', '$totalTimes 次'),
                    _detailRow('已用次数', '$usedTimes 次'),
                    _detailRow(
                      '剩余次数',
                      '$remaining 次',
                      valueStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: remaining > 0 ? Colors.green : Colors.red,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: totalTimes > 0 ? usedTimes / totalTimes : 0,
                        minHeight: 8,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          remaining > 0 ? Colors.green : Colors.red,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '使用进度: $usedTimes / $totalTimes',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ] else ...[
                    _detailRow(
                      '剩余余额',
                      currencyFormat.format(
                        (cp['remaining_balance'] as num?)?.toDouble() ?? 0,
                      ),
                      valueStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.pink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('关闭'),
            ),
            if (remaining > 0)
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _useCustomerPackage(cp);
                },
                icon: const Icon(Icons.play_arrow, size: 18),
                label: const Text('使用套餐'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
          ],
        ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (ctx) => DraggableScrollableSheet(
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.75,
          expand: false,
          builder: (ctx, scrollController) => SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(20),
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
                Row(
                  children: [
                    const Icon(
                      Icons.card_membership,
                      color: Colors.green,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        cp['package_name'] ?? '',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _detailRow('类型', packageType == 'times' ? '次卡' : '储值'),
                if (packageType == 'times') ...[
                  _detailRow('总次数', '$totalTimes 次'),
                  _detailRow('已用次数', '$usedTimes 次'),
                  _detailRow(
                    '剩余次数',
                    '$remaining 次',
                    valueStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: remaining > 0 ? Colors.green : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: totalTimes > 0 ? usedTimes / totalTimes : 0,
                      minHeight: 8,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        remaining > 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '使用进度: $usedTimes / $totalTimes',
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                ] else ...[
                  _detailRow(
                    '剩余余额',
                    currencyFormat.format(
                      (cp['remaining_balance'] as num?)?.toDouble() ?? 0,
                    ),
                    valueStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.pink,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (remaining > 0)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _useCustomerPackage(cp);
                      },
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('使用套餐'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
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

  Widget _detailRow(String label, String value, {TextStyle? valueStyle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          Text(value, style: valueStyle ?? const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  void _useCustomerPackage(Map<String, dynamic> customerPackage) {
    final remainingTimes = (customerPackage['remaining_times'] ?? 0) as int;
    if (remainingTimes <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('该套餐已用完')));
      return;
    }

    _addToCart(
      CartItem(
        itemType: 3,
        purchaseId: customerPackage['id'],
        name: customerPackage['package_name'] ?? '',
        unitPrice: 0,
        remainingTimes: remainingTimes,
      ),
    );
  }

  void _removeFromCart(int index) {
    setState(() {
      _cart.removeAt(index);
    });
  }

  void _updateTechnician(int index, int? technicianId, String? technicianName) {
    setState(() {
      _cart[index].technicianId = technicianId;
      _cart[index].technicianName = technicianName;
    });
  }

  double get _totalAmount => _cart.fold(0, (sum, item) => sum + item.subtotal);

  void _submitOrder() {
    if (_selectedCustomer == null || _cart.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请选择客户并添加服务')));
      return;
    }

    final noTechItem = _cart.firstWhere(
      (c) => c.technicianId == null,
      orElse: () => CartItem(itemType: 0, name: '', unitPrice: 0),
    );

    if (noTechItem.technicianId == null && noTechItem.name.isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('请为"${noTechItem.name}"选择技师')));
      return;
    }

    _showSettleDialog();
  }

  void _showSettleDialog() {
    final giftBalance =
        (_selectedCustomer?['gift_balance'] as num?)?.toDouble() ?? 0;
    final cardBalance =
        (_selectedCustomer?['balance'] as num?)?.toDouble() ?? 0;
    final actualAmount = _totalAmount;

    // 自动优先扣减赠送金额的逻辑
    final giftAmt = giftBalance >= actualAmount ? actualAmount : giftBalance;
    final remainingAfterGift = actualAmount - giftAmt;
    final cardAmt = cardBalance >= remainingAfterGift
        ? remainingAfterGift
        : cardBalance;
    final cashAmt = remainingAfterGift - cardAmt;

    final giftController = TextEditingController(
      text: giftAmt.toStringAsFixed(2),
    );
    final cardController = TextEditingController(
      text: cardAmt.toStringAsFixed(2),
    );
    final cashController = TextEditingController(
      text: cashAmt.toStringAsFixed(2),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('结算'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '应付金额: ${currencyFormat.format(actualAmount)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.pink,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: giftController,
                decoration: InputDecoration(
                  labelText: '赠送金支付',
                  helperText: '余额: ${currencyFormat.format(giftBalance)}',
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) => _updatePayment(
                  value,
                  giftController,
                  cardController,
                  cashController,
                  giftBalance,
                  cardBalance,
                  actualAmount,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: cardController,
                decoration: InputDecoration(
                  labelText: '卡金支付',
                  helperText: '余额: ${currencyFormat.format(cardBalance)}',
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) => _updatePayment(
                  value,
                  giftController,
                  cardController,
                  cashController,
                  giftBalance,
                  cardBalance,
                  actualAmount,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: cashController,
                decoration: const InputDecoration(labelText: '现金支付'),
                keyboardType: TextInputType.number,
                readOnly: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              final giftAmt = double.tryParse(giftController.text) ?? 0;
              final cardAmt = double.tryParse(cardController.text) ?? 0;
              final cashAmt = double.tryParse(cashController.text) ?? 0;

              if (giftAmt + cardAmt + cashAmt < actualAmount) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '支付总额不能小于应付金额 ${currencyFormat.format(actualAmount)}',
                    ),
                  ),
                );
                return;
              }

              Navigator.pop(context);
              await _confirmOrder(giftAmt, cardAmt, cashAmt);
            },
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }

  void _updatePayment(
    String changedValue,
    TextEditingController giftController,
    TextEditingController cardController,
    TextEditingController cashController,
    double giftBalance,
    double cardBalance,
    double actualAmount,
  ) {
    final giftAmt = double.tryParse(giftController.text) ?? 0;
    final cardAmt = double.tryParse(cardController.text) ?? 0;
    final remaining = actualAmount - giftAmt - cardAmt;
    cashController.text = remaining > 0 ? remaining.toStringAsFixed(2) : '0.00';
  }

  Future<void> _confirmOrder(
    double giftAmt,
    double cardAmt,
    double cashAmt,
  ) async {
    try {
      final totalAmount = _totalAmount;
      final finalAmount = giftAmt + cardAmt + cashAmt;
      final discountAmount = totalAmount - finalAmount;

      final orderData = {
        'customer_id': _selectedCustomer!['id'],
        'order_type': 'service',
        'total_amount': totalAmount,
        'discount_amount': discountAmount > 0 ? discountAmount : 0,
        'final_amount': finalAmount,
        'use_gift_amount': giftAmt,
        'use_card_amount': cardAmt,
        'use_cash_amount': cashAmt,
        'status': 'completed',
      };
      final items = _cart.map((c) => c.toJson()).toList();
      await _repository.createOrder(orderData, items);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('结算成功')));
        _clearCustomer();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('结算失败: $e')));
      }
    }
  }

  Widget _buildCartPanel() {
    final isWideScreen = MediaQuery.of(context).size.width >= 800;
    final panelWidth = isWideScreen ? 380.0 : double.infinity;

    return Container(
      width: panelWidth,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.pink.shade50,
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                const Icon(Icons.shopping_cart, color: Colors.pink),
                const SizedBox(width: 8),
                const Text(
                  '购物车',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                if (_cart.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() => _cart.clear()),
                    child: const Text('清空'),
                  ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _showCart = false),
                ),
              ],
            ),
          ),
          if (_selectedCustomer != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.pink.shade100,
                        child: Text(
                          (_selectedCustomer!['name'] ?? '')[0],
                          style: const TextStyle(
                            color: Colors.pink,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _selectedCustomer!['name'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _selectedCustomer!['phone'] ?? '',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildBalanceChip(
                        '卡金',
                        currencyFormat.format(
                          (_selectedCustomer!['balance'] as num?)?.toDouble() ??
                              0,
                        ),
                        Colors.green,
                      ),
                      const SizedBox(width: 8),
                      _buildBalanceChip(
                        '赠送',
                        currencyFormat.format(
                          (_selectedCustomer!['gift_balance'] as num?)
                                  ?.toDouble() ??
                              0,
                        ),
                        Colors.orange,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          Expanded(
            child: _cart.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '购物车为空',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '请选择服务项目',
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(8),
                    itemCount: _cart.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = _cart[index];
                      final isWideScreen =
                          MediaQuery.of(context).size.width >= 800;

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: item.itemType == 1
                                        ? Colors.blue
                                        : item.itemType == 2
                                        ? Colors.purple
                                        : Colors.green,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    item.itemType == 1
                                        ? '项目'
                                        : item.itemType == 2
                                        ? '套餐'
                                        : '使用',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (item.itemType != 3)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.pink.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      currencyFormat.format(item.unitPrice),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.pink,
                                      ),
                                    ),
                                  ),
                                if (item.itemType == 3)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '免费',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                  ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                    size: 22,
                                  ),
                                  onPressed: () => _removeFromCart(index),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (_technicians.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.person,
                                          size: 16,
                                          color: Colors.pink.shade400,
                                        ),
                                        const SizedBox(width: 8),
                                        const Text(
                                          '选择技师',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.pink,
                                          ),
                                        ),
                                        if (item.technicianId != null)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.green.shade100,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.check_circle,
                                                  size: 12,
                                                  color: Colors.green.shade700,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  item.technicianName ?? '',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        Colors.green.shade700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    if (isWideScreen)
                                      SizedBox(
                                        width: 200,
                                        child: _buildTechnicianDropdown(
                                          item,
                                          index,
                                        ),
                                      )
                                    else
                                      _buildTechnicianDropdown(item, index),
                                  ],
                                ),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.warning_amber,
                                      size: 16,
                                      color: Colors.orange.shade700,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '暂无技师，请先在设置中添加技师',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.orange.shade700,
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
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('合计:', style: TextStyle(fontSize: 16)),
                    Text(
                      currencyFormat.format(_totalAmount),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedCustomer != null && _cart.isNotEmpty
                        ? _submitOrder
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      '确认收款',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceSection() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          TabBar(
            tabs: [
              const Tab(text: '项目'),
              const Tab(text: '套餐'),
              Tab(
                text: _selectedCustomer != null
                    ? '已购套餐(${_availablePackageCount})'
                    : '已购套餐',
              ),
            ],
            labelColor: Colors.pink,
            indicatorColor: Colors.pink,
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildProjectList(),
                _buildPackageList(),
                _buildCustomerPackageList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectList() {
    if (_projects.isEmpty) {
      return const Center(child: Text('暂无项目'));
    }
    return ListView.builder(
      itemCount: _projects.length,
      itemBuilder: (context, index) {
        final project = _projects[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.blue.shade50,
            child: const Icon(Icons.spa, color: Colors.blue),
          ),
          title: Text(project['name'] ?? ''),
          subtitle: Text('${project['duration'] ?? 60}分钟'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                currencyFormat.format(
                  (project['price'] as num?)?.toDouble() ?? 0,
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.pink,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.add_circle, color: Colors.pink),
                onPressed: () => _addProject(project),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPackageList() {
    if (_packages.isEmpty) {
      return const Center(child: Text('暂无套餐'));
    }
    return ListView.builder(
      itemCount: _packages.length,
      itemBuilder: (context, index) {
        final pkg = _packages[index];
        final type = pkg['type'] as String? ?? 'times';
        final times = pkg['times'] as int?;
        final subtitle = type == 'times'
            ? '${times ?? 0}次  |  ¥${((pkg['price'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}'
            : '储值  |  ¥${((pkg['price'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}';
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.purple.shade50,
            child: const Icon(Icons.card_giftcard, color: Colors.purple),
          ),
          title: Text(pkg['name'] ?? ''),
          subtitle: Text(subtitle),
          trailing: IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.pink),
            onPressed: () => _addPackage(pkg),
          ),
          onTap: () => _showPackageDetail(pkg),
        );
      },
    );
  }

  Widget _buildCustomerPackageList() {
    if (_customerPackages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.card_membership, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 8),
            Text('暂无已购套餐', style: TextStyle(color: Colors.grey.shade500)),
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: _customerPackages.length,
      itemBuilder: (context, index) {
        final cp = _customerPackages[index];
        final totalTimes = (cp['total_times'] ?? 0) as int;
        final usedTimes = (cp['used_times'] ?? 0) as int;
        final remaining = totalTimes - usedTimes;
        final packageType = cp['package_type'] as String? ?? 'times';

        String subtitle;
        bool canUse = false;

        if (packageType == 'times') {
          subtitle = '总次数: $totalTimes | 已用: $usedTimes | 剩余: $remaining 次';
          canUse = remaining > 0;
        } else {
          final remainingBalance = (cp['remaining_balance'] ?? 0.0) as double;
          subtitle = '余额: ${currencyFormat.format(remainingBalance)}';
          canUse = remainingBalance > 0;
        }

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.green.shade50,
            child: const Icon(Icons.card_membership, color: Colors.green),
          ),
          title: Text(cp['package_name'] ?? '未命名套餐'),
          subtitle: Text(subtitle),
          trailing: IconButton(
            icon: Icon(
              Icons.add_circle,
              color: canUse ? Colors.green : Colors.grey,
            ),
            onPressed: canUse ? () => _useCustomerPackage(cp) : null,
          ),
          onTap: () => _showCustomerPackageDetail(cp),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      body: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (_selectedCustomer != null) ...[
                        CircleAvatar(
                          backgroundColor: Colors.pink.shade100,
                          child: Text(
                            (_selectedCustomer!['name'] ?? '')[0],
                            style: const TextStyle(color: Colors.pink),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _selectedCustomer!['name'] ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _selectedCustomer!['phone'] ?? '-',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  _buildBalanceChip(
                                    '卡金',
                                    currencyFormat.format(
                                      (_selectedCustomer!['balance'] as num?)
                                              ?.toDouble() ??
                                          0,
                                    ),
                                    Colors.green,
                                  ),
                                  const SizedBox(width: 6),
                                  _buildBalanceChip(
                                    '赠送',
                                    currencyFormat.format(
                                      (_selectedCustomer!['gift_balance']
                                                  as num?)
                                              ?.toDouble() ??
                                          0,
                                    ),
                                    Colors.orange,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: _clearCustomer,
                          tooltip: '清除客户',
                        ),
                      ] else ...[
                        Expanded(
                          child: Autocomplete<Map<String, dynamic>>(
                            optionsBuilder: (textEditingValue) async {
                              if (textEditingValue.text.isEmpty) {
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
                                      hintText: '输入客户姓名或手机号搜索',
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
                                    constraints: const BoxConstraints(
                                      maxHeight: 300,
                                    ),
                                    child: ListView.builder(
                                      padding: EdgeInsets.zero,
                                      shrinkWrap: true,
                                      itemCount: options.length,
                                      itemBuilder: (context, index) {
                                        final customer = options.elementAt(
                                          index,
                                        );
                                        return ListTile(
                                          leading: CircleAvatar(
                                            radius: 20,
                                            backgroundColor:
                                                Colors.pink.shade100,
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
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          subtitle: Text(
                                            '${customer['phone'] ?? ''}  |  余额: ¥${((customer['balance'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                          onTap: () => onSelected(customer),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              );
                            },
                            onSelected: _selectCustomer,
                          ),
                        ),
                      ],
                      const SizedBox(width: 16),
                      Stack(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.shopping_cart, size: 28),
                            onPressed: () {
                              final isWide =
                                  MediaQuery.of(context).size.width >= 600;
                              if (isWide) {
                                setState(() => _showCart = !_showCart);
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CartPage(
                                      cart: _cart,
                                      selectedCustomer: _selectedCustomer,
                                      technicians: _technicians,
                                      onRemove: _removeFromCart,
                                      onUpdateTechnician: _updateTechnician,
                                      onSubmitOrder: _submitOrder,
                                    ),
                                  ),
                                );
                              }
                            },
                            color: Colors.pink,
                          ),
                          if (_cart.isNotEmpty)
                            Positioned(
                              right: 4,
                              top: 4,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 18,
                                  minHeight: 18,
                                ),
                                child: Text(
                                  '${_cart.length}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(child: _buildServiceSection()),
              ],
            ),
          ),
          if (_showCart && isWide) _buildCartPanel(),
        ],
      ),
    );
  }
}
