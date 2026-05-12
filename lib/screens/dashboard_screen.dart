import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/data_repository.dart';

class DashboardScreen extends StatefulWidget {
  final void Function(String action)? onCustomerAction;
  final void Function(int status)? onOrderStatus;
  final void Function(int screenIndex)? onNavigateTo;

  const DashboardScreen({
    super.key,
    this.onCustomerAction,
    this.onOrderStatus,
    this.onNavigateTo,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DataRepository _repository = DataRepository();
  Map<String, dynamic> _stats = {};
  List<Map<String, dynamic>> _trendData = [];
  bool _isLoading = true;
  String _selectedPeriod = 'week';
  final currencyFormat = NumberFormat.currency(symbol: '¥');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> refresh() async {
    await _loadData();
  }

  String _getPeriodLabel(String period) {
    switch (period) {
      case 'week':
        return '7日';
      case 'month':
        return '1个月';
      case 'halfYear':
        return '半年';
      case 'year':
        return '1年';
      default:
        return '7日';
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final stats = await _repository.getStats();
      final trendData = await _getTrendData();
      setState(() {
        _stats = stats;
        _trendData = trendData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<List<Map<String, dynamic>>> _getTrendData() async {
    final now = DateTime.now();
    DateTime startDate;
    switch (_selectedPeriod) {
      case 'week':
        startDate = now.subtract(const Duration(days: 7));
        break;
      case 'month':
        startDate = DateTime(now.year, now.month - 1, now.day);
        break;
      case 'halfYear':
        startDate = DateTime(now.year, now.month - 6, now.day);
        break;
      case 'year':
        startDate = DateTime(now.year - 1, now.month, now.day);
        break;
      default:
        startDate = now.subtract(const Duration(days: 7));
    }
    return await _repository.getTrendData(startDate: startDate, endDate: now);
  }

  Future<void> _changePeriod(String period) async {
    setState(() {
      _selectedPeriod = period;
      _isLoading = true;
    });
    final trendData = await _getTrendData();
    setState(() {
      _trendData = trendData;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadData,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 800;
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWelcomeCard(),
                      const SizedBox(height: 20),
                      _buildQuickActions(isWide: isWide),
                      const SizedBox(height: 24),
                      _buildTodayStats(isWide: isWide),
                      const SizedBox(height: 24),
                      _buildTotalStats(isWide: isWide),
                      const SizedBox(height: 24),
                      _buildTrendSection(),
                    ],
                  ),
                );
              },
            ),
          );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF69B4), Color(0xFFFFB6C1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white24,
            child: Icon(Icons.person, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '欢迎回来！',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                  ),
                ),
                const Text(
                  '管理员',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  DateFormat('yyyy年MM月dd日 EEEE').format(DateTime.now()),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions({required bool isWide}) {
    final actions = [
      _QuickActionItem(
        '开单',
        Icons.point_of_sale,
        Colors.pink,
        () => widget.onNavigateTo?.call(2),
      ),
      _QuickActionItem(
        '充值',
        Icons.account_balance_wallet,
        Colors.blue,
        () => widget.onNavigateTo?.call(3),
      ),
      _QuickActionItem(
        '新增客户',
        Icons.person_add,
        Colors.green,
        () => widget.onCustomerAction?.call('add'),
      ),
      _QuickActionItem(
        '完成订单',
        Icons.check_circle,
        Colors.orange,
        () => widget.onOrderStatus?.call(1),
      ),
    ];

    final crossAxisCount = isWide ? 4 : 4;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '快捷操作',
          style: TextStyle(
            fontSize: isWide ? 20 : 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: isWide ? 16 : 10,
            crossAxisSpacing: isWide ? 16 : 10,
            childAspectRatio: isWide ? 1.4 : 1.0,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return _buildQuickActionButton(
              action.label,
              action.icon,
              action.color,
              action.onTap,
            );
          },
        ),
      ],
    );
  }

