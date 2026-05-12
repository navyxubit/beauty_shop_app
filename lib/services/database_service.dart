import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'beauty_shop.db');

    return await openDatabase(
      path,
      version: 5,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        ALTER TABLE customers ADD COLUMN gift_balance REAL DEFAULT 0
      ''');
    }
    if (oldVersion < 3) {
      final result = await db.query(
        'roles',
        where: 'role_code = ?',
        whereArgs: ['technician'],
      );
      if (result.isEmpty) {
        await db.insert('roles', {
          'role_name': '技师',
          'role_code': 'technician',
          'permissions': '["order"]',
          'status': 1,
        });
      }
    }
    if (oldVersion < 4) {
      // 添加 customer_packages 表
      await db.execute('''
        CREATE TABLE IF NOT EXISTS customer_packages (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          customer_id INTEGER NOT NULL,
          package_id INTEGER NOT NULL,
          total_times INTEGER DEFAULT 0,
          used_times INTEGER DEFAULT 0,
          valid_from TEXT,
          valid_until TEXT,
          status TEXT DEFAULT 'active',
          created_at TEXT
        )
      ''');

      // 为 orders 表添加缺失的列
      try {
        await db.execute('''
          ALTER TABLE orders ADD COLUMN order_type TEXT DEFAULT 'service'
        ''');
      } catch (e) {
        // 列可能已存在
      }
      try {
        await db.execute('''
          ALTER TABLE orders ADD COLUMN use_gift_amount REAL DEFAULT 0
        ''');
      } catch (e) {
        // 列可能已存在
      }
      try {
        await db.execute('''
          ALTER TABLE orders ADD COLUMN use_card_amount REAL DEFAULT 0
        ''');
      } catch (e) {
        // 列可能已存在
      }
      try {
        await db.execute('''
          ALTER TABLE orders ADD COLUMN use_cash_amount REAL DEFAULT 0
        ''');
      } catch (e) {
        // 列可能已存在
      }

      // 为 order_items 表添加技师的列
      try {
        await db.execute('''
          ALTER TABLE order_items ADD COLUMN technician_id INTEGER
        ''');
      } catch (e) {
        // 列可能已存在
      }
      try {
        await db.execute('''
          ALTER TABLE order_items ADD COLUMN technician_name TEXT
        ''');
      } catch (e) {
        // 列可能已存在
      }
    }
    if (oldVersion < 5) {
      // 为 packages 表添加 package_type 列
      try {
        await db.execute('''
          ALTER TABLE packages ADD COLUMN package_type TEXT DEFAULT 'times'
        ''');
      } catch (e) {
        // 列可能已存在
      }

      // 为 order_items 表添加缺失的列
      try {
        await db.execute('''
          ALTER TABLE order_items ADD COLUMN project_id INTEGER
        ''');
      } catch (e) {
        // 列可能已存在
      }
      try {
        await db.execute('''
          ALTER TABLE order_items ADD COLUMN purchase_id INTEGER
        ''');
      } catch (e) {
        // 列可能已存在
      }
      try {
        await db.execute('''
          ALTER TABLE order_items ADD COLUMN remaining_times INTEGER
        ''');
      } catch (e) {
        // 列可能已存在
      }
      try {
        await db.execute('''
          ALTER TABLE order_items ADD COLUMN selected_project_ids TEXT
        ''');
      } catch (e) {
        // 列可能已存在
      }
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        sort_order INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE employees (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        emp_no TEXT NOT NULL UNIQUE,
        emp_name TEXT NOT NULL,
        phone TEXT,
        role_id INTEGER,
        status INTEGER DEFAULT 1,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE roles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        role_name TEXT NOT NULL,
        role_code TEXT NOT NULL UNIQUE,
        permissions TEXT,
        status INTEGER DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT UNIQUE,
        gender TEXT,
        birthday TEXT,
        vip_level_id INTEGER,
        balance REAL DEFAULT 0,
        gift_balance REAL DEFAULT 0,
        points INTEGER DEFAULT 0,
        total_consume REAL DEFAULT 0,
        remark TEXT,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE vip_levels (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        discount REAL DEFAULT 1.0,
        min_points INTEGER DEFAULT 0,
        description TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE projects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category_id INTEGER,
        price REAL DEFAULT 0,
        duration INTEGER DEFAULT 60,
        description TEXT,
        status INTEGER DEFAULT 1,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE packages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category_id INTEGER,
        type TEXT DEFAULT 'times',
        times INTEGER,
        price REAL DEFAULT 0,
        original_price REAL DEFAULT 0,
        valid_days INTEGER,
        description TEXT,
        status INTEGER DEFAULT 1,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE materials (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        material_code TEXT,
        material_name TEXT NOT NULL,
        specification TEXT,
        unit TEXT DEFAULT '个',
        available_qty REAL DEFAULT 0,
        warning_qty REAL DEFAULT 0,
        purchase_price REAL DEFAULT 0,
        retail_price REAL DEFAULT 0,
        supplier TEXT,
        remark TEXT,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_no TEXT NOT NULL UNIQUE,
        customer_id INTEGER,
        employee_id INTEGER,
        total_amount REAL DEFAULT 0,
        discount_amount REAL DEFAULT 0,
        final_amount REAL DEFAULT 0,
        status TEXT DEFAULT 'pending',
        payment_method TEXT,
        remark TEXT,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        item_type TEXT NOT NULL,
        item_id INTEGER NOT NULL,
        item_name TEXT NOT NULL,
        quantity REAL DEFAULT 1,
        unit_price REAL DEFAULT 0,
        subtotal REAL DEFAULT 0,
        FOREIGN KEY (order_id) REFERENCES orders(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE recharges (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        gift_amount REAL DEFAULT 0,
        payment_method TEXT,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        action TEXT NOT NULL,
        module TEXT NOT NULL,
        description TEXT,
        operator TEXT,
        ip TEXT,
        created_at TEXT
      )
    ''');

    await _insertInitialData(db);
  }

  Future<void> _insertInitialData(Database db) async {
    await db.insert('roles', {
      'role_name': '管理员',
      'role_code': 'admin',
      'permissions': '["all"]',
      'status': 1,
    });
    await db.insert('roles', {
      'role_name': '员工',
      'role_code': 'employee',
      'permissions': '["view", "order"]',
      'status': 1,
    });
    await db.insert('roles', {
      'role_name': '技师',
      'role_code': 'technician',
      'permissions': '["order"]',
      'status': 1,
    });

    await db.insert('employees', {
      'emp_no': 'admin',
      'emp_name': '管理员',
      'role_id': 1,
      'status': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('categories', {
      'name': '面部护理',
      'type': 'project',
      'sort_order': 1,
    });
    await db.insert('categories', {
      'name': '身体护理',
      'type': 'project',
      'sort_order': 2,
    });
    await db.insert('categories', {
      'name': '美容套餐',
      'type': 'package',
      'sort_order': 3,
    });

    await db.insert('vip_levels', {
      'name': '普通会员',
      'discount': 1.0,
      'min_points': 0,
      'description': '享受基本服务',
    });
    await db.insert('vip_levels', {
      'name': '银卡会员',
      'discount': 0.95,
      'min_points': 1000,
      'description': '享受9.5折优惠',
    });
    await db.insert('vip_levels', {
      'name': '金卡会员',
      'discount': 0.9,
      'min_points': 5000,
      'description': '享受9折优惠',
    });

    await db.insert('projects', {
      'name': '面部深层清洁',
      'category_id': 1,
      'price': 198,
      'duration': 60,
      'description': '深层清洁毛孔',
      'status': 1,
      'created_at': DateTime.now().toIso8601String(),
    });
    await db.insert('projects', {
      'name': '玻尿酸补水',
      'category_id': 1,
      'price': 328,
      'duration': 90,
      'description': '深层补水保湿',
      'status': 1,
      'created_at': DateTime.now().toIso8601String(),
    });
    await db.insert('projects', {
      'name': '全身SPA按摩',
      'category_id': 2,
      'price': 398,
      'duration': 120,
      'description': '放松身心舒缓疲劳',
      'status': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('packages', {
      'name': '月度护肤套餐',
      'category_id': 3,
      'type': 'times',
      'times': 4,
      'price': 680,
      'original_price': 800,
      'valid_days': 30,
      'description': '包含4次面部护理',
      'status': 1,
      'created_at': DateTime.now().toIso8601String(),
    });
    await db.insert('packages', {
      'name': '季度美白套餐',
      'category_id': 3,
      'type': 'times',
      'times': 12,
      'price': 1980,
      'original_price': 2400,
      'valid_days': 90,
      'description': '包含12次美白护理',
      'status': 1,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('materials', {
      'material_code': 'M001',
      'material_name': '玻尿酸精华液',
      'specification': '30ml/瓶',
      'unit': '瓶',
      'available_qty': 50,
      'warning_qty': 10,
      'purchase_price': 45,
      'retail_price': 128,
      'supplier': '美容用品供应商A',
      'created_at': DateTime.now().toIso8601String(),
    });
    await db.insert('materials', {
      'material_code': 'M002',
      'material_name': '面膜贴',
      'specification': '10片/盒',
      'unit': '盒',
      'available_qty': 100,
      'warning_qty': 20,
      'purchase_price': 25,
      'retail_price': 68,
      'supplier': '美容用品供应商B',
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert('customers', {
      'name': '张三',
      'phone': '13800138001',
      'gender': '女',
      'vip_level_id': 2,
      'balance': 500,
      'points': 1500,
      'total_consume': 3500,
      'created_at': DateTime.now().toIso8601String(),
    });
    await db.insert('customers', {
      'name': '李四',
      'phone': '13800138002',
      'gender': '女',
      'vip_level_id': 1,
      'balance': 200,
      'points': 500,
      'total_consume': 1200,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<dynamic>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    final db = await database;
    return await db.query(
      table,
      distinct: distinct,
      columns: columns,
      where: where,
      whereArgs: whereArgs,
      groupBy: groupBy,
      having: having,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
  }

  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(table, data);
  }

  Future<int> update(
    String table,
    Map<String, dynamic> data, {
    String? where,
    List<dynamic>? whereArgs,
  }) async {
    final db = await database;
    return await db.update(table, data, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
  }) async {
    final db = await database;
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<List<Map<String, dynamic>>> rawQuery(
    String sql, [
    List<dynamic>? arguments,
  ]) async {
    final db = await database;
    return await db.rawQuery(sql, arguments);
  }

  Future<void> log(String action, String module, String description, {String? operator}) async {
    await insert('logs', {
      'action': action,
      'module': module,
      'description': description,
      'operator': operator ?? '系统',
      'created_at': DateTime.now().toIso8601String(),
    });
  }
}
