import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';

class AuthProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _userInfo;

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get userInfo => _userInfo;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    if (_isLoggedIn) {
      final userData = prefs.getString('userInfo');
      if (userData != null) {
        // Parse stored user info
      }
    }
    notifyListeners();
  }

  Future<bool> login(String empNo, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final employees = await _db.query(
        'employees',
        where: 'emp_no = ?',
        whereArgs: [empNo],
        limit: 1,
      );

      if (employees.isEmpty) {
        _error = '员工编号不存在';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final employee = employees.first;
      _userInfo = {
        'id': employee['id'],
        'empNo': employee['emp_no'],
        'empName': employee['emp_name'],
        'roleId': employee['role_id'],
      };

      final roles = await _db.query(
        'roles',
        where: 'id = ?',
        whereArgs: [employee['role_id']],
        limit: 1,
      );

      if (roles.isNotEmpty) {
        _userInfo!['roleName'] = roles.first['role_name'];
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userInfo', _userInfo.toString());

      await _db.log('登录', '系统', '用户 $_userInfo 登录系统');

      _isLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = '登录失败: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _db.log('登出', '系统', '用户 $_userInfo 退出系统');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('userInfo');
    _isLoggedIn = false;
    _userInfo = null;
    notifyListeners();
  }
}
