import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // تسجيل الدخول وجلب رتبة المستخدم
  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    try {
      // 1. تسجيل الدخول في Firebase Auth
      UserCredential result = await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password.trim());

      User? user = result.user;

      if (user != null) {
        // 2. جلب بيانات المستخدم من Firestore لمعرفة الرتبة (role)
        DocumentSnapshot doc =
            await _firestore.collection('users').doc(user.uid).get();

        if (doc.exists) {
          return {
            "uid": user.uid,
            "role": doc['role'], // super_admin, admin, teacher, etc.
            "mustChangePassword": doc['mustChangePassword'] ?? false,
          };
        }
      }
      return null;
    } catch (e) {
      debugPrint("Error in login: $e");
      return null;
    }
  }

  // تسجيل الخروج
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
