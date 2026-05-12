import 'package:flutter/material.dart';
import '../services/data_repository.dart';
import '../utils/responsive_dialog.dart';

class ProjectScreen extends StatefulWidget {
  const ProjectScreen({super.key});

  @override
  State<ProjectScreen> createState() => _ProjectScreenState();
}

class _ProjectScreenState extends State<ProjectScreen> {
  final DataRepository _repository = DataRepository();
  List<Map<String, dynamic>> _projects = [];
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
      final projects = await _repository.getProjects(
        categoryId: _selectedCategory,
      );
      final categories = await _repository.getProjectCategories();
      setState(() {
        _projects = projects;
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

  void _showProjectDialog({Map<String, dynamic>? project}) {
    final isEdit = project != null;
    final nameController = TextEditingController(text: project?['name'] ?? '');
    final priceController = TextEditingController(
      text: project?['price']?.toString() ?? '',
    );
    final durationController = TextEditingController(
      text: project?['duration']?.toString() ?? '60',
    );
    final descriptionController = TextEditingController(
      text: project?['description'] ?? '',
    );
    int? selectedCategoryId = project?['category_id'];

    showResponsiveDialog(
      context: context,
      title: isEdit ? '编辑项目' : '新增项目',
      child: StatefulBuilder(
        builder: (context, setDialogState) => SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: '项目名称 *'),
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
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(
                    labelText: '价格 *',
                    prefixText: '¥',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: durationController,
                  decoration: const InputDecoration(labelText: '时长(分钟)'),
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
                        if (nameController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('请输入项目名称')),
                          );
                          return;
                        }
                        try {
                          final data = {
                            'name': nameController.text.trim(),
                            'category_id': selectedCategoryId,
                            'price': double.tryParse(priceController.text) ?? 0,
                            'duration':
                                int.tryParse(durationController.text) ?? 60,
                            'description': descriptionController.text.trim(),
                            'status': 1,
                          };
                          if (isEdit) {
                            await _repository.updateProject(
                              project['id'],
                              data,
                            );
                          } else {
                            await _repository.createProject(data);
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

  Future<void> _deleteProject(Map<String, dynamic> project) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除项目 "${project['name']}" 吗？'),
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
        await _repository.deleteProject(project['id']);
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
            if (_categories.isNotEmpty)
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  children: [
                    FilterChip(
                      label: const Text('全部'),
                      selected: _selectedCategory == null,
                      onSelected: (selected) {
                        setState(() => _selectedCategory = null);
                        _loadData();
                      },
                    ),
                    const SizedBox(width: 8),
                    ..._categories.map((cat) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(cat['name'] as String),
                          selected: _selectedCategory == cat['id'],
                          onSelected: (selected) {
                            setState(
                              () => _selectedCategory = cat['id'] as int,
                            );
                            _loadData();
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _projects.isEmpty
                  ? const Center(child: Text('暂无项目'))
                  : RefreshIndicator(
                      onRefresh: _loadData,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _projects.length,
                        itemBuilder: (context, index) {
                          final project = _projects[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.green.shade100,
                                child: const Icon(
                                  Icons.spa,
                                  color: Colors.green,
                                ),
                              ),
                              title: Text(project['name'] ?? ''),
                              subtitle: Text(
                                '¥${((project['price'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)} | '
                                '${project['duration'] ?? 60}分钟',
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _showProjectDialog(project: project);
                                  } else if (value == 'delete') {
                                    _deleteProject(project);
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
            onPressed: () => _showProjectDialog(),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
