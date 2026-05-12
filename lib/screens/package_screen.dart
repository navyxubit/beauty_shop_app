import 'package:flutter/material.dart';
import '../services/data_repository.dart';
import '../utils/responsive_dialog.dart';

class PackageScreen extends StatefulWidget {
  const PackageScreen({super.key});

  @override
  State<PackageScreen> createState() => _PackageScreenState();
}

class _PackageScreenState extends State<PackageScreen> {
  final DataRepository _repository = DataRepository();
  List<Map<String, dynamic>> _packages = [];
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = false;
  int? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final packages = await _repository.getPackages(
        categoryId: _selectedCategory,
      );
      final categories = await _repository.getPackageCategories();
      setState(() {
        _packages = packages;
        _categories = categories;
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

  void _showPackageDialog({Map<String, dynamic>? package}) {
    final isEdit = package != null;
    final nameController = TextEditingController(text: package?['name'] ?? '');
    final priceController = TextEditingController(
      text: package?['price']?.toString() ?? '',
    );
    final originalPriceController = TextEditingController(
      text: package?['original_price']?.toString() ?? '',
    );
    final timesController = TextEditingController(
      text: package?['times']?.toString() ?? '',
    );
    final validDaysController = TextEditingController(
      text: package?['valid_days']?.toString() ?? '30',
    );
    final descriptionController = TextEditingController(
      text: package?['description'] ?? '',
    );
    String type = package?['type'] ?? 'times';
    int? selectedCategoryId = package?['category_id'];

    showResponsiveDialog(
      context: context,
      title: isEdit ? '编辑套餐' : '新增套餐',
      child: StatefulBuilder(
        builder: (context, setDialogState) => SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: '套餐名称 *'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: selectedCategoryId,
                  decoration: const InputDecoration(labelText: '分类'),
                  items: _categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat['id'] as int,
                      child: Text(cat['name'] as String),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() => selectedCategoryId = value);
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceController,
                        decoration: const InputDecoration(
                          labelText: '售价 *',
                          prefixText: '¥',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: originalPriceController,
                        decoration: const InputDecoration(
                          labelText: '原价',
                          prefixText: '¥',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: timesController,
                        decoration: const InputDecoration(labelText: '次数'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: validDaysController,
                        decoration: const InputDecoration(labelText: '有效期(天)'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: '描述'),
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
                            const SnackBar(content: Text('请输入套餐名称')),
                          );
                          return;
                        }
                        try {
                          final data = {
                            'name': nameController.text.trim(),
                            'category_id': selectedCategoryId,
                            'type': type,
                            'price': double.tryParse(priceController.text) ?? 0,
                            'original_price':
                                double.tryParse(originalPriceController.text) ??
                                0,
                            'times': int.tryParse(timesController.text) ?? 0,
                            'valid_days':
                                int.tryParse(validDaysController.text) ?? 30,
                            'description': descriptionController.text.trim(),
                            'status': 1,
                          };
                          if (isEdit) {
                            await _repository.updatePackage(
                              package['id'],
                              data,
                            );
                          } else {
                            await _repository.createPackage(data);
                          }
                          if (context.mounted) {
                            Navigator.pop(context);
                            _loadData();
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

  Future<void> _deletePackage(Map<String, dynamic> package) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除套餐 "${package['name']}" 吗？'),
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
        await _repository.deletePackage(package['id']);
        _loadData();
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
              child: DropdownButtonFormField<int>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: '筛选分类',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(value: null, child: Text('全部')),
                  ..._categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat['id'] as int,
                      child: Text(cat['name'] as String),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() => _selectedCategory = value);
                  _loadData();
                },
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _packages.isEmpty
                  ? const Center(child: Text('暂无数据'))
                  : RefreshIndicator(
                      onRefresh: _loadData,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _packages.length,
                        itemBuilder: (context, index) {
                          final package = _packages[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.pink.shade100,
                                child: const Icon(
                                  Icons.card_giftcard,
                                  color: Colors.pink,
                                ),
                              ),
                              title: Text(package['name'] ?? ''),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('¥${package['price'] ?? 0}'),
                                  Text(
                                    '原价: ¥${package['original_price'] ?? 0} | 次数: ${package['times'] ?? 0}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              isThreeLine: true,
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _showPackageDialog(package: package);
                                  } else if (value == 'delete') {
                                    _deletePackage(package);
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
            onPressed: () => _showPackageDialog(),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
