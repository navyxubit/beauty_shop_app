import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class SettingsScreen extends StatelessWidget {
  final void Function(int index)? onNavigateToSubMenu;
  final VoidCallback? onLogout;

  const SettingsScreen({super.key, this.onNavigateToSubMenu, this.onLogout});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userInfo = authProvider.userInfo;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF69B4), Color(0xFFFFB6C1)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white24,
                child: Icon(Icons.person, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userInfo?['empName'] ?? '未知用户',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      userInfo?['roleName'] ?? '未知角色',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          '系统管理',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        _buildSettingsTile(
          icon: Icons.spa,
          color: Colors.purple,
          title: '项目管理',
          subtitle: '管理美容项目',
          onTap: () => onNavigateToSubMenu?.call(0),
        ),
        _buildSettingsTile(
          icon: Icons.card_giftcard,
          color: Colors.teal,
          title: '套餐管理',
          subtitle: '管理服务套餐',
          onTap: () => onNavigateToSubMenu?.call(1),
        ),
        _buildSettingsTile(
          icon: Icons.inventory_2,
          color: Colors.orange,
          title: '物料管理',
          subtitle: '管理库存物料',
          onTap: () => onNavigateToSubMenu?.call(2),
        ),
        _buildSettingsTile(
          icon: Icons.card_membership,
          color: Colors.indigo,
          title: '会员管理',
          subtitle: '管理会员等级',
          onTap: () => onNavigateToSubMenu?.call(3),
        ),
        _buildSettingsTile(
          icon: Icons.people,
          color: Colors.teal,
          title: '员工管理',
          subtitle: '管理员工信息',
          onTap: () => onNavigateToSubMenu?.call(4),
        ),
        _buildSettingsTile(
          icon: Icons.admin_panel_settings,
          color: Colors.blue,
          title: '角色管理',
          subtitle: '管理权限角色',
          onTap: () => onNavigateToSubMenu?.call(5),
        ),
        _buildSettingsTile(
          icon: Icons.attach_money,
          color: Colors.green,
          title: '充值记录',
          subtitle: '查看充值历史',
          onTap: () => onNavigateToSubMenu?.call(6),
        ),
        _buildSettingsTile(
          icon: Icons.history,
          color: Colors.grey,
          title: '日志管理',
          subtitle: '查看操作日志',
          onTap: () => onNavigateToSubMenu?.call(7),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('退出登录'),
                content: const Text('确定要退出登录吗？'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('取消'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.read<AuthProvider>().logout();
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/login',
                        (route) => false,
                      );
                    },
                    child: const Text('退出'),
                  ),
                ],
              ),
            );
          },
          icon: const Icon(Icons.logout),
          label: const Text('退出登录'),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            '版本 1.0.0',
            style: TextStyle(color: Colors.grey[400], fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, size: 20),
        onTap: onTap,
      ),
    );
  }
}
