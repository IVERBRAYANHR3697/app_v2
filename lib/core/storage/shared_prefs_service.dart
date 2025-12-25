import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsService {
  static const _tokenKey = 'auth_token';
  static const _userIdKey = 'user_id';
  static const _userIdStaffKey = 'user_id_staff';
  static const _userNameKey = 'user_name';
  static const _userGradoKey = 'user_grado';
  static const _userRolKey = 'user_rol';
  static const _userDepartmentIdKey = 'user_department_id';
  static const _userDepartmentKey = 'user_department';
  static const _userStatusKey = 'user_status';
  static const _userChangePassKey = 'user_change_pass';

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> saveUserInfo({
    required String id,
    required String idStaff,
    required String name,
    required String grade,
    required String role,
    required String departmentId,
    required String department,
    required String status,
    required String changePassword,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, id);
    await prefs.setString(_userIdStaffKey, idStaff);
    await prefs.setString(_userNameKey, name);
    await prefs.setString(_userGradoKey, grade);
    await prefs.setString(_userRolKey, role);
    await prefs.setString(_userDepartmentIdKey, departmentId.toString());
    await prefs.setString(_userDepartmentKey, department);
    await prefs.setString(_userStatusKey, status);
    await prefs.setString(_userChangePassKey, changePassword);
  }

    Future<Map<String, String?>> getUserInfo() async {
      final prefs = await SharedPreferences.getInstance();
      return {
        'id': prefs.getString(_userIdKey),
        'id_staff': prefs.getString(_userIdStaffKey),
        'name': prefs.getString(_userNameKey),
        'grade': prefs.getString(_userGradoKey),
        'role': prefs.getString(_userRolKey),
        'department_id': prefs.getString(_userDepartmentIdKey),
        'department': prefs.getString(_userDepartmentKey),
        'status': prefs.getString(_userStatusKey),
        'changePassword': prefs.getString(_userChangePassKey), 
      };
    }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_userIdStaffKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userGradoKey);
    await prefs.remove(_userRolKey);
    await prefs.remove(_userDepartmentIdKey);
    await prefs.remove(_userDepartmentKey);
    await prefs.remove(_userStatusKey);
    await prefs.remove(_userChangePassKey);
  }
}
