import '../services/database_service.dart';

class DataRepository {
  final DatabaseService _db = DatabaseService();

  // 统计
  Future<Map<String, dynamic>> getStats() async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final todayOrders = await _db.rawQuery('''
      SELECT COALESCE(SUM(final_amount), 0) as revenue, COUNT(*) as count
      FROM orders
      WHERE created_at >= ? AND created_at < ?
    ''', [startOfDay.toIso8601String(), endOfDay.toIso8601String()]);

    final todayRecharges = await _db.rawQuery('''
      SELECT COALESCE(SUM(amount), 0) as amount
      FROM recharges
      WHERE created_at >= ? AND created_at < ?
    ''', [startOfDay.toIso8601String(), endOfDay.toIso8601String()]);

    final totalOrders = await _db.rawQuery('''
      SELECT COALESCE(SUM(final_amount), 0) as revenue, COUNT(*) as count
      FROM orders
    ''');

    final totalRecharges = await _db.rawQuery('''
      SELECT COALESCE(SUM(amount), 0) as amount
      FROM recharges
    ''');

    final customers = await _db.query('customers');
    final employees = await _db.query('employees');
    final projects = await _db.query('projects');
    final packages = await _db.query('packages');

    return {
      'todayRevenue': (todayOrders.first['revenue'] as num?)?.toDouble() ?? 0.0,
      'todayOrders': todayOrders.first['count'] ?? 0,
      'todayRecharge': (todayRecharges.first['amount'] as num?)?.toDouble() ?? 0.0,
      'todayCustomerCount': todayOrders.first['count'] ?? 0,
      'totalRevenue': (totalOrders.first['revenue'] as num?)?.toDouble() ?? 0.0,
      'totalOrders': totalOrders.first['count'] ?? 0,
      'totalRecharge': (totalRecharges.first['amount'] as num?)?.toDouble() ?? 0.0,
      'totalCustomerCount': customers.length,
      'totalEmployees': employees.length,
      'totalProjects': projects.length,
      'totalPackages': packages.length,
    };
  }

  Future<List<Map<String, dynamic>>> getTrendData({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final results = await _db.rawQuery('''
      SELECT 
        DATE(created_at) as date,
        COALESCE(SUM(final_amount), 0) as revenue,
        COUNT(*) as order_count
      FROM orders
      WHERE created_at >= ? AND created_at <= ?
      GROUP BY DATE(created_at)
      ORDER BY date
    ''', [startDate.toIso8601String(), endDate.toIso8601String()]);

    final rechargeResults = await _db.rawQuery('''
      SELECT 
        DATE(created_at) as date,
        COALESCE(SUM(amount), 0) as recharge_amount
      FROM recharges
      WHERE created_at >= ? AND created_at <= ?
      GROUP BY DATE(created_at)
      ORDER BY date
    ''', [startDate.toIso8601String(), endDate.toIso8601String()]);

    final Map<String, Map<String, dynamic>> merged = {};
    for (final r in results) {
      merged[r['date'] as String] = {
        'date': r['date'],
        'revenue': r['revenue'],
        'order_count': r['order_count'],
        'recharge_amount': 0.0,
      };
    }
    for (final r in rechargeResults) {
      if (merged.containsKey(r['date'])) {
        merged[r['date']]!['recharge_amount'] = r['recharge_amount'];
      } else {
        merged[r['date']] = {
          'date': r['date'],
          'revenue': 0.0,
          'order_count': 0,
          'recharge_amount': r['recharge_amount'],
        };
      }
    }

    return merged.values.toList()..sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
  }

  // 客户管理
  Future<List<Map<String, dynamic>>> getCustomers({String? keyword}) async {
    if (keyword != null && keyword.isNotEmpty) {
      return await _db.query(
        'customers',
        where: 'name LIKE ? OR phone LIKE ?',
        whereArgs: ['%$keyword%', '%$keyword%'],
        orderBy: 'created_at DESC',
      );
    }
    return await _db.query('customers', orderBy: 'created_at DESC');
  }

  Future<int> createCustomer(Map<String, dynamic> data) async {
    final id = await _db.insert('customers', {
      ...data,
      'created_at': DateTime.now().toIso8601String(),
    });
    await _db.log('创建', '客户', '新增客户: ${data['name']}');
    return id;
  }

  Future<List<Map<String, dynamic>>> getCustomerPackages(int customerId) async {
    return await _db.rawQuery('''
      SELECT cp.*, p.name as package_name, p.package_type,
             COALESCE(cp.total_times, 0) - COALESCE(cp.used_times, 0) as remaining_times,
             COALESCE(p.price, 0) - COALESCE((SELECT SUM(subtotal) FROM order_items WHERE purchase_id = cp.id), 0) as remaining_balance
      FROM customer_packages cp
      LEFT JOIN packages p ON cp.package_id = p.id
      WHERE cp.customer_id = ?
      ORDER BY cp.created_at DESC
    ''', [customerId]);
  }

  Future<void> updateCustomer(int id, Map<String, dynamic> data) async {
    await _db.update('customers', data, where: 'id = ?', whereArgs: [id]);
    await _db.log('更新', '客户', '更新客户ID: $id');
  }

  Future<void> deleteCustomer(int id) async {
    await _db.delete('customers', where: 'id = ?', whereArgs: [id]);
    await _db.log('删除', '客户', '删除客户ID: $id');
  }

  // 员工管理
  Future<List<Map<String, dynamic>>> getEmployees() async {
    final employees = await _db.query('employees', orderBy: 'created_at DESC');
    final roles = await _db.query('roles');
    
    return employees.map((emp) {
      final roleId = emp['role_id'] as int?;
      final role = roles.where((r) => r['id'] == roleId).firstOrNull;
      return {
        ...emp,
        'role_code': role?['role_code'] ?? '',
        'role_name': role?['role_name'] ?? '',
      };
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getRoles() async {
    return await _db.query('roles');
  }

  Future<int> createEmployee(Map<String, dynamic> data) async {
    final id = await _db.insert('employees', {
      ...data,
      'created_at': DateTime.now().toIso8601String(),
    });
    await _db.log('创建', '员工', '新增员工: ${data['emp_name']}');
    return id;
  }

  Future<void> updateEmployee(int id, Map<String, dynamic> data) async {
    await _db.update('employees', data, where: 'id = ?', whereArgs: [id]);
    await _db.log('更新', '员工', '更新员工ID: $id');
  }

  Future<void> deleteEmployee(int id) async {
    await _db.delete('employees', where: 'id = ?', whereArgs: [id]);
    await _db.log('删除', '员工', '删除员工ID: $id');
  }

  // 项目管理
  Future<List<Map<String, dynamic>>> getProjects({int? categoryId}) async {
    if (categoryId != null) {
      return await _db.query(
        'projects',
        where: 'category_id = ?',
        whereArgs: [categoryId],
        orderBy: 'created_at DESC',
      );
    }
    return await _db.query('projects', orderBy: 'created_at DESC');
  }

  Future<List<Map<String, dynamic>>> getProjectCategories() async {
    return await _db.query(
      'categories',
      where: 'type = ?',
      whereArgs: ['project'],
      orderBy: 'sort_order',
    );
  }

  Future<int> createProject(Map<String, dynamic> data) async {
    final id = await _db.insert('projects', {
      ...data,
      'created_at': DateTime.now().toIso8601String(),
    });
    await _db.log('创建', '项目', '新增项目: ${data['name']}');
    return id;
  }

  Future<void> updateProject(int id, Map<String, dynamic> data) async {
    await _db.update('projects', data, where: 'id = ?', whereArgs: [id]);
    await _db.log('更新', '项目', '更新项目ID: $id');
  }

  Future<void> deleteProject(int id) async {
    await _db.delete('projects', where: 'id = ?', whereArgs: [id]);
    await _db.log('删除', '项目', '删除项目ID: $id');
  }

  // 套餐管理
  Future<List<Map<String, dynamic>>> getPackages({int? categoryId}) async {
    if (categoryId != null) {
      return await _db.query(
        'packages',
        where: 'category_id = ?',
        whereArgs: [categoryId],
        orderBy: 'created_at DESC',
      );
    }
    return await _db.query('packages', orderBy: 'created_at DESC');
  }

  Future<List<Map<String, dynamic>>> getPackageCategories() async {
    return await _db.query(
      'categories',
      where: 'type = ?',
      whereArgs: ['package'],
      orderBy: 'sort_order',
    );
  }

  Future<int> createPackage(Map<String, dynamic> data) async {
    final id = await _db.insert('packages', {
      ...data,
      'created_at': DateTime.now().toIso8601String(),
    });
    await _db.log('创建', '套餐', '新增套餐: ${data['name']}');
    return id;
  }

  Future<void> updatePackage(int id, Map<String, dynamic> data) async {
    await _db.update('packages', data, where: 'id = ?', whereArgs: [id]);
    await _db.log('更新', '套餐', '更新套餐ID: $id');
  }

  Future<void> deletePackage(int id) async {
    await _db.delete('packages', where: 'id = ?', whereArgs: [id]);
    await _db.log('删除', '套餐', '删除套餐ID: $id');
  }

  // 物料管理
  Future<List<Map<String, dynamic>>> getMaterials({bool warningOnly = false}) async {
    if (warningOnly) {
      return await _db.rawQuery('''
        SELECT * FROM materials WHERE available_qty <= warning_qty ORDER BY available_qty
      ''');
    }
    return await _db.query('materials', orderBy: 'material_name');
  }

  Future<int> createMaterial(Map<String, dynamic> data) async {
    final id = await _db.insert('materials', {
      ...data,
      'created_at': DateTime.now().toIso8601String(),
    });
    await _db.log('创建', '物料', '新增物料: ${data['material_name']}');
    return id;
  }

  Future<void> updateMaterial(int id, Map<String, dynamic> data) async {
    await _db.update('materials', data, where: 'id = ?', whereArgs: [id]);
    await _db.log('更新', '物料', '更新物料ID: $id');
  }

  Future<void> deleteMaterial(int id) async {
    await _db.delete('materials', where: 'id = ?', whereArgs: [id]);
    await _db.log('删除', '物料', '删除物料ID: $id');
  }

  // 订单管理
  Future<Map<String, dynamic>> getOrders({int page = 1, int pageSize = 20, int? status}) async {
    final offset = (page - 1) * pageSize;
    String whereClause = '';
    List<dynamic>? whereArgs;
    
    if (status != null) {
      whereClause = 'WHERE o.status = ?';
      whereArgs = [status];
    }
    
    final ordersQuery = '''
      SELECT o.*, c.name as customer_name, c.phone as customer_phone,
             COALESCE(o.total_amount, 
               (SELECT SUM(oi.subtotal) FROM order_items oi WHERE oi.order_id = o.id)) as total_amount,
             COALESCE(o.final_amount, 
               (SELECT SUM(oi.subtotal) FROM order_items oi WHERE oi.order_id = o.id)) as final_amount
      FROM orders o
      LEFT JOIN customers c ON o.customer_id = c.id
      $whereClause
      ORDER BY o.created_at DESC
      LIMIT ? OFFSET ?
    ''';
    
    List<dynamic> queryArgs = [...?whereArgs, pageSize, offset];
    final orders = await _db.rawQuery(ordersQuery, queryArgs);
    
    String countQuery = 'SELECT COUNT(*) as total FROM orders o $whereClause';
    final countResult = await _db.rawQuery(countQuery, whereArgs ?? []);
    final total = countResult.first['total'] as int;
    return {
      'list': orders,
      'total': total,
      'totalPages': (total / pageSize).ceil(),
    };
  }

  Future<List<Map<String, dynamic>>> getRecentOrders({int limit = 5}) async {
    return await _db.query('orders', orderBy: 'created_at DESC', limit: limit);
  }

  Future<Map<String, dynamic>?> getOrderDetail(int orderId) async {
    final orders = await _db.rawQuery('''
      SELECT o.*, c.name as customer_name, c.phone as customer_phone,
             COALESCE(o.total_amount, 
               (SELECT SUM(oi.subtotal) FROM order_items oi WHERE oi.order_id = o.id)) as total_amount,
             COALESCE(o.final_amount, 
               (SELECT SUM(oi.subtotal) FROM order_items oi WHERE oi.order_id = o.id)) as final_amount
      FROM orders o
      LEFT JOIN customers c ON o.customer_id = c.id
      WHERE o.id = ?
    ''', [orderId]);
    
    if (orders.isEmpty) return null;
    
    final order = Map<String, dynamic>.from(orders.first);
    final items = await _db.rawQuery('''
      SELECT oi.*, p.name as project_name, pkg.name as package_name, pkg.package_type
      FROM order_items oi
      LEFT JOIN projects p ON oi.item_type = 'project' AND oi.item_id = p.id
      LEFT JOIN packages pkg ON oi.item_type = 'package' AND oi.item_id = pkg.id
      WHERE oi.order_id = ?
    ''', [orderId]);
    
    order['items'] = items;
    return order;
  }

  Future<int> createOrder(Map<String, dynamic> orderData, List<Map<String, dynamic>> items) async {
    final orderNo = 'ORD${DateTime.now().millisecondsSinceEpoch}';
    final customerId = orderData['customer_id'] as int?;
    final giftAmount = (orderData['use_gift_amount'] as num?)?.toDouble() ?? 0;
    final cardAmount = (orderData['use_card_amount'] as num?)?.toDouble() ?? 0;
    
    final orderId = await _db.insert('orders', {
      ...orderData,
      'order_no': orderNo,
      'created_at': DateTime.now().toIso8601String(),
    });

    for (final item in items) {
      await _db.insert('order_items', {
        ...item,
        'order_id': orderId,
      });

      final itemType = item['item_type'] as String?;
      if (customerId != null && itemType == 'package') {
        await _createCustomerPackage(customerId, item);
      } else if (itemType == 'package_usage') {
        await _incrementPackageUsage(item);
      }
    }

    if (customerId != null) {
      await _deductCustomerBalance(customerId, giftAmount, cardAmount);
    }

    await _db.log('创建', '订单', '创建订单: $orderNo');
    return orderId;
  }

  Future<void> _createCustomerPackage(int customerId, Map<String, dynamic> item) async {
    final packageId = item['item_id'] as int?;
    if (packageId == null) return;

    final packages = await _db.query('packages', where: 'id = ?', whereArgs: [packageId]);
    final packageTimes = packages.isNotEmpty ? ((packages.first['times'] as num?)?.toInt() ?? 1) : 1;
    final validDays = packages.isNotEmpty ? (packages.first['valid_days'] as int?) : null;
    final price = packages.isNotEmpty ? ((packages.first['price'] as num?)?.toDouble() ?? 0) : 0.0;

    final now = DateTime.now().toIso8601String();
    final validUntil = DateTime.now().add(Duration(days: validDays ?? 365)).toIso8601String();

    await _db.insert('customer_packages', {
      'customer_id': customerId,
      'package_id': packageId,
      'total_times': packageTimes,
      'used_times': 0,
      'valid_from': now,
      'valid_until': validUntil,
      'status': 'active',
      'created_at': now,
    });
  }

  Future<void> _incrementPackageUsage(Map<String, dynamic> item) async {
    final purchaseId = item['item_id'] as int?;
    if (purchaseId == null) return;

    final cp = await _db.query('customer_packages', where: 'id = ?', whereArgs: [purchaseId]);
    if (cp.isNotEmpty) {
      final currentUsed = (cp.first['used_times'] as num?)?.toInt() ?? 0;
      final quantity = (item['quantity'] as num?)?.toInt() ?? 1;
      await _db.update(
        'customer_packages',
        {'used_times': currentUsed + quantity},
        where: 'id = ?',
        whereArgs: [purchaseId],
      );
    }
  }

  Future<void> _deductCustomerBalance(int customerId, double giftAmount, double cardAmount) async {
    if (giftAmount > 0 || cardAmount > 0) {
      final customer = await _db.query('customers', where: 'id = ?', whereArgs: [customerId]);
      if (customer.isNotEmpty) {
        final currentGift = (customer.first['gift_balance'] as num?)?.toDouble() ?? 0;
        final currentBalance = (customer.first['balance'] as num?)?.toDouble() ?? 0;
        
        await _db.update(
          'customers',
          {
            'gift_balance': currentGift - giftAmount,
            'balance': currentBalance - cardAmount,
          },
          where: 'id = ?',
          whereArgs: [customerId],
        );
      }
    }
  }

  Future<void> updateOrderStatus(int id, String status) async {
    await _db.update('orders', {'status': status}, where: 'id = ?', whereArgs: [id]);
    await _db.log('更新', '订单', '更新订单状态: $status');
  }

  // 会员充值
  Future<Map<String, dynamic>> getRecharges({int page = 1, int pageSize = 20, String? keyword}) async {
    final offset = (page - 1) * pageSize;
    String whereClause = '';
    List<dynamic> whereArgs = [];
    
    if (keyword != null && keyword.isNotEmpty) {
      whereClause = 'WHERE c.name LIKE ? OR c.phone LIKE ?';
      whereArgs = ['%$keyword%', '%$keyword%'];
    }
    
    final recharges = await _db.rawQuery('''
      SELECT r.*, c.name as customer_name, c.phone as customer_phone
      FROM recharges r
      LEFT JOIN customers c ON r.customer_id = c.id
      $whereClause
      ORDER BY r.created_at DESC
      LIMIT ? OFFSET ?
    ''', [...whereArgs, pageSize, offset]);
    
    String countQuery = 'SELECT COUNT(*) as total FROM recharges r LEFT JOIN customers c ON r.customer_id = c.id $whereClause';
    final countResult = await _db.rawQuery(countQuery, whereArgs);
    final total = countResult.first['total'] as int;
    return {
      'list': recharges,
      'total': total,
      'totalPages': (total / pageSize).ceil(),
    };
  }

  Future<int> createRecharge(Map<String, dynamic> data) async {
    final id = await _db.insert('recharges', {
      ...data,
      'created_at': DateTime.now().toIso8601String(),
    });

    // 更新客户余额 - 卡金余额和赠送余额分开存储
    await _db.rawQuery('''
      UPDATE customers SET 
        balance = balance + ?, 
        gift_balance = gift_balance + ?,
        points = points + ? 
      WHERE id = ?
    ''', [data['amount'], data['gift_amount'] ?? 0, (data['amount'] ?? 0) ~/ 10, data['customer_id']]);

    await _db.log('创建', '充值', '会员充值: ${data['amount']}');
    return id;
  }

  // 会员等级
  Future<List<Map<String, dynamic>>> getVipLevels() async {
    return await _db.query('vip_levels', orderBy: 'min_points');
  }

  Future<int> createVipLevel(Map<String, dynamic> data) async {
    final id = await _db.insert('vip_levels', data);
    await _db.log('创建', '会员等级', '新增会员等级: ${data['name']}');
    return id;
  }

  Future<void> updateVipLevel(int id, Map<String, dynamic> data) async {
    await _db.update('vip_levels', data, where: 'id = ?', whereArgs: [id]);
    await _db.log('更新', '会员等级', '更新会员等级ID: $id');
  }

  Future<void> deleteVipLevel(int id) async {
    await _db.delete('vip_levels', where: 'id = ?', whereArgs: [id]);
    await _db.log('删除', '会员等级', '删除会员等级ID: $id');
  }

  // 操作日志
  Future<Map<String, dynamic>> getLogs({
    int page = 1,
    int pageSize = 20,
    String? action,
    String? startDate,
    String? endDate,
  }) async {
    final offset = (page - 1) * pageSize;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (action != null && action.isNotEmpty) {
      conditions.add('action = ?');
      args.add(action);
    }
    if (startDate != null) {
      conditions.add('created_at >= ?');
      args.add(startDate);
    }
    if (endDate != null) {
      conditions.add('created_at <= ?');
      args.add(endDate);
    }

    String where;
    if (conditions.isEmpty) {
      where = '';
    } else {
      where = conditions.join(' AND ');
    }

    final logs = await _db.query(
      'logs',
      where: where.isEmpty ? null : where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at DESC',
      limit: pageSize,
      offset: offset,
    );

    final countResult = await _db.rawQuery(
      'SELECT COUNT(*) as total FROM logs${where.isEmpty ? '' : ' WHERE $where'}',
      args.isEmpty ? null : args,
    );
    final total = countResult.first['total'] as int;

    return {
      'list': logs,
      'total': total,
      'totalPages': (total / pageSize).ceil(),
    };
  }

  // 角色管理
  Future<int> createRole(Map<String, dynamic> data) async {
    final id = await _db.insert('roles', data);
    await _db.log('创建', '角色', '新增角色: ${data['role_name']}');
    return id;
  }

  Future<void> updateRole(int id, Map<String, dynamic> data) async {
    await _db.update('roles', data, where: 'id = ?', whereArgs: [id]);
    await _db.log('更新', '角色', '更新角色ID: $id');
  }

  Future<void> deleteRole(int id) async {
    await _db.delete('roles', where: 'id = ?', whereArgs: [id]);
    await _db.log('删除', '角色', '删除角色ID: $id');
  }
}
