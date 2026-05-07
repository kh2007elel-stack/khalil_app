import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:school_app/app_routes.dart';

class ParentScreen extends StatefulWidget {
  const ParentScreen({super.key});

  @override
  State<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends State<ParentScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? parentName;
  String? studentId; // ID الابن المرتبط بولي الأمر
  String? studentName;

  @override
  void initState() {
    super.initState();
    _loadParentData();
  }

  Future<void> _loadParentData() async {
    User? user = _auth.currentUser;
    if (user != null) {
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        setState(() {
          parentName = userDoc['name'];
          studentId = userDoc['studentId']; // نفترض ربط ولي الأمر بابنه عبر ID
        });
        // جلب اسم الطالب للمتابعة
        if (studentId != null) {
          var sDoc = await _firestore.collection('users').doc(studentId).get();
          setState(() {
            studentName = sDoc['name'];
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFEFE),
      appBar: AppBar(
        title: const Text("بوابة ولي الأمر",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor:
            const Color(0xFFE91E63), // لون وردي/أحمر هادئ يعبر عن العناية
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeHeader(),
            const SizedBox(height: 20),
            _buildStudentBriefCard(), // بطاقة ملخص الطالب
            const SizedBox(height: 25),
            const Text("متابعة الابن",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF880E4F))),
            const SizedBox(height: 15),
            _buildParentGrid(),
            const SizedBox(height: 25),
            _buildCommunicationSection(), // قسم التواصل
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Text(
      "مرحباً، $parentName",
      style: const TextStyle(
          fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
    );
  }

  // كرت ملخص لحالة الطالب (الابن)
  Widget _buildStudentBriefCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFFE91E63), Color(0xFFF06292)]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.pink.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        children: [
          const CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white24,
              child: Icon(Icons.child_care, color: Colors.white, size: 35)),
          const SizedBox(height: 10),
          Text(studentName ?? "جاري تحميل بيانات الابن...",
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const Text("آخر تحديث: اليوم 09:00 ص",
              style: TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  // شبكة الأيقونات المطلوبة
  Widget _buildParentGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 1.1,
      children: [
        _parentActionCard(
            "النتائج الشهورية", Icons.analytics_rounded, Colors.blue, () {}),
        _parentActionCard(
            "الامتيازات", Icons.emoji_events_rounded, Colors.amber, () {}),
        _parentActionCard(
            "المخالفات", Icons.warning_amber_rounded, Colors.red, () {}),
        _parentActionCard(
            "الدروس المدروسة", Icons.auto_stories_rounded, Colors.green, () {}),
        _parentActionCard(
            "جدول الحصص", Icons.calendar_month_rounded, Colors.purple, () {}),
        _parentActionCard(
            "سجل الحضور", Icons.co_present_rounded, Colors.teal, () {}),
      ],
    );
  }

  Widget _parentActionCard(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: .05), blurRadius: 10)
          ],
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 40),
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

  // قسم التواصل مع الكادر
  Widget _buildCommunicationSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Icon(Icons.chat_bubble_outline, color: Colors.blueGrey),
          const SizedBox(width: 15),
          const Expanded(
            child: Text(
                "هل لديك استفسار؟ تواصل مع إدارة المدرسة أو المعلمين مباشرة",
                style: TextStyle(fontSize: 12, color: Colors.blueGrey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () {}, // فتح نافذة المراسلة
            child: const Text("تواصل",
                style: TextStyle(color: Colors.white, fontSize: 12)),
          )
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
