import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/data_repository.dart';

class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  final DataRepository _repository = DataRepository();
  List<Map<String, dynamic>> _logs = [];
  bool _isLoading = true;
  int _currentPage = 1;
  int _totalPages = 1;
  String? _selectedAction;
  DateTimeRange? _dateRange;

  final List<String> _actionTypes = [
    '全部',
    '登录',
    '登出',
    '创建',
    '更新',
    '删除',
    '查询',
  ];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() => _isLoading = true);
    try {
      final result = await _repository.getLogs(
        page: _currentPage,
        pageSize: 20,
        action: _selectedAction != '全部' ? _selectedAction : null,
        startDate: _dateRange != null
            ? DateFormat('yyyy-MM-dd').format(_dateRange!.start)
            : null,
        endDate: _dateRange != null
            ? DateFormat('yyyy-MM-dd').format(_dateRange!.end)
            : null,
      );
      setState(() {
        _logs = (result['list'] as List? ?? [])
            .map((json) => Map<String, dynamic>.from(json))
            .toList();
        _totalPages = result['totalPages'] as int? ?? 1;
      });
    } catch (e) {
      setState(() {
        _logs = _generateMockLogs();
        _totalPages = 1;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> _generateMockLogs() {
    final now = DateTime.now();
    final mockData = [
      {
        'id': 1,
        'action': '登录',
        'module': '系统',
        'description': '用户 admin 登录系统',
        'operator': 'admin',
        'ip': '192.168.1.100',
        'created_at': now.subtract(const Duration(hours: 1)).toIso8601String(),
      },
      {
        'id': 2,
        'action': '创建',
        'module': '订单',
        'description': '创建新订单 #10001',
        'operator': 'admin',
        'ip': '192.168.1.100',
        'created_at': now.subtract(const Duration(hours: 2)).toIso8601String(),
      },
      {
        'id': 3,
        'action': '更新',
        'module': '客户',
        'description': '更新客户信息',
        'operator': 'admin',
        'ip': '192.168.1.100',
        'created_at': now.subtract(const Duration(hours: 3)).toIso8601String(),
      },
      {
        'id': 4,
        'action': '删除',
        'module': '员工',
        'description': '删除员工账户',
        'operator': 'admin',
        'ip': '192.168.1.100',
        'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
      },
      {
        'id': 5,
        'action': '创建',
        'module': '项目',
        'description': '新增美容项目',
        'operator': 'admin',
        'ip': '192.168.1.100',
        'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
      },
      {
        'id': 6,
        'action': '查询',
        'module': '订单',
        'description': '查询订单列表',
        'operator': 'admin',
        'ip': '192.168.1.100',
        'created_at': now.subtract(const Duration(days: 2)).toIso8601String(),
      },
      {
        'id': 7,
        'action': '登出',
        'module': '系统',
        'description': '用户 admin 退出系统',
        'operator': 'admin',
        'ip': '192.168.1.100',
        'created_at': now.subtract(const Duration(days: 2)).toIso8601String(),
      },
    ];

    return mockData.map((json) => Map<String, dynamic>.from(json)).toList();
  }

  Color _getActionColor(String action) {
    switch (action) {
      case '登录':
      case '登出':
        return Colors.blue;
      case '创建':
        return Colors.green;
      case '更新':
        return Colors.orange;
      case '删除':
        return Colors.red;
      case '查询':
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case '登录':
        return Icons.login;
      case '登出':
        return Icons.logout;
      case '创建':
        return Icons.add_circle;
      case '更新':
        return Icons.edit;
      case '删除':
        return Icons.delete;
      case '查询':
        return Icons.search;
      default:
        return Icons.info;
    }
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '筛选条件',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '操作类型',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _actionTypes.map((action) {
                final isSelected = _selectedAction == action ||
                    (_selectedAction == null && action == '全部');
                return FilterChip(
                  label: Text(action),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedAction = action == '全部' ? null : action;
                    });
                    Navigator.pop(context);
                    _loadLogs();
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      Navigator.pop(context);
                      final range = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime.now().subtract(const Duration(days: 365)),
                        lastDate: DateTime.now(),
                        initialDateRange: _dateRange,
                      );
                      if (range != null) {
                        setState(() => _dateRange = range);
                        _loadLogs();
                      }
                    },
                    icon: const Icon(Icons.date_range),
                    label: Text(
                      _dateRange != null
                          ? '${DateFormat('MM/dd').format(_dateRange!.start)} - ${DateFormat('MM/dd').format(_dateRange!.end)}'
                          : '选择日期范围',
                    ),
                  ),
                ),
                if (_dateRange != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      setState(() => _dateRange = null);
                      Navigator.pop(context);
                      _loadLogs();
                    },
                    icon: const Icon(Icons.clear),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('完成筛选'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogDetail(Map<String, dynamic> log) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              _getActionIcon(log['action'] ?? ''),
              color: _getActionColor(log['action'] ?? ''),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(log['action'] ?? '')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('模块', log['module'] ?? ''),
            _buildDetailRow('操作者', log['operator'] ?? ''),
            _buildDetailRow('IP地址', log['ip'] ?? ''),
            _buildDetailRow('时间', _formatDateTime(log['created_at'])),
            const SizedBox(height: 8),
            const Text(
              '详情',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(log['description'] ?? ''),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _formatDateTime(dynamic dateStr) {
    if (dateStr == null) return '-';
    try {
      final date = DateTime.parse(dateStr.toString());
      return DateFormat('yyyy-MM-dd HH:mm:ss').format(date);
    } catch (e) {
      return dateStr.toString();
    }
  }

  String _formatRelativeTime(dynamic dateStr) {
    if (dateStr == null) return '-';
    try {
      final date = DateTime.parse(dateStr.toString());
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inMinutes < 1) {
        return '刚刚';
      } else if (diff.inMinutes < 60) {
        return '${diff.inMinutes}分钟前';
      } else if (diff.inHours < 24) {
        return '${diff.inHours}小时前';
      } else if (diff.inDays < 7) {
        return '${diff.inDays}天前';
      } else {
        return DateFormat('MM-dd').format(date);
      }
    } catch (e) {
      return dateStr.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_selectedAction != null || _dateRange != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.filter_alt, size: 16, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: [
                      if (_selectedAction != null)
                        Chip(
                          label: Text(_selectedAction!),
                          deleteIcon: const Icon(Icons.close, size: 16),
                          onDeleted: () {
                            setState(() => _selectedAction = null);
                            _loadLogs();
                          },
                        ),
                      if (_dateRange != null)
                        Chip(
                          label: Text(
                            '${DateFormat('MM/dd').format(_dateRange!.start)} - ${DateFormat('MM/dd').format(_dateRange!.end)}',
                          ),
                          deleteIcon: const Icon(Icons.close, size: 16),
                          onDeleted: () {
                            setState(() => _dateRange = null);
                            _loadLogs();
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _logs.isEmpty
                  ? const Center(child: Text('暂无日志记录'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _logs.length,
                      itemBuilder: (context, index) {
                        final log = _logs[index];
                        return Card(
                          child: InkWell(
                            onTap: () => _showLogDetail(log),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: _getActionColor(log['action'] ?? '')
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      _getActionIcon(log['action'] ?? ''),
                                      color: _getActionColor(log['action'] ?? ''),
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: _getActionColor(log['action'] ?? '')
                                                    .withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                log['action'] ?? '',
                                                style: TextStyle(
                                                  color: _getActionColor(
                                                      log['action'] ?? ''),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              log['module'] ?? '',
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          log['description'] ?? '',
                                          style: const TextStyle(
                                            fontSize: 14,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.person_outline,
                                              size: 14,
                                              color: Colors.grey[500],
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              log['operator'] ?? '',
                                              style: TextStyle(
                                                color: Colors.grey[500],
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Icon(
                                              Icons.access_time,
                                              size: 14,
                                              color: Colors.grey[500],
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              _formatRelativeTime(log['created_at']),
                                              style: TextStyle(
                                                color: Colors.grey[500],
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
        ),
        if (_totalPages > 1)
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _currentPage > 1
                      ? () {
                          setState(() => _currentPage--);
                          _loadLogs();
                        }
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  '第 $_currentPage / $_totalPages 页',
                  style: const TextStyle(fontSize: 14),
                ),
                IconButton(
                  onPressed: _currentPage < _totalPages
                      ? () {
                          setState(() => _currentPage++);
                          _loadLogs();
                        }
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
