import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'dashboard_screen.dart';
import 'customer_screen.dart';
import 'order_screen.dart';
import 'material_screen.dart';
import 'project_screen.dart';
import 'package_screen.dart';
import 'role_screen.dart';
import 'vip_level_screen.dart';
import 'checkout_screen.dart';
import 'recharge_screen.dart';
import 'recharge_record_screen.dart';
import 'settings_screen.dart';
import 'log_screen.dart';
import 'employee_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  String? _pendingCustomerAction;
  int? _pendingOrderStatus;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const double _breakpoint = 600;

  List<Widget> _screens = [];
  List<_NavItem> _settingsItems = [];
  int _settingsScreenIndex = -1;
  bool _showSettingsSubMenu = false;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  void _initData() {
    _screens = [
      DashboardScreen(
        onCustomerAction: _handleCustomerAction,
        onOrderStatus: _handleOrderStatus,
        onNavigateTo: _handleNavigateTo,
      ),
      CustomerScreen(initialAction: _pendingCustomerAction),
      const CheckoutScreen(),
      const RechargeScreen(),
      OrderScreen(
        initialStatus: _pendingOrderStatus,
        onNavigateToCheckout: () => _handleNavigateTo(2),
      ),
    ];

    _settingsItems = [
      _NavItem(
        icon: Icons.spa_outlined,
        selectedIcon: Icons.spa,
        label: '项目管理',
        screen: const ProjectScreen(),
      ),
      _NavItem(
        icon: Icons.card_giftcard_outlined,
        selectedIcon: Icons.card_giftcard,
        label: '套餐管理',
        screen: const PackageScreen(),
      ),
      _NavItem(
        icon: Icons.inventory_2_outlined,
        selectedIcon: Icons.inventory_2,
        label: '物料管理',
        screen: const MaterialScreen(),
      ),
      _NavItem(
        icon: Icons.card_membership_outlined,
        selectedIcon: Icons.card_membership,
        label: '会员管理',
        screen: const VipLevelScreen(),
      ),
      _NavItem(
        icon: Icons.people_outlined,
        selectedIcon: Icons.people,
        label: '员工管理',
        screen: const EmployeeScreen(),
      ),
      _NavItem(
        icon: Icons.admin_panel_settings_outlined,
        selectedIcon: Icons.admin_panel_settings,
        label: '角色管理',
        screen: const RoleScreen(),
      ),
      _NavItem(
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long,
        label: '充值记录',
        screen: const RechargeRecordScreen(),
      ),
      _NavItem(
        icon: Icons.history_outlined,
        selectedIcon: Icons.history,
        label: '日志管理',
        screen: const LogScreen(),
      ),
    ];
  }

  void _handleCustomerAction(String action) {
    setState(() {
      _currentIndex = 1;
      _pendingCustomerAction = action;
      _showSettingsSubMenu = false;
      _settingsScreenIndex = -1;
    });
  }

  void _handleOrderStatus(int status) {
    setState(() {
      _currentIndex = 4;
      _pendingOrderStatus = status;
      _showSettingsSubMenu = false;
      _settingsScreenIndex = -1;
    });
  }

  void _handleNavigateTo(int index) {
    setState(() {
      _currentIndex = index;
      _showSettingsSubMenu = false;
      _settingsScreenIndex = -1;
    });
  }

  void _handleNavigateToSubMenu(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final scaffoldState = _scaffoldKey.currentState;
      if (scaffoldState != null && scaffoldState.isDrawerOpen) {
        Navigator.of(context).pop();
      }
      setState(() {
        _currentIndex = 5;
        _settingsScreenIndex = index;
        _showSettingsSubMenu = true;
      });
    });
  }

  void _handleBackFromSettings() {
    setState(() {
      _showSettingsSubMenu = false;
      _settingsScreenIndex = -1;
      _currentIndex = 0;
    });
  }

  List<NavigationDestination> get _mobileDestinations => const [
    NavigationDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard),
      label: '首页',
    ),
    NavigationDestination(
      icon: Icon(Icons.people_outlined),
      selectedIcon: Icon(Icons.people),
      label: '客户',
    ),
    NavigationDestination(
      icon: Icon(Icons.point_of_sale_outlined),
      selectedIcon: Icon(Icons.point_of_sale),
      label: '开单',
    ),
    NavigationDestination(
      icon: Icon(Icons.savings_outlined),
      selectedIcon: Icon(Icons.savings),
      label: '充值',
    ),
    NavigationDestination(
      icon: Icon(Icons.receipt_long_outlined),
      selectedIcon: Icon(Icons.receipt_long),
      label: '订单',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideScreen = constraints.maxWidth >= _breakpoint;
        return isWideScreen ? _buildDesktopLayout() : _buildMobileLayout();
      },
    );
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      body: Row(
        children: [
          _buildDesktopNavRail(),
          Expanded(child: _buildCurrentScreen()),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    final mobileIndex = _showSettingsSubMenu ? 0 : _currentIndex.clamp(0, 4);
    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(),
      body: Column(
        children: [
          _buildMobileTopBar(),
          Expanded(child: _buildCurrentMobileScreen()),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: mobileIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
            _showSettingsSubMenu = false;
            _settingsScreenIndex = -1;
          });
        },
        destinations: _mobileDestinations,
      ),
    );
  }

  Widget _buildMobileTopBar() {
    final bool isSettingsSubPage =
        _showSettingsSubMenu && _settingsScreenIndex >= 0;
    final String title = isSettingsSubPage
        ? _settingsItems[_settingsScreenIndex].label
        : _getCurrentTitle();

    return Container(
      height: MediaQuery.of(context).padding.top + kToolbarHeight,
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (isSettingsSubPage)
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: _handleBackFromSettings,
            )
          else
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  String _getCurrentTitle() {
    if (_showSettingsSubMenu && _settingsScreenIndex >= 0) {
      return _settingsItems[_settingsScreenIndex].label;
    }
    return _mobileDestinations[_currentIndex].label;
  }

  Widget _buildCurrentMobileScreen() {
    if (_showSettingsSubMenu && _settingsScreenIndex >= 0) {
      return _settingsItems[_settingsScreenIndex].screen ?? const SizedBox();
    }
    if (_currentIndex < _screens.length) {
      return _screens[_currentIndex];
    }
    return const SizedBox();
  }

  Widget _buildDesktopNavRail() {
    return NavigationRail(
      selectedIndex: _currentIndex,
      onDestinationSelected: (index) {
        setState(() {
          _currentIndex = index;
          if (index == 5) {
            _settingsScreenIndex = -1;
            _showSettingsSubMenu = false;
          } else {
            _settingsScreenIndex = -1;
          }
          _showSettingsSubMenu = false;
          _pendingCustomerAction = null;
          _pendingOrderStatus = null;
        });
      },
      labelType: NavigationRailLabelType.all,
      backgroundColor: Theme.of(context).colorScheme.surface,
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFB6C1), Color(0xFFFF69B4)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.spa, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 8),
            const Text(
              '美业管理',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      trailing: Expanded(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: IconButton(
              icon: const Icon(Icons.logout),
              color: Colors.red,
              onPressed: () async {
                final auth = context.read<AuthProvider>();
                await auth.logout();
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
            ),
          ),
        ),
      ),
      destinations: [
        ..._mobileDestinations.map(
          (dest) => NavigationRailDestination(
            icon: dest.icon,
            selectedIcon: dest.selectedIcon,
            label: Text(dest.label),
          ),
        ),
        const NavigationRailDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: Text('设置'),
        ),
      ],
    );
  }

  Widget _buildCurrentScreen() {
    if (_currentIndex == 5 && _settingsScreenIndex >= 0) {
      return _settingsItems[_settingsScreenIndex].screen ?? const SizedBox();
    }
    if (_currentIndex == 5) {
      return SettingsScreen(onNavigateToSubMenu: _handleNavigateToSubMenu);
    }
    if (_currentIndex < _screens.length) {
      return _screens[_currentIndex];
    }
    return const SizedBox();
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Consumer<AuthProvider>(
            builder: (context, auth, _) {
              return UserAccountsDrawerHeader(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFB6C1), Color(0xFFFF69B4)],
                  ),
                ),
                accountName: Text(auth.userInfo?['empName'] ?? '未知'),
                accountEmail: Text(auth.userInfo?['roleName'] ?? ''),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40, color: Color(0xFFFF69B4)),
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              '系统管理',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          ..._settingsItems.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return ListTile(
              leading: Icon(item.icon, size: 20),
              title: Text(item.label, style: const TextStyle(fontSize: 14)),
              selected: _showSettingsSubMenu && _settingsScreenIndex == index,
              onTap: () {
                _handleNavigateToSubMenu(index);
              },
            );
          }),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('退出登录', style: TextStyle(color: Colors.red)),
            onTap: () async {
              Navigator.pop(context);
              final auth = context.read<AuthProvider>();
              await auth.logout();
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Widget? screen;

  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.screen,
  });
}
