import 'package:flutter/material.dart';
// استدعاء المكونات المشتركة من مجلد common
import '../../services/auth_service.dart';
import '../common/custom_button.dart';
import '../common/custom_textfield.dart';
import '../../app_routes.dart';
// استدعاء الألوان من utils

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // تعريف وحدات التحكم للنصوص
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // مفتاح النموذج للتحقق من الحقول
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // حالة التحميل لمزامنة الزر المخصص
  bool _isLoggingIn = false;

  // إنشاء نسخة من خدمة المصادقة
  final AuthService _authService = AuthService();

  // دالة معالجة تسجيل الدخول
  void _handleLogin() async {
    // 1. التأكد من صحة المدخلات (Validation)
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoggingIn = true);

    try {
      // 2. محاولة تسجيل الدخول عبر الخدمة
      var userData = await _authService.loginUser(
        _emailController.text,
        _passwordController.text,
      );

      if (userData != null) {
        String role = userData['role'];
        bool mustChangePassword = userData['mustChangePassword'] ?? false;

        // 3. التحقق مما إذا كان يجب تغيير كلمة المرور أولاً
        if (mustChangePassword) {
          if (!mounted) return;
          Navigator.pushReplacementNamed(context, AppRoutes.changePassword);
          return;
        }

        // 4. التوجيه بناءً على الصلاحية (Role)
        _navigateBasedOnRole(role);
      } else {
        _showError("فشل تسجيل الدخول: تأكد من الإيميل وكلمة المرور");
      }
    } catch (e) {
      _showError("حدث خطأ غير متوقع: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isLoggingIn = false);
    }
  }

  // دالة التوجيه الذكي
  void _navigateBasedOnRole(String role) {
    switch (role) {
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
        _showError("هذا الحساب لا يمتلك صلاحية دخول للنظام");
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // شعار المدرسة أو التطبيق
                  Image.asset(
                    'assets/images/logo.png',
                    height: 100,
                    width: 100,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "نظام إدارة المدارس الذكي",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 40),

                  // حاوية المدخلات
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black26,
                            blurRadius: 15,
                            offset: Offset(0, 10))
                      ],
                    ),
                    child: Column(
                      children: [
                        CustomTextField(
                          controller: _emailController,
                          label: "البريد الإلكتروني",
                          hint: "example@school.com",
                          prefixIcon: Icons.email_outlined,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "يرجى إدخال البريد الإلكتروني";
                            }
                            if (!value.contains('@')) {
                              return "صيغة البريد غير صحيحة";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          controller: _passwordController,
                          label: "كلمة المرور",
                          hint: "أدخل كلمة المرور الخاصة بك",
                          prefixIcon: Icons.lock_outline_rounded,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "يرجى إدخال كلمة المرور";
                            }
                            if (value.length < 6) {
                              return "كلمة المرور قصيرة جداً";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 35),
                        CustomButton(
                          text: "دخول النظام",
                          isLoading: _isLoggingIn,
                          onPressed: _handleLogin,
                          color: const Color(0xFF1A237E),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "نسيت كلمة المرور؟ اتصل بالإدارة",
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
