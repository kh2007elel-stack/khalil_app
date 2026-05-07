import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:school_app/view_models/base_view_model.dart';

class SuperAdminViewModel extends BaseViewModel {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // إضافة سوبر آدمن جديد (نفس صلاحياتك تماماً)
  Future<void> saveSuperAdmin(String name, String email, String password,
      bool mustChangePassword) async {
    setLoading(true);
    try {
      UserCredential res = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      String uid = res.user!.uid;

      WriteBatch batch = _firestore.batch();
      // يضاف في users لضمان الصلاحية عند الدخول
      batch.set(_firestore.collection('users').doc(uid), {
        'uid': uid,
        'name': name,
        'email': email,
        'role': 'super_admin',
        'mustChangePassword': mustChangePassword,
      });
      batch.set(_firestore.collection('super_admins').doc(uid), {
        'uid': uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
    } finally {
      setLoading(false);
    }
  }

  // إضافة مدرسة ومديرها
  Future<void> saveSchool(String sName, String sId, String aName, String aEmail,
      String password, bool mustChangePassword) async {
    setLoading(true);
    try {
      UserCredential res = await _auth.createUserWithEmailAndPassword(
          email: aEmail, password: password);
      String adminUid = res.user!.uid;

      WriteBatch batch = _firestore.batch();
      batch.set(_firestore.collection('users').doc(adminUid), {
        'uid': adminUid,
        'name': aName,
        'email': aEmail,
        'role': 'admin',
        'schoolId': sId,
        'mustChangePassword': mustChangePassword,
      });
      batch.set(_firestore.collection('schools').doc(sId), {
        'schoolId': sId,
        'schoolName': sName,
        'adminName': aName,
        'adminEmail': aEmail,
        'subscriptionDate': FieldValue.serverTimestamp(),
        'isActive': true,
      });

      await batch.commit();
    } finally {
      setLoading(false);
    }
  }

  // تحديث حالة المدرسة (تفعيل/تعطيل) من خلال الـ ViewModel
  Future<void> updateSchoolStatus(String id, bool status) async {
    try {
      await _firestore.collection('schools').doc(id).update({
        'isActive': status,
      });
    } catch (e) {
      setError("فشل تحديث حالة المدرسة: ${e.toString()}");
    }
  }
}