  Widget _buildQuickActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth >= 800;
    final iconSize = isWide ? 32.0 : 22.0;
    final fontSize = isWide ? 16.0 : 12.0;
    final padding = isWide ? const EdgeInsets.all(16) : const EdgeInsets.all(8);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        padding: padding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: iconSize),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: fontSize,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayStats({required bool isWide}) {
    final stats = [
      _StatItem(
        '今日收入',
        currencyFormat.format(
          (_stats['todayRevenue'] as num?)?.toDouble() ?? 0,
        ),
        Icons.monetization_on,
        Colors.green,
      ),
      _StatItem(
        '今日订单',
        '${_stats['todayOrders'] ?? 0} 单',
        Icons.receipt_long,
        Colors.blue,
      ),
      _StatItem(
        '今日充值',
        currencyFormat.format(
          (_stats['todayRecharge'] as num?)?.toDouble() ?? 0,
        ),
        Icons.account_balance_wallet,
        Colors.purple,
      ),
      _StatItem(
        '今日客次',
        '${_stats['todayCustomerCount'] ?? 0} 人',
        Icons.people,
        Colors.orange,
      ),
    ];

    final crossAxisCount = isWide ? 4 : 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '今日概览',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: isWide ? 1.5 : 1.3,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            final stat = stats[index];
            return _buildStatCard(
              stat.title,
              stat.value,
              stat.icon,
              stat.color,
            );
          },
        ),
      ],
    );
  }

  Widget _buildTotalStats({required bool isWide}) {
    final stats = [
      _StatItem(
        '总收入',
        currencyFormat.format(
          (_stats['totalRevenue'] as num?)?.toDouble() ?? 0,
        ),
        Icons.monetization_on,
        Colors.green,
      ),
      _StatItem(
        '总订单',
        '${_stats['totalOrders'] ?? 0} 单',
        Icons.receipt_long,
        Colors.blue,
      ),
      _StatItem(
        '总充值',
        currencyFormat.format(
          (_stats['totalRecharge'] as num?)?.toDouble() ?? 0,
        ),
        Icons.account_balance_wallet,
        Colors.purple,
      ),
      _StatItem(
        '总客户',
        '${_stats['totalCustomerCount'] ?? 0} 人',
        Icons.people,
        Colors.orange,
      ),
    ];

    final crossAxisCount = isWide ? 4 : 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '累计统计',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: isWide ? 1.5 : 1.3,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            final stat = stats[index];
            return _buildStatCard(
              stat.title,
              stat.value,
              stat.icon,
              stat.color,
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, color: color, size: 18),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTrendSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '趋势统计',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            PopupMenuButton<String>(
              initialValue: _selectedPeriod,
              onSelected: _changePeriod,
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'week', child: Text('7日')),
                const PopupMenuItem(value: 'month', child: Text('1个月')),
                const PopupMenuItem(value: 'halfYear', child: Text('半年')),
                const PopupMenuItem(value: 'year', child: Text('1年')),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_getPeriodLabel(_selectedPeriod)),
                  const Icon(Icons.arrow_drop_down, size: 20),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_trendData.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: Text('暂无数据')),
          )
        else
          ..._buildTrendCharts(),
      ],
    );
  }

  List<Widget> _buildTrendCharts() {
    final widgets = <Widget>[];

    widgets.add(
      _buildTrendCard(
        '收入/充值趋势',
        _trendData.map((d) {
          final date = DateTime.parse(d['date'] as String);
          return _TrendPoint(
            DateFormat('MM/dd').format(date),
            (d['revenue'] as num?)?.toDouble() ?? 0,
            (d['recharge_amount'] as num?)?.toDouble() ?? 0,
          );
        }).toList(),
        ['收入', '充值'],
        [Colors.green, Colors.purple],
        (point) => currencyFormat.format(point.value1),
      ),
    );

    widgets.add(const SizedBox(height: 16));

    widgets.add(
      _buildTrendCard(
        '客次/订单趋势',
        _trendData.map((d) {
          final date = DateTime.parse(d['date'] as String);
          return _TrendPoint(
            DateFormat('MM/dd').format(date),
            (d['order_count'] as num?)?.toDouble() ?? 0,
            0,
          );
        }).toList(),
        ['订单数'],
        [Colors.blue],
        (point) => '${point.value1.toInt()} 单',
      ),
    );

    return widgets;
  }

  Widget _buildTrendCard(
    String title,
    List<_TrendPoint> points,
    List<String> legends,
    List<Color> colors,
    String Function(_TrendPoint) formatValue,
  ) {
    final maxValue = points.fold<double>(
      0,
      (max, p) => p.value1 > max ? p.value1 : max,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              ...legends.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: colors[entry.key],
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(entry.value, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: points.map((point) {
                final barHeight = maxValue > 0
                    ? (point.value1 / maxValue) * 90
                    : 0.0;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          formatValue(point),
                          style: const TextStyle(fontSize: 8),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 2),
                        Container(
                          height: barHeight.clamp(0.0, 90.0),
                          decoration: BoxDecoration(
                            color: colors.first,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          point.label,
                          style: TextStyle(
                            fontSize: 8,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  _QuickActionItem(this.label, this.icon, this.color, this.onTap);
}

class _StatItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  _StatItem(this.title, this.value, this.icon, this.color);
}

class _TrendPoint {
  final String label;
  final double value1;
  final double value2;

  _TrendPoint(this.label, this.value1, this.value2);
}
