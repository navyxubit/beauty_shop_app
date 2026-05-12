import 'package:flutter/material.dart';
import '../services/data_repository.dart';
import '../utils/responsive_dialog.dart';

class MaterialScreen extends StatefulWidget {
  const MaterialScreen({super.key});

  @override
  State<MaterialScreen> createState() => _MaterialScreenState();
}

class _MaterialScreenState extends State<MaterialScreen> {
  final _repository = DataRepository();
  List<Map<String, dynamic>> _materials = [];
  bool _isLoading = false;
  bool _showWarningOnly = false;

  @override
  void initState() {
    super.initState();
    _loadMaterials();
  }

  Future<void> _loadMaterials() async {
    setState(() => _isLoading = true);
    try {
      final result = await _repository.getMaterials(
        warningOnly: _showWarningOnly,
      );
      setState(() {
        _materials = result;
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

  bool _isWarning(Map<String, dynamic> material) {
    final availableQty = (material['available_qty'] as num?)?.toDouble() ?? 0;
    final warningQty = (material['warning_qty'] as num?)?.toDouble() ?? 0;
    return availableQty <= warningQty;
  }

  void _showAddDialog() => _showMaterialDialog();
  void _showEditDialog(Map<String, dynamic> material) =>
      _showMaterialDialog(material: material);

  void _showMaterialDialog({Map<String, dynamic>? material}) {
    final isEdit = material != null;
    final codeController = TextEditingController(
      text: material?['material_code'] ?? '',
    );
    final nameController = TextEditingController(
      text: material?['material_name'] ?? '',
    );
    final specController = TextEditingController(
      text: material?['specification'] ?? '',
    );
    final unitController = TextEditingController(text: material?['unit'] ?? '');
    final qtyController = TextEditingController(
      text: material?['available_qty']?.toString() ?? '',
    );
    final warningController = TextEditingController(
      text: material?['warning_qty']?.toString() ?? '',
    );
    final purchaseController = TextEditingController(
      text: material?['purchase_price']?.toStringAsFixed(2) ?? '',
    );
    final retailController = TextEditingController(
      text: material?['retail_price']?.toStringAsFixed(2) ?? '',
    );
    final supplierController = TextEditingController(
      text: material?['supplier'] ?? '',
    );
    final remarkController = TextEditingController(
      text: material?['remark'] ?? '',
    );

    showResponsiveDialog(
      context: context,
      title: isEdit ? '编辑物料' : '新增物料',
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeController,
                decoration: const InputDecoration(labelText: '物料编码'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: '物料名称 *'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: specController,
                decoration: const InputDecoration(labelText: '规格'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: unitController,
                      decoration: const InputDecoration(labelText: '单位'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: qtyController,
                      decoration: const InputDecoration(labelText: '库存数量'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: warningController,
                decoration: const InputDecoration(labelText: '预警数量'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: purchaseController,
                      decoration: const InputDecoration(labelText: '采购价'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: retailController,
                      decoration: const InputDecoration(labelText: '零售价'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: supplierController,
                decoration: const InputDecoration(labelText: '供应商'),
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
                          const SnackBar(content: Text('请输入物料名称')),
                        );
                        return;
                      }
                      try {
                        final data = {
                          'material_code': codeController.text.trim(),
                          'material_name': nameController.text.trim(),
                          'specification': specController.text.trim(),
                          'unit': unitController.text.trim(),
                          'available_qty':
                              double.tryParse(qtyController.text) ?? 0,
                          'warning_qty':
                              double.tryParse(warningController.text) ?? 0,
                          'purchase_price':
                              double.tryParse(purchaseController.text) ?? 0,
                          'retail_price':
                              double.tryParse(retailController.text) ?? 0,
                          'supplier': supplierController.text.trim(),
                          'remark': remarkController.text.trim(),
                        };
                        if (isEdit) {
                          await _repository.updateMaterial(
                            material!['id'] as int,
                            data,
                          );
                        } else {
                          await _repository.createMaterial(data);
                        }
                        if (context.mounted) {
                          Navigator.pop(context);
                          _loadMaterials();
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('仅显示预警'),
                    selected: _showWarningOnly,
                    onSelected: (value) {
                      setState(() => _showWarningOnly = value);
                      _loadMaterials();
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _materials.isEmpty
                  ? Center(child: Text(_showWarningOnly ? '暂无预警物料' : '暂无数据'))
                  : RefreshIndicator(
                      onRefresh: _loadMaterials,
                      child: ListView.builder(
                        itemCount: _materials.length,
                        itemBuilder: (context, index) {
                          final material = _materials[index];
                          final isWarning = _isWarning(material);
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isWarning
                                    ? Colors.red.shade100
                                    : Colors.green.shade100,
                                child: Icon(
                                  isWarning ? Icons.warning : Icons.inventory_2,
                                  color: isWarning ? Colors.red : Colors.green,
                                ),
                              ),
                              title: Text(material['material_name'] ?? ''),
                              subtitle: Text(
                                '${material['specification'] ?? ''} | 库存: ${material['available_qty'] ?? 0} ${material['unit'] ?? ''}',
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit')
                                    _showEditDialog(material);
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Text('编辑'),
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
            onPressed: _showAddDialog,
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
