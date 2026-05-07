import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsHelper {
  // مفاتيح ثابتة لتخزين البيانات
  static const String _isLoggedInKey = "isLoggedIn";
  static const String _userRoleKey = "userRole";
  static const String _userUidKey = "userUid";

  /// حفظ بيانات الجلسة عند تسجيل الدخول الناجح
  static Future<void> saveUserSession(String uid, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_userUidKey, uid);
    await prefs.setString(_userRoleKey, role);
  }

  /// فحص هل المستخدم مسجل دخول أم لا (يستخدم في ملف main.dart)
  static Future<bool> isUserLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  /// جلب رتبة المستخدم المحفوظة لتوجيهه للصفحة الصحيحة فوراً
  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userRoleKey);
  }

  /// مسح البيانات عند تسجيل الخروج
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
