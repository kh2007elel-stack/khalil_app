class UserModel {
  final String uid; // المعرف الفريد من فايربيس
  final String email; // بريد المستخدم
  final String role; // الرتبة (admin, teacher, student, etc.)
  final bool mustChangePassword; // هل يجب تغيير كلمة المرور؟
  final String? schoolId; // معرف المدرسة المرتبط بها

  // "Constructor" - المنشئ الذي يطلب البيانات عند إنشاء كائن جديد
  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    required this.mustChangePassword,
    this.schoolId,
  });

  /// (Factory) لتحويل البيانات القادمة من الفايربيس (Map) إلى كائن (Object)
  /// هذا يساعدنا في التعامل مع البيانات بسهولة بدلاً من كتابة "Map" في كل مكان
  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      role:
          data['role'] ?? 'student', // إذا لم توجد رتبة، نعتبره طالب افتراضياً
      mustChangePassword: data['mustChangePassword'] ?? false,
      schoolId: data['schoolId'],
    );
  }

  /// تحويل البيانات من الكائن إلى (Map) لإرسالها للفايربيس إذا أردنا التحديث
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'role': role,
      'mustChangePassword': mustChangePassword,
      'schoolId': schoolId,
    };
  }
}
