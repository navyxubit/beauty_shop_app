import 'dart:convert';

class ApiResponse<T> {
  final int code;
  final T? data;
  final String? message;

  ApiResponse({required this.code, this.data, this.message});

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse(
      code: json['code'] as int,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
      message: json['message'] as String?,
    );
  }

  bool get isSuccess => code == 0;
}

class PageResult<T> {
  final List<T> list;
  final int total;
  final int page;
  final int pageSize;

  PageResult({
    required this.list,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return PageResult(
      list: (json['list'] as List<dynamic>)
          .map((e) => fromJsonT(e as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 20,
    );
  }
}

class LoginRequest {
  final String empNo;
  final String password;

  LoginRequest({required this.empNo, required this.password});

  Map<String, dynamic> toJson() => {'empNo': empNo, 'password': password};
}

class LoginResponse {
  final String token;
  final UserInfo user;

  LoginResponse({required this.token, required this.user});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] as String,
      user: UserInfo.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class UserInfo {
  final int empId;
  final String empNo;
  final String empName;
  final String roleCode;
  final String roleName;
  final List<String> permissions;
  final String? phone;
  final String? avatar;
  final int? status;

  UserInfo({
    required this.empId,
    required this.empNo,
    required this.empName,
    required this.roleCode,
    required this.roleName,
    required this.permissions,
    this.phone,
    this.avatar,
    this.status,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      empId: json['empId'] as int,
      empNo: json['empNo'] as String,
      empName: json['empName'] as String,
      roleCode: json['roleCode'] as String,
      roleName: json['roleName'] as String,
      permissions:
          (json['permissions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      phone: json['phone'] as String?,
      avatar: json['avatar'] as String?,
      status: json['status'] as int?,
    );
  }
}

class Employee {
  final int empId;
  final String empNo;
  final String empName;
  final int roleId;
  final String? phone;
  final String? avatar;
  final int status;
  final String? lastLoginAt;
  final String createdAt;
  final String roleName;
  final String roleCode;

  Employee({
    required this.empId,
    required this.empNo,
    required this.empName,
    required this.roleId,
    this.phone,
    this.avatar,
    required this.status,
    this.lastLoginAt,
    required this.createdAt,
    required this.roleName,
    required this.roleCode,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      empId: json['emp_id'] as int,
      empNo: json['emp_no'] as String,
      empName: json['emp_name'] as String,
      roleId: json['role_id'] as int,
      phone: json['phone'] as String?,
      avatar: json['avatar'] as String?,
      status: json['status'] as int,
      lastLoginAt: json['last_login_at'] as String?,
      createdAt: json['created_at'] as String,
      roleName: json['role_name'] as String? ?? '',
      roleCode: json['role_code'] as String? ?? '',
    );
  }
}

class Role {
  final int roleId;
  final String roleCode;
  final String roleName;
  final List<String> permissions;
  final String? description;
  final int isSystem;

  Role({
    required this.roleId,
    required this.roleCode,
    required this.roleName,
    required this.permissions,
    this.description,
    required this.isSystem,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      roleId: json['role_id'] as int,
      roleCode: json['role_code'] as String,
      roleName: json['role_name'] as String,
      permissions:
          (json['permissions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      description: json['description'] as String?,
      isSystem: json['is_system'] as int? ?? 0,
    );
  }
}

class Customer {
  final int customerId;
  final String customerCode;
  final String customerName;
  final String? phone;
  final int gender;
  final String? birthday;
  final int? vipId;
  final double cardBalance;
  final double giftBalance;
  final double totalBalance;
  final double totalConsume;
  final double totalRecharge;
  final int points;
  final int? assignedEmpId;
  final String? source;
  final String? tags;
  final String? remark;
  final int status;
  final int visitCount;
  final String createdAt;
  final String? vipName;
  final double? projectDiscount;
  final double? packageDiscount;

  Customer({
    required this.customerId,
    required this.customerCode,
    required this.customerName,
    this.phone,
    required this.gender,
    this.birthday,
    this.vipId,
    required this.cardBalance,
    required this.giftBalance,
    required this.totalBalance,
    required this.totalConsume,
    required this.totalRecharge,
    required this.points,
    this.assignedEmpId,
    this.source,
    this.tags,
    this.remark,
    required this.status,
    required this.visitCount,
    required this.createdAt,
    this.vipName,
    this.projectDiscount,
    this.packageDiscount,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      customerId: json['customer_id'] as int,
      customerCode: json['customer_code'] as String,
      customerName: json['customer_name'] as String,
      phone: json['phone'] as String?,
      gender: json['gender'] as int? ?? 0,
      birthday: json['birthday'] as String?,
      vipId: json['vip_id'] as int?,
      cardBalance: (json['card_balance'] as num?)?.toDouble() ?? 0.0,
      giftBalance: (json['gift_balance'] as num?)?.toDouble() ?? 0.0,
      totalBalance: (json['total_balance'] as num?)?.toDouble() ?? 0.0,
      totalConsume: (json['total_consume'] as num?)?.toDouble() ?? 0.0,
      totalRecharge: (json['total_recharge'] as num?)?.toDouble() ?? 0.0,
      points: json['points'] as int? ?? 0,
      assignedEmpId: json['assigned_emp_id'] as int?,
      source: json['source'] as String?,
      tags: json['tags'] as String?,
      remark: json['remark'] as String?,
      status: json['status'] as int? ?? 1,
      visitCount: json['visit_count'] as int? ?? 0,
      createdAt: json['created_at'] as String,
      vipName: json['vip_name'] as String?,
      projectDiscount: (json['project_discount'] as num?)?.toDouble(),
      packageDiscount: (json['package_discount'] as num?)?.toDouble(),
    );
  }
}

class Project {
  final int projectId;
  final String? projectCode;
  final String projectName;
  final int? categoryId;
  final String? description;
  final int standardTime;
  final double costPrice;
  final double standardPrice;
  final String? materialsJson;
  final int status;
  final String? remark;
  final String createdAt;
  final String? categoryName;
  final List<MaterialUsage>? materials;

  Project({
    required this.projectId,
    this.projectCode,
    required this.projectName,
    this.categoryId,
    this.description,
    required this.standardTime,
    required this.costPrice,
    required this.standardPrice,
    this.materialsJson,
    required this.status,
    this.remark,
    required this.createdAt,
    this.categoryName,
    this.materials,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      projectId: json['project_id'] as int,
      projectCode: json['project_code'] as String?,
      projectName: json['project_name'] as String,
      categoryId: json['category_id'] as int?,
      description: json['description'] as String?,
      standardTime: json['standard_time'] as int? ?? 60,
      costPrice: (json['cost_price'] as num?)?.toDouble() ?? 0.0,
      standardPrice: (json['standard_price'] as num?)?.toDouble() ?? 0.0,
      materialsJson: json['materials_json'] as String?,
      status: json['status'] as int? ?? 1,
      remark: json['remark'] as String?,
      createdAt: json['created_at'] as String,
      categoryName: json['category_name'] as String?,
      materials: (json['materials'] as List<dynamic>?)
          ?.map((e) => MaterialUsage.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MaterialUsage {
  final int materialId;
  final String? materialCode;
  final String? materialName;
  final String? specification;
  final String? unit;
  final double? quantity;

  MaterialUsage({
    required this.materialId,
    this.materialCode,
    this.materialName,
    this.specification,
    this.unit,
    this.quantity,
  });

  factory MaterialUsage.fromJson(Map<String, dynamic> json) {
    return MaterialUsage(
      materialId: json['material_id'] as int,
      materialCode: json['material_code'] as String?,
      materialName: json['material_name'] as String?,
      specification: json['specification'] as String?,
      unit: json['unit'] as String?,
      quantity: (json['quantity'] as num?)?.toDouble(),
    );
  }
}

class Package {
  final int packageId;
  final String? packageCode;
  final String packageName;
  final int? categoryId;
  final int packageType;
  final double originalPrice;
  final double packageDiscount;
  final int? validityDays;
  final String? contentJson;
  final int isActive;
  final String? remark;
  final String createdAt;
  final String? categoryName;
  final List<PackageProject>? projects;

  Package({
    required this.packageId,
    this.packageCode,
    required this.packageName,
    this.categoryId,
    required this.packageType,
    required this.originalPrice,
    required this.packageDiscount,
    this.validityDays,
    this.contentJson,
    required this.isActive,
    this.remark,
    required this.createdAt,
    this.categoryName,
    this.projects,
  });

  factory Package.fromJson(Map<String, dynamic> json) {
    return Package(
      packageId: json['package_id'] as int,
      packageCode: json['package_code'] as String?,
      packageName: json['package_name'] as String,
      categoryId: json['category_id'] as int?,
      packageType: json['package_type'] as int? ?? 1,
      originalPrice: (json['original_price'] as num?)?.toDouble() ?? 0.0,
      packageDiscount: (json['package_discount'] as num?)?.toDouble() ?? 100.0,
      validityDays: json['validity_days'] as int?,
      contentJson: json['content_json'] as String?,
      isActive: json['is_active'] as int? ?? 1,
      remark: json['remark'] as String?,
      createdAt: json['created_at'] as String,
      categoryName: json['category_name'] as String?,
      projects: (json['projects'] as List<dynamic>?)
          ?.map((e) => PackageProject.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PackageProject {
  final int projectId;
  final String? projectCode;
  final String? projectName;
  final double? standardPrice;
  final int? times;

  PackageProject({
    required this.projectId,
    this.projectCode,
    this.projectName,
    this.standardPrice,
    this.times,
  });

  factory PackageProject.fromJson(Map<String, dynamic> json) {
    return PackageProject(
      projectId: json['project_id'] as int,
      projectCode: json['project_code'] as String?,
      projectName: json['project_name'] as String?,
      standardPrice: (json['standard_price'] as num?)?.toDouble(),
      times: json['times'] as int?,
    );
  }
}

class PackageContent {
  final int usageType;
  final int? totalTimes;
  final int? maxSelect;
  final List<PackageContentItem>? items;

  PackageContent({
    required this.usageType,
    this.totalTimes,
    this.maxSelect,
    this.items,
  });

  factory PackageContent.fromJson(Map<String, dynamic> json) {
    return PackageContent(
      usageType: json['usage_type'] as int? ?? 1,
      totalTimes: json['total_times'] as int?,
      maxSelect: json['max_select'] as int?,
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => PackageContentItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PackageContentItem {
  final int projectId;
  final String? projectName;
  final int? times;

  PackageContentItem({required this.projectId, this.projectName, this.times});

  factory PackageContentItem.fromJson(Map<String, dynamic> json) {
    return PackageContentItem(
      projectId: json['project_id'] as int,
      projectName: json['project_name'] as String?,
      times: json['times'] as int?,
    );
  }
}

class Material {
  final int materialId;
  final String? materialCode;
  final String materialName;
  final int? categoryId;
  final String? categoryName;
  final String? specification;
  final String unit;
  final double availableQty;
  final double frozenQty;
  final double consumedQty;
  final double warningQty;
  final double? purchasePrice;
  final double? retailPrice;
  final String? supplier;
  final String? remark;
  final int status;

  Material({
    required this.materialId,
    this.materialCode,
    required this.materialName,
    this.categoryId,
    this.categoryName,
    this.specification,
    required this.unit,
    required this.availableQty,
    required this.frozenQty,
    required this.consumedQty,
    required this.warningQty,
    this.purchasePrice,
    this.retailPrice,
    this.supplier,
    this.remark,
    required this.status,
  });

  factory Material.fromJson(Map<String, dynamic> json) {
    return Material(
      materialId: json['material_id'] as int,
      materialCode: json['material_code'] as String?,
      materialName: json['material_name'] as String,
      categoryId: json['category_id'] as int?,
      categoryName: json['category_name'] as String?,
      specification: json['specification'] as String?,
      unit: json['unit'] as String? ?? '个',
      availableQty: (json['available_qty'] as num?)?.toDouble() ?? 0.0,
      frozenQty: (json['frozen_qty'] as num?)?.toDouble() ?? 0.0,
      consumedQty: (json['consumed_qty'] as num?)?.toDouble() ?? 0.0,
      warningQty: (json['warning_qty'] as num?)?.toDouble() ?? 0.0,
      purchasePrice: (json['purchase_price'] as num?)?.toDouble(),
      retailPrice: (json['retail_price'] as num?)?.toDouble(),
      supplier: json['supplier'] as String?,
      remark: json['remark'] as String?,
      status: json['status'] as int? ?? 1,
    );
  }

  bool get isWarning => availableQty <= warningQty && warningQty > 0;
}

class Order {
  final int orderId;
  final String orderNo;
  final int customerId;
  final int creatorId;
  final int? operatorId;
  final int orderType;
  final double originalAmount;
  final double discountAmount;
  final double actualAmount;
  final double useCardAmount;
  final double useGiftAmount;
  final double useCashAmount;
  final int orderStatus;
  final String? remark;
  final String createdAt;
  final String? settledAt;
  final String? customerName;
  final String? phoneMasked;
  final String? creatorName;
  final List<OrderItem>? items;
  final List<MaterialUsage>? materialUsages;

  Order({
    required this.orderId,
    required this.orderNo,
    required this.customerId,
    required this.creatorId,
    this.operatorId,
    required this.orderType,
    required this.originalAmount,
    required this.discountAmount,
    required this.actualAmount,
    required this.useCardAmount,
    required this.useGiftAmount,
    required this.useCashAmount,
    required this.orderStatus,
    this.remark,
    required this.createdAt,
    this.settledAt,
    this.customerName,
    this.phoneMasked,
    this.creatorName,
    this.items,
    this.materialUsages,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      orderId: json['order_id'] as int,
      orderNo: json['order_no'] as String,
      customerId: json['customer_id'] as int,
      creatorId: json['creator_id'] as int,
      operatorId: json['operator_id'] as int?,
      orderType: json['order_type'] as int? ?? 1,
      originalAmount: (json['original_amount'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0.0,
      actualAmount: (json['actual_amount'] as num?)?.toDouble() ?? 0.0,
      useCardAmount: (json['use_card_amount'] as num?)?.toDouble() ?? 0.0,
      useGiftAmount: (json['use_gift_amount'] as num?)?.toDouble() ?? 0.0,
      useCashAmount: (json['use_cash_amount'] as num?)?.toDouble() ?? 0.0,
      orderStatus: json['order_status'] as int? ?? 1,
      remark: json['remark'] as String?,
      createdAt: json['created_at'] as String,
      settledAt: json['settled_at'] as String?,
      customerName: json['customer_name'] as String?,
      phoneMasked: json['phone_masked'] as String?,
      creatorName: json['creator_name'] as String?,
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      materialUsages: (json['materialUsages'] as List<dynamic>?)
          ?.map((e) => MaterialUsage.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class OrderItem {
  final int? itemId;
  final int itemType;
  final int? projectId;
  final String? projectName;
  final int? purchaseId;
  final String? packageName;
  final int quantity;
  final double unitPrice;
  final int discountRate;
  final double actualSubtotal;
  final int? technicianId;
  final String? technicianName;
  final String? packageContentJson;
  final List<int>? selectedProjectIds;

  OrderItem({
    this.itemId,
    required this.itemType,
    this.projectId,
    this.projectName,
    this.purchaseId,
    this.packageName,
    required this.quantity,
    required this.unitPrice,
    required this.discountRate,
    required this.actualSubtotal,
    this.technicianId,
    this.technicianName,
    this.packageContentJson,
    this.selectedProjectIds,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      itemId: json['item_id'] as int?,
      itemType: json['item_type'] as int,
      projectId: json['project_id'] as int?,
      projectName: json['project_name'] as String?,
      purchaseId: json['purchase_id'] as int?,
      packageName: json['package_name'] as String?,
      quantity: json['quantity'] as int? ?? 1,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
      discountRate: json['discount_rate'] as int? ?? 100,
      actualSubtotal: (json['actual_subtotal'] as num?)?.toDouble() ?? 0.0,
      technicianId: json['technician_id'] as int?,
      technicianName: json['technician_name'] as String?,
      packageContentJson: json['package_content_json'] as String?,
      selectedProjectIds: (json['selected_project_ids'] as List<dynamic>?)
          ?.map((e) => e as int)
          .toList(),
    );
  }
}

class Recharge {
  final int rechargeId;
  final String rechargeNo;
  final int customerId;
  final String customerName;
  final double rechargeAmount;
  final double giftAmount;
  final String paymentMethod;
  final String? operatorName;
  final String createdAt;
  final String? remark;

  Recharge({
    required this.rechargeId,
    required this.rechargeNo,
    required this.customerId,
    required this.customerName,
    required this.rechargeAmount,
    required this.giftAmount,
    required this.paymentMethod,
    this.operatorName,
    required this.createdAt,
    this.remark,
  });

  factory Recharge.fromJson(Map<String, dynamic> json) {
    return Recharge(
      rechargeId: json['recharge_id'] as int,
      rechargeNo: json['recharge_no'] as String,
      customerId: json['customer_id'] as int,
      customerName: json['customer_name'] as String? ?? '',
      rechargeAmount: (json['recharge_amount'] as num?)?.toDouble() ?? 0.0,
      giftAmount: (json['gift_amount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: json['payment_method'] as String? ?? 'cash',
      operatorName: json['operator_name'] as String?,
      createdAt: json['created_at'] as String,
      remark: json['remark'] as String?,
    );
  }
}

class VipLevel {
  final int id;
  final String name;
  final double discount;
  final int minPoints;
  final String? description;

  VipLevel({
    required this.id,
    required this.name,
    required this.discount,
    required this.minPoints,
    this.description,
  });

  factory VipLevel.fromJson(Map<String, dynamic> json) {
    return VipLevel(
      id: json['id'] as int? ?? json['vip_id'] as int? ?? 0,
      name: json['name'] as String? ?? json['vip_name'] as String? ?? '',
      discount:
          (json['discount'] as num?)?.toDouble() ??
          (json['project_discount'] as num?)?.toDouble() ??
          1.0,
      minPoints:
          json['minPoints'] as int? ?? json['upgrade_threshold'] as int? ?? 0,
      description: json['description'] as String?,
    );
  }
}

class StoreConfig {
  final int configId;
  final String storeName;
  final String? storeAddress;
  final String? storePhone;
  final String? businessHours;
  final int autoBackupEnabled;
  final int autoBackupInterval;

  StoreConfig({
    required this.configId,
    required this.storeName,
    this.storeAddress,
    this.storePhone,
    this.businessHours,
    required this.autoBackupEnabled,
    required this.autoBackupInterval,
  });

  factory StoreConfig.fromJson(Map<String, dynamic> json) {
    return StoreConfig(
      configId: json['config_id'] as int? ?? 1,
      storeName: json['store_name'] as String? ?? '美容店',
      storeAddress: json['store_address'] as String?,
      storePhone: json['store_phone'] as String?,
      businessHours: json['business_hours'] as String?,
      autoBackupEnabled: json['auto_backup_enabled'] as int? ?? 0,
      autoBackupInterval: json['auto_backup_interval'] as int? ?? 7,
    );
  }
}

class CustomerPackage {
  final int purchaseId;
  final int customerId;
  final String customerName;
  final int packageId;
  final String packageName;
  final int packageType;
  final double purchasePrice;
  final double remainingBalance;
  final int remainingTimes;
  final String? expireDate;
  final int status;
  final String? packageContentJson;
  final String createdAt;

  CustomerPackage({
    required this.purchaseId,
    required this.customerId,
    required this.customerName,
    required this.packageId,
    required this.packageName,
    required this.packageType,
    required this.purchasePrice,
    required this.remainingBalance,
    required this.remainingTimes,
    this.expireDate,
    required this.status,
    this.packageContentJson,
    required this.createdAt,
  });

  factory CustomerPackage.fromJson(Map<String, dynamic> json) {
    return CustomerPackage(
      purchaseId: json['purchase_id'] as int,
      customerId: json['customer_id'] as int,
      customerName: json['customer_name'] as String? ?? '',
      packageId: json['package_id'] as int,
      packageName: json['package_name'] as String,
      packageType: json['package_type'] as int? ?? 1,
      purchasePrice: (json['purchase_price'] as num?)?.toDouble() ?? 0.0,
      remainingBalance: (json['remaining_balance'] as num?)?.toDouble() ?? 0.0,
      remainingTimes: json['remaining_times'] as int? ?? 0,
      expireDate: json['expire_date'] as String?,
      status: json['status'] as int? ?? 1,
      packageContentJson: json['package_content_json'] as String?,
      createdAt: json['created_at'] as String,
    );
  }

  PackageContent? parsedContent() {
    if (packageContentJson == null) return null;
    try {
      final str = packageContentJson!;
      if (str.startsWith('{') && str.endsWith('}')) {
        return PackageContent.fromJson(jsonDecode(str) as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}

class DashboardData {
  final double todayRevenue;
  final int todayOrders;
  final double todayRecharges;
  final int todayNewCustomers;
  final int hungOrders;
  final int stockWarnings;
  final int totalCustomers;
  final int totalActivePackages;
  final Map<String, double>? itemTypeStats;
  final List<TopProject> topProjects;
  final List<TopCustomer> topCustomers;
  final List<Order> recentOrders;
  final List<ExpiringPackage> expiringPackages;

  DashboardData({
    required this.todayRevenue,
    required this.todayOrders,
    required this.todayRecharges,
    required this.todayNewCustomers,
    required this.hungOrders,
    required this.stockWarnings,
    required this.totalCustomers,
    required this.totalActivePackages,
    this.itemTypeStats,
    required this.topProjects,
    required this.topCustomers,
    required this.recentOrders,
    required this.expiringPackages,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      todayRevenue: (json['todayRevenue'] as num?)?.toDouble() ?? 0.0,
      todayOrders: json['todayOrders'] as int? ?? 0,
      todayRecharges: (json['todayRecharges'] as num?)?.toDouble() ?? 0.0,
      todayNewCustomers: json['todayNewCustomers'] as int? ?? 0,
      hungOrders: json['hungOrders'] as int? ?? 0,
      stockWarnings: json['stockWarnings'] as int? ?? 0,
      totalCustomers: json['totalCustomers'] as int? ?? 0,
      totalActivePackages: json['totalActivePackages'] as int? ?? 0,
      itemTypeStats: (json['itemTypeStats'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
      topProjects:
          (json['topProjects'] as List<dynamic>?)
              ?.map((e) => TopProject.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      topCustomers:
          (json['topCustomers'] as List<dynamic>?)
              ?.map((e) => TopCustomer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      recentOrders:
          (json['recentOrders'] as List<dynamic>?)
              ?.map((e) => Order.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      expiringPackages:
          (json['expiringPackages'] as List<dynamic>?)
              ?.map((e) => ExpiringPackage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class TopProject {
  final int projectId;
  final String projectName;
  final int cnt;

  TopProject({
    required this.projectId,
    required this.projectName,
    required this.cnt,
  });

  factory TopProject.fromJson(Map<String, dynamic> json) {
    return TopProject(
      projectId: json['project_id'] as int,
      projectName: json['project_name'] as String,
      cnt: json['cnt'] as int? ?? 0,
    );
  }
}

class TopCustomer {
  final int customerId;
  final String customerName;
  final double totalConsume;
  final int orderCount;

  TopCustomer({
    required this.customerId,
    required this.customerName,
    required this.totalConsume,
    required this.orderCount,
  });

  factory TopCustomer.fromJson(Map<String, dynamic> json) {
    return TopCustomer(
      customerId: json['customer_id'] as int,
      customerName: json['customer_name'] as String,
      totalConsume: (json['total_consume'] as num?)?.toDouble() ?? 0.0,
      orderCount: json['order_count'] as int? ?? 0,
    );
  }
}

class ExpiringPackage {
  final int purchaseId;
  final int customerId;
  final String customerName;
  final String packageName;
  final String expireDate;

  ExpiringPackage({
    required this.purchaseId,
    required this.customerId,
    required this.customerName,
    required this.packageName,
    required this.expireDate,
  });

  factory ExpiringPackage.fromJson(Map<String, dynamic> json) {
    return ExpiringPackage(
      purchaseId: json['purchase_id'] as int,
      customerId: json['customer_id'] as int,
      customerName: json['customer_name'] as String,
      packageName: json['package_name'] as String,
      expireDate: json['expire_date'] as String,
    );
  }
}

class Category {
  final int categoryId;
  final String categoryName;
  final int sortOrder;

  Category({
    required this.categoryId,
    required this.categoryName,
    required this.sortOrder,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['category_id'] as int,
      categoryName: json['category_name'] as String,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }
}

class Backup {
  final int id;
  final String name;
  final String size;
  final String? createdAt;
  final String type;

  Backup({
    required this.id,
    required this.name,
    required this.size,
    this.createdAt,
    required this.type,
  });

  factory Backup.fromJson(Map<String, dynamic> json) {
    return Backup(
      id: json['id'] as int? ?? json['backup_id'] as int? ?? 0,
      name: json['name'] as String? ?? json['backup_no'] as String? ?? '',
      size:
          json['size'] as String? ??
          json['formatted_size'] as String? ??
          '0 MB',
      createdAt:
          json['createdAt'] as String? ?? json['created_at'] as String? ?? '',
      type:
          json['type'] as String? ??
          (json['backup_type'] == 1 ? 'auto' : 'manual'),
    );
  }
}

class LogEntry {
  final int id;
  final String action;
  final String module;
  final String description;
  final String operator;
  final String ip;
  final String? createdAt;

  LogEntry({
    required this.id,
    required this.action,
    required this.module,
    required this.description,
    required this.operator,
    required this.ip,
    this.createdAt,
  });

  factory LogEntry.fromJson(Map<String, dynamic> json) {
    return LogEntry(
      id: json['id'] as int? ?? json['log_id'] as int? ?? 0,
      action: json['action'] as String? ?? json['action_type'] as String? ?? '',
      module: json['module'] as String? ?? '',
      description:
          json['description'] as String? ?? json['detail'] as String? ?? '',
      operator:
          json['operator'] as String? ?? json['operator_name'] as String? ?? '',
      ip: json['ip'] as String? ?? json['ip_address'] as String? ?? '',
      createdAt:
          json['createdAt'] as String? ?? json['created_at'] as String? ?? '',
    );
  }
}
