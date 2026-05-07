import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:school_app/app_routes.dart';

class SupervisorScreen extends StatefulWidget {
  const SupervisorScreen({super.key});

  @override
  State<SupervisorScreen> createState() => _SupervisorScreenState();
}

class _SupervisorScreenState extends State<SupervisorScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? supervisorName;
  String? schoolId;

  @override
  void initState() {
    super.initState();
    _loadSupervisorData();
  }

  Future<void> _loadSupervisorData() async {
    User? user = _auth.currentUser;
    if (user != null) {
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        setState(() {
          supervisorName = userDoc['name'];
          schoolId = userDoc['schoolId'];
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        title: const Text("منصة الإشراف التربوي",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: const Color(0xFF455A64), // لون رمادي مزرق (رسمي ووقور)
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () => _handleLogout(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSupervisorHeader(),
            const SizedBox(height: 25),
            const Text("مهام الإشراف والمتابعة",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF37474F))),
            const SizedBox(height: 15),
            _buildSupervisorGrid(),
            const SizedBox(height: 25),
            _buildRecentReports(), // قسم لآخر تقارير المعلمين المضافة
          ],
        ),
      ),
    );
  }

  // رأس الصفحة
  Widget _buildSupervisorHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF455A64),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white24,
              child: Icon(Icons.analytics, color: Colors.white, size: 30)),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("أهلاً، $supervisorName",
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const Text("مشرف الجودة والأداء التعليمي",
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  // شبكة المهام الإشرافية
  Widget _buildSupervisorGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.1,
      children: [
        _superCard(
            "مراجعة التحضير", Icons.library_books_outlined, Colors.blue, () {}),
        _superCard("الزيارات الصفية", Icons.assignment_turned_in_outlined,
            Colors.green, () {}),
        _superCard(
            "تقييم الاختبارات", Icons.quiz_outlined, Colors.orange, () {}),
        _superCard(
            "تقييم المعلمين", Icons.star_outline_rounded, Colors.purple, () {}),
        _superCard("امتيازات المعلمين", Icons.card_membership_outlined,
            Colors.teal, () {}),
        _superCard("مخالفات الكادر", Icons.gavel_outlined, Colors.red, () {}),
      ],
    );
  }

  Widget _superCard(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 35),
            const SizedBox(height: 10),
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // قسم التقارير الأخيرة
  Widget _buildRecentReports() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("تنبيهات إشرافية عاجلة",
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _reportItem(
            "أ/ محمد العنسي", "لم يقم برفع التحضير للأسبوع الحالي", Colors.red),
        _reportItem("أ/ ليلى أحمد", "تحسن ملحوظ في تفاعل الطلاب (زيارة صفية)",
            Colors.green),
      ],
    );
  }

  Widget _reportItem(String name, String status, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(Icons.circle, color: color, size: 12),
        title: Text(name,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        subtitle: Text(status, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_left),
      ),
    );
  }

  void _handleLogout() async {
    await _auth.signOut();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
          context, AppRoutes.login, (route) => false);
    }
  }
}
