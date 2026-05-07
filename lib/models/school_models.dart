import 'package:cloud_firestore/cloud_firestore.dart';

class SchoolModel {
  final String id; // معرف المدرسة
  final String name; // اسم المدرسة
  final String adminEmail; // إيميل مدير المدرسة
  final DateTime? expiryDate; // تاريخ انتهاء الاشتراك
  final bool isActive; // حالة المدرسة
  final int studentCount; // عدد الطلاب
  final int teacherCount; // عدد المعلمين
  final DateTime? createdAt; // تاريخ الإضافة

  SchoolModel({
    required this.id,
    required this.name,
    required this.adminEmail,
    this.expiryDate,
    required this.isActive,
    this.studentCount = 0,
    this.teacherCount = 0,
    this.createdAt,
  });

  // تحويل من Firebase إلى كائن برمجى
  factory SchoolModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return SchoolModel(
      id: doc.id,
      name: data['name'] ?? '',
      adminEmail: data['adminEmail'] ?? '',
      expiryDate: (data['expiryDate'] as Timestamp?)?.toDate(),
      isActive: data['isActive'] ?? true,
      studentCount: data['studentCount'] ?? 0,
      teacherCount: data['teacherCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
