import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app_routes.dart';

// استيراد الصفحات
import 'views/auth/login_view.dart';
import 'views/super_admin/super_admin_screen.dart';
import 'views/admin/admin_screen.dart';
import 'views/teacher/teacher_screen.dart';
import 'views/staff/staff_screen.dart';
import 'views/student/student_screen.dart';
import 'views/supervisor/supervisor_screen.dart';
import 'views/parent/parent_screen.dart';
import 'views/auth/force_change_password_screen.dart';

void main() async {
  // هذا السطر يضمن تهيئة روابط محرك فلاتر قبل تشغيل الفايربيس
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint("✅ تم الاتصال بسحابة فايربيس بنجاح");
  } catch (e) {
    debugPrint("❌ فشل الاتصال بفايربيس: $e");
  }

  runApp(const SchoolApp());
}

class SchoolApp extends StatelessWidget {
  const SchoolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // إجبار التطبيق على استخدام اتجاه اليمين لليسار ليدعم اللغة العربية بشكل صحيح
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      title: 'نظام إدارة المدارس الذكي',
      theme: ThemeData(
        primaryColor: const Color(0xFF1A237E),
        // نصيحة: إذا لم تضف خط Cairo في pubspec.yaml، سيظهر خطأ في التصميم
        fontFamily: 'Cairo',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A237E)),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.login,
      routes: {
        AppRoutes.login: (context) => const LoginView(),
        AppRoutes.superAdmin: (context) => const SuperAdminScreen(),
        AppRoutes.superAdminScreen: (context) => const SuperAdminScreen(),
        AppRoutes.admin: (context) => const AdminScreen(),
        AppRoutes.teacher: (context) => const TeacherScreen(),
        AppRoutes.staff: (context) => const StaffScreen(),
        AppRoutes.student: (context) => const StudentScreen(),
        AppRoutes.supervisor: (context) => const SupervisorScreen(),
        AppRoutes.parent: (context) => const ParentScreen(),
        AppRoutes.changePassword: (context) =>
            const ForceChangePasswordScreen(),
      },
    );
  }
}
