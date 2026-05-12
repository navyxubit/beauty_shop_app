import 'package:flutter/material.dart';
import '../services/data_repository.dart';
import '../utils/responsive_dialog.dart';

class CustomerScreen extends StatefulWidget {
  final String? initialAction;

  const CustomerScreen({super.key, this.initialAction});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  final DataRepository _repository = DataRepository();
  List<Map<String, dynamic>> _customers = [];
  bool _isLoading = false;
  String _keyword = '';

  @override
  void initState() {
    super.initState();
    _loadCustomers();
    if (widget.initialAction == 'add') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            _showCustomerDialog();
          }
        });
      });
    }
  }

  void showAddDialog() {
    _showCustomerDialog();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadCustomers({String? keyword}) async {
    final kw = keyword ?? _keyword;
    setState(() => _isLoading = true);
    try {
      final customers = await _repository.getCustomers(
        keyword: kw.isNotEmpty ? kw : null,
      );
      setState(() {
        _customers = customers;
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

  void _showCustomerDialog({Map<String, dynamic>? customer}) {
    final isEdit = customer != null;
    final nameController = TextEditingController(text: customer?['name'] ?? '');
    final phoneController = TextEditingController(
      text: customer?['phone'] ?? '',
    );
    String gender = customer?['gender'] ?? '女';
    final remarkController = TextEditingController(
      text: customer?['remark'] ?? '',
    );

    showResponsiveDialog(
      context: context,
      title: isEdit ? '编辑客户' : '新增客户',
      child: StatefulBuilder(
        builder: (context, setDialogState) => SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: '姓名 *'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: '手机号'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('性别: '),
                    Radio<String>(
                      value: '女',
                      groupValue: gender,
                      onChanged: (v) => setDialogState(() => gender = v!),
                    ),
                    const Text('女'),
                    Radio<String>(
                      value: '男',
                      groupValue: gender,
                      onChanged: (v) => setDialogState(() => gender = v!),
                    ),
                    const Text('男'),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: remarkController,
                  decoration: const InputDecoration(labelText: '备注'),
                  maxLines: 2,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('取消'),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: () async {
                        if (nameController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('请输入姓名')),
                          );
                          return;
                        }
                        try {
                          final data = {
                            'name': nameController.text.trim(),
                            'phone': phoneController.text.trim(),
                            'gender': gender,
                            'remark': remarkController.text.trim(),
                          };
                          if (isEdit) {
                            await _repository.updateCustomer(
                              customer['id'],
                              data,
                            );
                          } else {
                            await _repository.createCustomer(data);
                          }
                          if (context.mounted) {
                            Navigator.pop(context);
                            _loadCustomers();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(isEdit ? '修改成功' : '添加成功')),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(SnackBar(content: Text('操作失败: $e')));
                          }
                        }
                      },
                      child: Text(isEdit ? '保存' : '添加'),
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

  Future<void> _deleteCustomer(Map<String, dynamic> customer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除客户 "${customer['name']}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _repository.deleteCustomer(customer['id']);
        _loadCustomers();
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('删除成功')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('删除失败: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Autocomplete<Map<String, dynamic>>(
                initialValue: _keyword.isNotEmpty
                    ? TextEditingValue(text: _keyword)
                    : null,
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
                          hintText: '搜索姓名或手机号',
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
                  _keyword = customer['name'] as String? ?? '';
                  _loadCustomers(keyword: _keyword);
                },
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _customers.isEmpty
                  ? const Center(child: Text('暂无数据'))
                  : RefreshIndicator(
                      onRefresh: _loadCustomers,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(
                          left: 16,
                          right: 16,
                          bottom: 80,
                        ),
                        itemCount: _customers.length,
                        itemBuilder: (context, index) {
                          final customer = _customers[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.pink.shade100,
                                child: Text(
                                  (customer['name'] as String? ?? '').substring(
                                    0,
                                    1,
                                  ),
                                  style: const TextStyle(color: Colors.pink),
                                ),
                              ),
                              title: Text(customer['name'] ?? ''),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('手机: ${customer['phone'] ?? '-'}'),
                                  Text(
                                    '卡金: ¥${((customer['balance'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)} | '
                                    '赠送: ¥${((customer['gift_balance'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              isThreeLine: true,
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _showCustomerDialog(customer: customer);
                                  } else if (value == 'delete') {
                                    _deleteCustomer(customer);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Text('编辑'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Text(
                                      '删除',
                                      style: TextStyle(color: Colors.red),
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
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            onPressed: () => _showCustomerDialog(),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
