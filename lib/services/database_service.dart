import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // دالة إضافة مدرسة جديدة للقاعدة
  Future<void> addNewSchool({
    required String name,
    required String adminEmail,
    required String schoolId,
  }) async {
    try {
      await _db.collection('schools').doc(schoolId).set({
        'schoolId': schoolId,
        'schoolName': name,
        'adminEmail': adminEmail,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'studentCount': 0,
        'teacherCount': 0,
      });
      debugPrint("✅ تم إضافة المدرسة بنجاح");
    } catch (e) {
      debugPrint("❌ خطأ في الإضافة: $e");
      rethrow;
    }
  }
}
