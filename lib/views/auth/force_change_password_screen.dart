import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../common/custom_button.dart';
import '../common/custom_textfield.dart';
import '../../app_routes.dart';

class ForceChangePasswordScreen extends StatefulWidget {
  const ForceChangePasswordScreen({super.key});

  @override
  State<ForceChangePasswordScreen> createState() =>
      _ForceChangePasswordScreenState();
}

class _ForceChangePasswordScreenState extends State<ForceChangePasswordScreen> {
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  void _updatePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      User? user = FirebaseAuth.instance.currentUser;

      // 1. تحديث كلمة المرور في Firebase Auth
      await user!.updatePassword(_newPasswordController.text);

      // 2. تحديث حالة "يجب تغيير كلمة المرور" في Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'mustChangePassword': false,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text("تم تغيير كلمة المرور بنجاح، يرجى تسجيل الدخول مجدداً")),
        );
        // تسجيل الخروج لإجبار المستخدم على الدخول بالكلمة الجديدة
        await FirebaseAuth.instance.signOut();
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("حدث خطأ: ${e.toString()}"),
            backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("تأمين الحساب"),
          centerTitle: true,
          automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.security, size: 80, color: Colors.orange),
              const SizedBox(height: 20),
              const Text(
                "يجب تغيير كلمة المرور الافتراضية لمتابعة استخدام النظام",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              CustomTextField(
                controller: _newPasswordController,
                label: "كلمة المرور الجديدة",
                hint: "أدخل كلمة مرور قوية",
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                validator: (val) =>
                    val!.length < 6 ? "يجب أن تكون 6 خانات على الأقل" : null,
              ),
              const SizedBox(height: 15),
              CustomTextField(
                controller: _confirmPasswordController,
                label: "تأكيد كلمة المرور",
                hint: "أعد كتابة كلمة المرور",
                prefixIcon: Icons.lock_reset,
                isPassword: true,
                validator: (val) => val != _newPasswordController.text
                    ? "كلمتا المرور غير متطابقتين"
                    : null,
              ),
              const SizedBox(height: 30),
              CustomButton(
                text: "تحديث وحفظ",
                isLoading: _isLoading,
                onPressed: _updatePassword,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
