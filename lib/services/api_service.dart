import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000';
  String? _token;

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Map<String, String> get _headers {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    } else {
      throw ApiException(
        body['message'] as String? ?? '请求失败',
        response.statusCode,
      );
    }
  }

  Future<LoginResponse> login(String empNo, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: _headers,
      body: jsonEncode({'empNo': empNo, 'password': password}),
    );
    final body = await _handleResponse(response);
    await saveToken(body['data']['token'] as String);
    return LoginResponse.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await http.post(Uri.parse('$baseUrl/api/auth/logout'), headers: _headers);
    } finally {
      await clearToken();
    }
  }

  Future<DashboardData> getDashboard() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/stats/dashboard'),
      headers: _headers,
    );
    final body = await _handleResponse(response);
    return DashboardData.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> getEmployeeList({
    int page = 1,
    int pageSize = 20,
    String? keyword,
    int? status,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };
    if (keyword != null && keyword.isNotEmpty) params['keyword'] = keyword;
    if (status != null) params['status'] = status.toString();

    final uri = Uri.parse(
      '$baseUrl/api/employee/list',
    ).replace(queryParameters: params);
    final response = await http.get(uri, headers: _headers);
    final body = await _handleResponse(response);
    return {
      'list': (body['data']['list'] as List)
          .map((e) => Employee.fromJson(e as Map<String, dynamic>))
          .toList(),
      'total': body['data']['total'] as int,
    };
  }

  Future<Employee> createEmployee(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/employee'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Employee.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Employee> updateEmployee(int empId, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/employee/$empId'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Employee.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> deleteEmployee(int empId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/employee/$empId'),
      headers: _headers,
    );
    await _handleResponse(response);
  }

  Future<List<Role>> getRoleList() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/role/list'),
      headers: _headers,
    );
    final body = await _handleResponse(response);
    return (body['data'] as List)
        .map((e) => Role.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Role> createRole(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/role'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Role.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Role> updateRole(int roleId, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/role/$roleId'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Role.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> deleteRole(int roleId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/role/$roleId'),
      headers: _headers,
    );
    await _handleResponse(response);
  }

  Future<Map<String, dynamic>> getCustomerList({
    int page = 1,
    int pageSize = 20,
    String? keyword,
    int? vipId,
    int? status,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };
    if (keyword != null && keyword.isNotEmpty) params['keyword'] = keyword;
    if (vipId != null) params['vipId'] = vipId.toString();
    if (status != null) params['status'] = status.toString();

    final uri = Uri.parse(
      '$baseUrl/api/customer/list',
    ).replace(queryParameters: params);
    final response = await http.get(uri, headers: _headers);
    final body = await _handleResponse(response);
    return {
      'list': (body['data']['list'] as List)
          .map((e) => Customer.fromJson(e as Map<String, dynamic>))
          .toList(),
      'total': body['data']['total'] as int,
    };
  }

  Future<Customer> createCustomer(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/customer'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Customer.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Customer> updateCustomer(
    int customerId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/customer/$customerId'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Customer.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Customer> getCustomerDetail(int customerId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/customer/$customerId'),
      headers: _headers,
    );
    final body = await _handleResponse(response);
    return Customer.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<List<CustomerPackage>> getCustomerPackages(int customerId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/customer/$customerId/packages'),
      headers: _headers,
    );
    final body = await _handleResponse(response);
    return (body['data'] as List)
        .map((e) => CustomerPackage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> getProjectList({
    int page = 1,
    int pageSize = 20,
    String? keyword,
    int? categoryId,
    int? status,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };
    if (keyword != null && keyword.isNotEmpty) params['keyword'] = keyword;
    if (categoryId != null) params['categoryId'] = categoryId.toString();
    if (status != null) params['status'] = status.toString();

    final uri = Uri.parse(
      '$baseUrl/api/project/list',
    ).replace(queryParameters: params);
    final response = await http.get(uri, headers: _headers);
    final body = await _handleResponse(response);
    return {
      'list': (body['data']['list'] as List)
          .map((e) => Project.fromJson(e as Map<String, dynamic>))
          .toList(),
      'total': body['data']['total'] as int,
    };
  }

  Future<Project> createProject(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/project'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Project.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Project> updateProject(
    int projectId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/project/$projectId'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Project.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> deleteProject(int projectId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/project/$projectId'),
      headers: _headers,
    );
    await _handleResponse(response);
  }

  Future<List<Category>> getProjectCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/project/categories'),
      headers: _headers,
    );
    final body = await _handleResponse(response);
    return (body['data'] as List)
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> getPackageList({
    int page = 1,
    int pageSize = 20,
    String? keyword,
    int? categoryId,
    int? status,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };
    if (keyword != null && keyword.isNotEmpty) params['keyword'] = keyword;
    if (categoryId != null) params['categoryId'] = categoryId.toString();
    if (status != null) params['status'] = status.toString();

    final uri = Uri.parse(
      '$baseUrl/api/package/list',
    ).replace(queryParameters: params);
    final response = await http.get(uri, headers: _headers);
    final body = await _handleResponse(response);
    return {
      'list': (body['data']['list'] as List)
          .map((e) => Package.fromJson(e as Map<String, dynamic>))
          .toList(),
      'total': body['data']['total'] as int,
    };
  }

  Future<Package> createPackage(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/package'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Package.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Package> updatePackage(
    int packageId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/package/$packageId'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Package.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> deletePackage(int packageId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/package/$packageId'),
      headers: _headers,
    );
    await _handleResponse(response);
  }

  Future<List<Category>> getPackageCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/package/categories'),
      headers: _headers,
    );
    final body = await _handleResponse(response);
    return (body['data'] as List)
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> getMaterialList({
    int page = 1,
    int pageSize = 20,
    String? keyword,
    int? categoryId,
    int? status,
    int? warningOnly,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };
    if (keyword != null && keyword.isNotEmpty) params['keyword'] = keyword;
    if (categoryId != null) params['categoryId'] = categoryId.toString();
    if (status != null) params['status'] = status.toString();
    if (warningOnly != null) params['warningOnly'] = warningOnly.toString();

    final uri = Uri.parse(
      '$baseUrl/api/material/list',
    ).replace(queryParameters: params);
    final response = await http.get(uri, headers: _headers);
    final body = await _handleResponse(response);
    return {
      'list': (body['data']['list'] as List)
          .map((e) => Material.fromJson(e as Map<String, dynamic>))
          .toList(),
      'total': body['data']['total'] as int,
    };
  }

  Future<Material> createMaterial(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/material'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Material.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Material> updateMaterial(
    int materialId,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/material/$materialId'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Material.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> deleteMaterial(int materialId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/material/$materialId'),
      headers: _headers,
    );
    await _handleResponse(response);
  }

  Future<Map<String, dynamic>> getMaterialCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/material/categories'),
      headers: _headers,
    );
    final body = await _handleResponse(response);
    return body['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getOrderList({
    int page = 1,
    int pageSize = 20,
    String? keyword,
    int? customerId,
    int? orderType,
    int? orderStatus,
    String? startDate,
    String? endDate,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };
    if (keyword != null && keyword.isNotEmpty) params['keyword'] = keyword;
    if (customerId != null) params['customerId'] = customerId.toString();
    if (orderType != null) params['orderType'] = orderType.toString();
    if (orderStatus != null) params['orderStatus'] = orderStatus.toString();
    if (startDate != null) params['startDate'] = startDate;
    if (endDate != null) params['endDate'] = endDate;

    final uri = Uri.parse(
      '$baseUrl/api/order/list',
    ).replace(queryParameters: params);
    final response = await http.get(uri, headers: _headers);
    final body = await _handleResponse(response);
    return {
      'list': (body['data']['list'] as List)
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList(),
      'total': body['data']['total'] as int,
    };
  }

  Future<Order> createOrder(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/order'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Order.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Order> updateOrderStatus(int orderId, int status) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/order/$orderId/status'),
      headers: _headers,
      body: jsonEncode({'status': status}),
    );
    final body = await _handleResponse(response);
    return Order.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Order> getOrderDetail(int orderId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/order/$orderId'),
      headers: _headers,
    );
    final body = await _handleResponse(response);
    return Order.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> getRechargeList({
    int page = 1,
    int pageSize = 20,
    String? keyword,
    int? customerId,
    String? startDate,
    String? endDate,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };
    if (keyword != null && keyword.isNotEmpty) params['keyword'] = keyword;
    if (customerId != null) params['customerId'] = customerId.toString();
    if (startDate != null) params['startDate'] = startDate;
    if (endDate != null) params['endDate'] = endDate;

    final uri = Uri.parse(
      '$baseUrl/api/recharge/list',
    ).replace(queryParameters: params);
    final response = await http.get(uri, headers: _headers);
    final body = await _handleResponse(response);
    return {
      'list': (body['data']['list'] as List)
          .map((e) => Recharge.fromJson(e as Map<String, dynamic>))
          .toList(),
      'total': body['data']['total'] as int,
    };
  }

  Future<Recharge> createRecharge(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/recharge'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return Recharge.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<List<VipLevel>> getVipLevels() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/vip/list'),
      headers: _headers,
    );
    final body = await _handleResponse(response);
    return (body['data'] as List? ?? [])
        .map((e) => VipLevel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createVipLevel(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/vip'),
      headers: _headers,
      body: jsonEncode(data),
    );
    await _handleResponse(response);
  }

  Future<void> updateVipLevel(int vipId, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/vip/$vipId'),
      headers: _headers,
      body: jsonEncode(data),
    );
    await _handleResponse(response);
  }

  Future<void> deleteVipLevel(int vipId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/vip/$vipId'),
      headers: _headers,
    );
    await _handleResponse(response);
  }

  Future<StoreConfig> getStoreConfig() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/store/config'),
      headers: _headers,
    );
    final body = await _handleResponse(response);
    return StoreConfig.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<StoreConfig> updateStoreConfig(Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/store/config'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final body = await _handleResponse(response);
    return StoreConfig.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> getBackups({
    int page = 1,
    int pageSize = 20,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };
    final uri = Uri.parse(
      '$baseUrl/api/backup/list',
    ).replace(queryParameters: params);
    final response = await http.get(uri, headers: _headers);
    final body = await _handleResponse(response);
    return {
      'list': (body['data']['list'] as List? ?? [])
          .map((e) => Backup.fromJson(e as Map<String, dynamic>))
          .toList(),
      'total': body['data']['total'] as int? ?? 0,
    };
  }

  Future<Backup> createBackup() async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/backup'),
      headers: _headers,
    );
    final body = await _handleResponse(response);
    return Backup.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> restoreBackup(int backupId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/backup/$backupId/restore'),
      headers: _headers,
    );
    await _handleResponse(response);
  }

  Future<String> downloadBackup(int backupId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/backup/$backupId/download'),
      headers: _headers,
    );
    await _handleResponse(response);
    return response.body;
  }

  Future<void> deleteBackup(int backupId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/backup/$backupId'),
      headers: _headers,
    );
    await _handleResponse(response);
  }

  Future<Map<String, dynamic>> getLogList({
    int page = 1,
    int pageSize = 20,
    String? module,
    String? actionType,
    String? operatorName,
    String? startDate,
    String? endDate,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };
    if (module != null && module.isNotEmpty) params['module'] = module;
    if (actionType != null && actionType.isNotEmpty)
      params['actionType'] = actionType;
    if (operatorName != null && operatorName.isNotEmpty)
      params['operatorName'] = operatorName;
    if (startDate != null) params['startDate'] = startDate;
    if (endDate != null) params['endDate'] = endDate;

    final uri = Uri.parse(
      '$baseUrl/api/log/list',
    ).replace(queryParameters: params);
    final response = await http.get(uri, headers: _headers);
    final body = await _handleResponse(response);
    return {
      'list': (body['data']['list'] as List? ?? [])
          .map((e) => LogEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      'total': body['data']['total'] as int? ?? 0,
      'totalPages': body['data']['totalPages'] as int? ?? 1,
    };
  }

  Future<ApiResponse> getLogs([Map<String, dynamic>? params]) async {
    try {
      final queryParams = <String, String>{};
      if (params != null) {
        params.forEach((key, value) {
          if (value != null) {
            queryParams[key] = value.toString();
          }
        });
      }
      final uri = Uri.parse(
        '$baseUrl/api/log/list',
      ).replace(queryParameters: queryParams.isEmpty ? null : queryParams);
      final response = await http.get(uri, headers: _headers);
      final body = await _handleResponse(response);
      return ApiResponse(
        code: response.statusCode,
        data: body['data'],
        message: body['message'] as String? ?? '',
      );
    } catch (e) {
      return ApiResponse(code: 500, data: null, message: e.toString());
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}
