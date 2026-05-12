import 'package:flutter/material.dart';
import '../services/data_repository.dart';
import '../utils/responsive_dialog.dart';

class VipLevelScreen extends StatefulWidget {
  const VipLevelScreen({super.key});

  @override
  State<VipLevelScreen> createState() => _VipLevelScreenState();
}

class _VipLevelScreenState extends State<VipLevelScreen> {
  final DataRepository _repository = DataRepository();
  List<Map<String, dynamic>> _vipLevels = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVipLevels();
  }

  Future<void> _loadVipLevels() async {
    setState(() => _isLoading = true);
    try {
      final vipLevels = await _repository.getVipLevels();
      if (mounted) {
        setState(() {
          _vipLevels = vipLevels;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载会员等级失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showVipLevelDialog([Map<String, dynamic>? vipLevel]) {
    final isEditing = vipLevel != null;
    final nameController = TextEditingController(text: vipLevel?['name'] ?? '');
    final discountController = TextEditingController(
      text: vipLevel?['discount']?.toString() ?? '1.0',
    );
    final minPointsController = TextEditingController(
      text: vipLevel?['min_points']?.toString() ?? '0',
    );
    final descriptionController = TextEditingController(
      text: vipLevel?['description'] ?? '',
    );

    showResponsiveDialog(
      context: context,
      title: isEditing ? '编辑会员等级' : '新增会员等级',
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: '等级名称'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: discountController,
                decoration: const InputDecoration(
                  labelText: '折扣率',
                  hintText: '例如: 0.9 表示9折',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: minPointsController,
                decoration: const InputDecoration(
                  labelText: '最低积分',
                  hintText: '达到此积分自动升级',
                ),
                keyboardType: TextInputType.number,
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
                      final name = nameController.text.trim();
                      final discount = double.tryParse(discountController.text) ?? 1.0;
                      final minPoints = int.tryParse(minPointsController.text) ?? 0;
                      final description = descriptionController.text.trim();

                      if (name.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('请输入等级名称')),
                        );
                        return;
                      }

                      try {
                        if (isEditing) {
                          await _repository.updateVipLevel(vipLevel['id'], {
                            'name': name,
                            'discount': discount,
                            'min_points': minPoints,
                            'description': description,
                          });
                        } else {
                          await _repository.createVipLevel({
                            'name': name,
                            'discount': discount,
                            'min_points': minPoints,
                            'description': description,
                          });
                        }
                        if (context.mounted) {
                          Navigator.pop(context);
                          _loadVipLevels();
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('操作失败: $e')),
                          );
                        }
                      }
                    },
                    child: Text(isEditing ? '保存' : '创建'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteVipLevel(Map<String, dynamic> vipLevel) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除会员等级 "${vipLevel['name']}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _repository.deleteVipLevel(vipLevel['id']);
        if (mounted) {
          _loadVipLevels();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('删除成功')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('删除失败: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _vipLevels.isEmpty
                ? const Center(child: Text('暂无会员等级'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _vipLevels.length,
                    itemBuilder: (context, index) {
                      final vipLevel = _vipLevels[index];
                      final name = vipLevel['name'] ?? '';
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.amber,
                            child: Text(
                              name.isNotEmpty ? name.substring(0, 1) : '?',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '折扣: ${((vipLevel['discount'] ?? 1.0) * 10).toStringAsFixed(1)}折',
                              ),
                              Text(
                                '最低积分: ${vipLevel['min_points'] ?? 0}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              if (vipLevel['description'] != null &&
                                  vipLevel['description'].toString().isNotEmpty)
                                Text(
                                  vipLevel['description'].toString(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _showVipLevelDialog(vipLevel),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteVipLevel(vipLevel),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            onPressed: () => _showVipLevelDialog(),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
