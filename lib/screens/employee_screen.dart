import 'package:flutter/material.dart';
import '../services/data_repository.dart';
import '../utils/responsive_dialog.dart';

class EmployeeScreen extends StatefulWidget {
  const EmployeeScreen({super.key});

  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  final DataRepository _repository = DataRepository();
  List<Map<String, dynamic>> _employees = [];
  List<Map<String, dynamic>> _roles = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final employees = await _repository.getEmployees();
      final roles = await _repository.getRoles();
      setState(() {
        _employees = employees;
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

  String _getRoleName(int? roleId) {
    if (roleId == null) return '-';
    final role = _roles.where((r) => r['id'] == roleId).firstOrNull;
    return role?['role_name'] ?? '-';
  }

  void _showEmployeeDialog({Map<String, dynamic>? employee}) {
    final isEdit = employee != null;
    final empNoController = TextEditingController(
      text: employee?['emp_no'] ?? '',
    );
    final empNameController = TextEditingController(
      text: employee?['emp_name'] ?? '',
    );
    final phoneController = TextEditingController(
      text: employee?['phone'] ?? '',
    );
    int? selectedRoleId = employee?['role_id'];

    showResponsiveDialog(
      context: context,
      title: isEdit ? '编辑员工' : '新增员工',
      child: StatefulBuilder(
        builder: (context, setDialogState) => SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: empNoController,
                  decoration: const InputDecoration(labelText: '员工编号 *'),
                  enabled: !isEdit,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: empNameController,
                  decoration: const InputDecoration(labelText: '姓名 *'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: '手机号'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: selectedRoleId,
                  decoration: const InputDecoration(labelText: '角色'),
                  items: _roles.map((role) {
                    return DropdownMenuItem(
                      value: role['id'] as int,
                      child: Text(role['role_name'] as String),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() => selectedRoleId = value);
                  },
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
                        if (empNoController.text.trim().isEmpty ||
                            empNameController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('请填写必填项')),
                          );
                          return;
                        }
                        try {
                          final data = {
                            'emp_no': empNoController.text.trim(),
                            'emp_name': empNameController.text.trim(),
                            'phone': phoneController.text.trim(),
                            'role_id': selectedRoleId,
                            'status': 1,
                          };
                          if (isEdit) {
                            await _repository.updateEmployee(
                              employee['id'],
                              data,
                            );
                          } else {
                            await _repository.createEmployee(data);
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

  Future<void> _deleteEmployee(Map<String, dynamic> employee) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除员工 "${employee['emp_name']}" 吗？'),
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
        await _repository.deleteEmployee(employee['id']);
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
        _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _employees.isEmpty
            ? const Center(child: Text('暂无员工'))
            : RefreshIndicator(
                onRefresh: _loadData,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _employees.length,
                  itemBuilder: (context, index) {
                    final employee = _employees[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Text(
                            (employee['emp_name'] as String? ?? '').substring(
                              0,
                              1,
                            ),
                            style: const TextStyle(color: Colors.blue),
                          ),
                        ),
                        title: Text(employee['emp_name'] ?? ''),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('工号: ${employee['emp_no']}'),
                            Text('角色: ${_getRoleName(employee['role_id'])}'),
                          ],
                        ),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showEmployeeDialog(employee: employee);
                            } else if (value == 'delete') {
                              _deleteEmployee(employee);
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
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            onPressed: () => _showEmployeeDialog(),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
