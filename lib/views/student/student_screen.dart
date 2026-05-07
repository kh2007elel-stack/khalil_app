import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:school_app/app_routes.dart';

class StudentScreen extends StatefulWidget {
  const StudentScreen({super.key});

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? studentName;
  String? schoolId;

  @override
  void initState() {
    super.initState();
    _loadStudentData();
  }

  Future<void> _loadStudentData() async {
    User? user = _auth.currentUser;
    if (user != null) {
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        setState(() {
          studentName = userDoc['name'];
          schoolId = userDoc['schoolId'];
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        title: const Text("لوحتي الدراسية",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF6C63FF), // لون بنفسجي عصري ومحفز
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _handleLogout(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStudentHeader(),
            const SizedBox(height: 20),
            _buildPointsSection(), // قسم نقاط الامتياز
            const SizedBox(height: 25),
            const Text("أدواتي التعليمية",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3277))),
            const SizedBox(height: 15),
            _buildStudentGrid(),
            const SizedBox(height: 25),
            _buildRecentActivity(), // آخر الواجبات المضافة
          ],
        ),
      ),
    );
  }

  // رأس الصفحة (الترحيب)
  Widget _buildStudentHeader() {
    return Row(
      children: [
        const CircleAvatar(
          radius: 35,
          backgroundColor: Color(0xFF6C63FF),
          child: Icon(Icons.person, size: 40, color: Colors.white),
        ),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("أهلاً، $studentName",
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Text("طالب مجتهد", style: TextStyle(color: Colors.grey)),
          ],
        ),
      ],
    );
  }

  // قسم نقاط الامتياز والمخالفات (بشكل بصري سريع)
  Widget _buildPointsSection() {
    return Row(
      children: [
        Expanded(
          child: _infoBox(
              "نقاط الامتياز", "120", Icons.workspace_premium, Colors.amber),
        ),
        const SizedBox(width: 10),
        Expanded(
          child:
              _infoBox("المخالفات", "0", Icons.gavel_rounded, Colors.redAccent),
        ),
      ],
    );
  }

  Widget _infoBox(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value,
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            ],
          )
        ],
      ),
    );
  }

  // شبكة الأدوات للطالب
  Widget _buildStudentGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 1.1,
      children: [
        _studentToolCard(
            "جدول الحصص", Icons.calendar_today_rounded, Colors.blue, () {}),
        _studentToolCard(
            "الواجبات", Icons.edit_note_rounded, Colors.orange, () {}),
        _studentToolCard("نتائجي", Icons.insights_rounded, Colors.green, () {}),
        _studentToolCard(
            "المواد الدراسية", Icons.book_rounded, Colors.purple, () {}),
        _studentToolCard("بلاغات المعلمين", Icons.notifications_active_rounded,
            Colors.pink, () {}),
        _studentToolCard(
            "النشاطات", Icons.sports_esports_rounded, Colors.teal, () {}),
      ],
    );
  }

  Widget _studentToolCard(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: color.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 5))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(height: 12),
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  // قسم الأنشطة الأخيرة
  Widget _buildRecentActivity() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("آخر الواجبات المضافة",
              style: TextStyle(fontWeight: FontWeight.bold)),
          const Divider(),
          _activityItem("رياضيات: حل تمارين صـ 50", "متبقي يومين"),
          _activityItem("علوم: بحث عن الخلية", "تسليم غداً"),
        ],
      ),
    );
  }

  Widget _activityItem(String title, String deadline) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 13)),
          Text(deadline,
              style: const TextStyle(
                  color: Colors.red,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ],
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
