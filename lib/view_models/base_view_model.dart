import 'package:flutter/material.dart';

/// كلاس أساسي لتقليل تكرار الكود في الـ ViewModels الأخرى
/// نستخدم ChangeNotifier للسماح للواجهات بالاستماع للتغييرات
class BaseViewModel extends ChangeNotifier {
  // حالة التحميل العامة - تستخدم لإظهار دائرة التحميل في أي صفحة
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // حالة الخطأ - لحفظ أي رسائل خطأ قد تحدث أثناء العمليات
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// دالة لتغيير حالة التحميل وتنبيه الواجهة فوراً
  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners(); // هذا هو "الصراخ" الذي يخبر الواجهة بأن تحدث نفسها
  }

  /// دالة لضبط رسالة الخطأ
  void setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// دالة لمسح كافة البيانات عند الحاجة (مثل تسجيل الخروج)
  void clearState() {
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
