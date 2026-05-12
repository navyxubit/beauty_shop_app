import 'package:flutter/material.dart';
import '../services/data_repository.dart';
import '../utils/responsive_dialog.dart';

class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  final DataRepository _repository = DataRepository();
  List<Map<String, dynamic>> _roles = [];
  bool _isLoading = false;

  static const List<String> allPermissions = [
    'dashboard:view',
    'customer:view',
    'customer:add',
    'customer:edit',
    'customer:delete',
    'employee:view',
    'employee:add',
    'employee:edit',
    'employee:delete',
    'role:view',
    'role:add',
    'role:edit',
    'role:delete',
    'project:view',
    'project:add',
    'project:edit',
    'project:delete',
    'package:view',
    'package:add',
    'package:edit',
    'package:delete',
    'material:view',
    'material:add',
    'material:edit',
    'material:delete',
    'order:view',
    'order:add',
    'order:edit',
    'order:delete',
    'order:settle',
    'recharge:view',
    'recharge:add',
    'vip:view',
    'vip:add',
    'vip:edit',
    'vip:delete',
    'settings:view',
    'settings:edit',
    'backup:view',
    'backup:add',
    'backup:restore',
    'backup:delete',
    'log:view',
  ];

  List<Widget> _buildPermissionChips(dynamic permissions) {
    if (permissions == null) return [];

    List<dynamic> permList = [];
    if (permissions is String) {
      try {
        permList = (permissions as String)
            .replaceAll('[', '')
            .replaceAll(']', '')
            .replaceAll('"', '')
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      } catch (_) {
        return [];
      }
    } else if (permissions is List) {
      permList = permissions;
    } else {
      return [];
    }

    return permList.map((p) {
      String label = p.toString();
      if (label.contains(':')) {
        label = label.split(':').last;
      }
      return Chip(label: Text(label, style: const TextStyle(fontSize: 12)));
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  Future<void> _loadRoles() async {
    setState(() => _isLoading = true);
    try {
      final roles = await _repository.getRoles();
      setState(() {
        _roles = roles;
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

  void _showAddDialog() => _showRoleDialog();
  void _showEditDialog(Map<String, dynamic> role) =>
      _showRoleDialog(role: role);

  void _showRoleDialog({Map<String, dynamic>? role}) {
    final isEdit = role != null;
    final codeController = TextEditingController(
      text: role?['role_code'] ?? '',
    );
    final nameController = TextEditingController(
      text: role?['role_name'] ?? '',
    );
    final descController = TextEditingController(
      text: role?['description'] ?? '',
    );
    List<String> selectedPermissions = List<String>.from(
      role?['permissions'] ?? [],
    );

    showResponsiveDialog(
      context: context,
      title: isEdit ? '编辑角色' : '新增角色',
      height: 500,
      child: StatefulBuilder(
        builder: (context, setDialogState) => SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: codeController,
                  decoration: const InputDecoration(labelText: '角色编码 *'),
                  enabled: !isEdit,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: '角色名称 *'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: '描述'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                const Text(
                  '权限配置',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: allPermissions.map((perm) {
                    final isSelected = selectedPermissions.contains(perm);
                    return FilterChip(
                      label: Text(perm.split(':').last),
                      selected: isSelected,
                      onSelected: (selected) {
                        setDialogState(() {
                          if (selected) {
                            selectedPermissions.add(perm);
                          } else {
                            selectedPermissions.remove(perm);
                          }
                        });
                      },
                    );
                  }).toList(),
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
                        if (codeController.text.trim().isEmpty ||
                            nameController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('请填写必填项')),
                          );
                          return;
                        }
                        try {
                          final data = {
                            'role_code': codeController.text.trim(),
                            'role_name': nameController.text.trim(),
                            'description': descController.text.trim(),
                            'permissions': selectedPermissions,
                            'status': 1,
                          };
                          if (isEdit) {
                            await _repository.updateRole(
                              role!['id'] as int,
                              data,
                            );
                          } else {
                            await _repository.createRole(data);
                          }
                          if (context.mounted) {
                            Navigator.pop(context);
                            _loadRoles();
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

  Future<void> _deleteRole(Map<String, dynamic> role) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除角色 "${role['role_name']}" 吗？'),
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
        await _repository.deleteRole(role['id']);
        _loadRoles();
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
        _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _roles.isEmpty
            ? const Center(child: Text('暂无角色数据'))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _roles.length,
                itemBuilder: (context, index) {
                  final role = _roles[index];
                  return Card(
                    child: ExpansionTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade100,
                        child: const Icon(
                          Icons.admin_panel_settings,
                          color: Colors.blue,
                        ),
                      ),
                      title: Text(role['role_name'] ?? ''),
                      subtitle: Text(
                        role['description'] ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _buildPermissionChips(
                                  role['permissions'],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    icon: const Icon(Icons.edit),
                                    label: const Text('编辑'),
                                    onPressed: () => _showEditDialog(role),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton.icon(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    label: const Text(
                                      '删除',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                    onPressed: () => _deleteRole(role),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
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
