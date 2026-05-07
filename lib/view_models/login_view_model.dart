import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../utils/shared_prefs_helper.dart';
import 'package:school_app/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // دالة تسجيل الدخول وتنفيذ الشروط الـ 8
  Future<void> login(
      String email, String password, BuildContext context) async {
    _setLoading(true);

    try {
      // 1. محاولة تسجيل الدخول عبر فايربيس
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      String uid = userCredential.user!.uid;

      // 2. جلب بيانات المستخدم (الرتبة) من Firestore
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (userDoc.exists) {
        UserModel userModel =
            UserModel.fromMap(userDoc.data() as Map<String, dynamic>);
        String role = userModel.role;

        // حفظ البريد الإلكتروني لاستخدامه في الإكمال التلقائي لاحقاً
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('saved_email', email.trim());

        // 3. حفظ حالة الدخول والـ Role في الجهاز (طلبك الخاص بالدخول التلقائي)
        await SharedPrefsHelper.saveUserSession(uid, role);

        // 4. تنفيذ الشروط الـ 8 للتوجيه (Routing Logic)
        if (!context.mounted) return;
        _handleRouting(context, email, userModel);
      }
    } catch (e) {
      if (!context.mounted) return;
      _showErrorSnackbar(context, "خطأ في تسجيل الدخول: ${e.toString()}");
    } finally {
      _setLoading(false);
    }
  }

  void _handleRouting(BuildContext context, String email, UserModel user) {
    // الشرط (1): الإيميل الخاص بالـ Super Admin
    if (email == "kh2007elel@gmail.com") {
      Navigator.pushReplacementNamed(context, AppRoutes.superAdminScreen);
      return;
    }

    // فحص هل المستخدم جديد ويجب عليه تغيير كلمة المرور
    if (user.mustChangePassword) {
      Navigator.pushReplacementNamed(context, AppRoutes.changePassword);
      return;
    }

    // الشروط من (2) إلى (8) بناءً على الـ Role
    switch (user.role) {
      case 'super_admin':
        Navigator.pushReplacementNamed(context, AppRoutes.superAdmin);
        break;
      case 'admin':
        Navigator.pushReplacementNamed(context, AppRoutes.admin);
        break;
      case 'teacher':
        Navigator.pushReplacementNamed(context, AppRoutes.teacher);
        break;
      case 'staff':
        Navigator.pushReplacementNamed(context, AppRoutes.staff);
        break;
      case 'student':
        Navigator.pushReplacementNamed(context, AppRoutes.student);
        break;
      case 'supervisor':
        Navigator.pushReplacementNamed(context, AppRoutes.supervisor);
        break;
      case 'parent':
        Navigator.pushReplacementNamed(context, AppRoutes.parent);
        break;
      default:
        _showErrorSnackbar(context, "عذراً، رتبتك غير معرفة في النظام");
    }
  }

  // دوال مساعدة
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners(); // تنبيه الواجهة لتحديث الـ UI (إظهار دائرة التحميل)
  }

  void _showErrorSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
