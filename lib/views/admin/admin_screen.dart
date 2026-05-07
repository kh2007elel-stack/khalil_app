import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart' as fp;
import 'package:excel/excel.dart' as ed;
import 'dart:typed_data';
import 'package:school_app/app_routes.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? schoolId;
  String? schoolName;
  String? adminName;

  @override
  void initState() {
    super.initState();
    _loadAdminData();
  }

  Future<void> _loadAdminData() async {
    User? user = _auth.currentUser;
    if (user != null) {
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();
      if (userDoc.exists) {
        setState(() {
          adminName = userDoc['name'];
          schoolId = userDoc['schoolId'];
          _firestore.collection('schools').doc(schoolId!).get().then((sDoc) {
            if (mounted) {
              setState(() {
                schoolName = sDoc.exists ? sDoc['schoolName'] : "إدارة المدرسة";
              });
            }
          });
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (schoolId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      // --- الشريط الجانبي (Drawer) ---
      drawer: _buildDrawer(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "لوحة التحكم",
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          // لوحة المعلومات العلوية الصغيرة
          _buildTopInfoBar(),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  "الإحصائيات الحالية",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                _buildStatsSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // الجزء العلوي (المعلومات المختصرة)
  Widget _buildTopInfoBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF2E7D32),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                schoolName ?? "...",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "المدير: ${adminName ?? "..."}",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const Icon(Icons.school, color: Colors.white, size: 30),
        ],
      ),
    );
  }

  // بناء السايد بار الجانبي
  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF2E7D32)),
            accountName: Text(adminName ?? "المدير"),
            accountEmail: Text(schoolName ?? "اسم المدرسة"),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40, color: Color(0xFF2E7D32)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: const Text("البروفايل الشخصي"),
            onTap: () {
              // أضف مسار البروفايل هنا
            },
          ),
          // منسدلة إضافة الأعضاء
          ExpansionTile(
            leading: const Icon(Icons.person_add_alt_1_outlined),
            title: const Text("إضافة أعضاء"),
            childrenPadding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              _buildAddMemberItem("معلم", "teacher", Icons.school),
              _buildAddMemberItem("طالب", "student", Icons.face),
              _buildAddMemberItem("مشرف", "supervisor", Icons.visibility),
              _buildAddMemberItem("إداري", "staff", Icons.badge),
              _buildAddMemberItem("ولي أمر", "parent", Icons.family_restroom),
            ],
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              "تسجيل الخروج",
              style: TextStyle(color: Colors.red),
            ),
            onTap: _handleLogout,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // عنصر فرعي داخل منسدلة الإضافة
  Widget _buildAddMemberItem(String label, String role, IconData icon) {
    return ExpansionTile(
      leading: Icon(icon, size: 20),
      title: Text(label, style: const TextStyle(fontSize: 14)),
      children: [
        ListTile(
          title: const Text("إضافة يدوية", style: TextStyle(fontSize: 13)),
          trailing: const Icon(Icons.edit, size: 16),
          onTap: () {
            Navigator.pop(context);
            _showAddDialog(role, "إضافة $label جديد");
          },
        ),
        ListTile(
          title: const Text("رفع من ملف", style: TextStyle(fontSize: 13)),
          trailing: const Icon(Icons.upload_file, size: 16),
          onTap: () {
            Navigator.pop(context);
            _importFromExcel(role);
          },
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore.collection('schools').doc(schoolId).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const LinearProgressIndicator();
        var data = snapshot.data?.data() as Map<String, dynamic>?;

        String getVal(String key) => (data != null && data.containsKey(key))
            ? data[key].toString()
            : "0";

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            _statCard(
              "المعلمين",
              getVal('teachersCount'),
              Colors.blue,
              Icons.group,
            ),
            _statCard(
              "الطلاب",
              getVal('studentsCount'),
              Colors.orange,
              Icons.face,
            ),
            _statCard(
              "المشرفين",
              getVal('supervisorsCount'),
              Colors.indigo,
              Icons.visibility,
            ),
            _statCard(
              "الإداريين",
              getVal('staffCount'),
              Colors.teal,
              Icons.badge,
            ),
            _statCard(
              "أولياء الأمور",
              getVal('parentsCount'),
              Colors.purple,
              Icons.family_restroom,
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(String label, String count, Color color, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            count,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }

  // --- العمليات (نفس الأكواد الأصلية بدون تعديل في المنطق) ---

  Future<void> _handleLogout() async {
    await _auth.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
  }

  Future<void> _saveUser(
    String name,
    String email,
    String role, {
    bool isBulk = false,
  }) async {
    if (name.isEmpty || email.isEmpty) return;
    try {
      if (!isBulk) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (c) => const Center(child: CircularProgressIndicator()),
        );
      }
      UserCredential res = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: "123456",
      );
      WriteBatch batch = _firestore.batch();
      batch.set(_firestore.collection('users').doc(res.user!.uid), {
        'uid': res.user!.uid,
        'name': name.trim(),
        'email': email.trim(),
        'role': role,
        'schoolId': schoolId,
        'mustChangePassword': true,
      });
      String field = (role == 'staff') ? 'staffCount' : '${role}sCount';
      batch.update(_firestore.collection('schools').doc(schoolId), {
        field: FieldValue.increment(1),
      });
      await batch.commit();
      if (!isBulk) {
        if (!mounted) return;
        Navigator.pop(context);
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("تمت الإضافة بنجاح")));
      }
    } catch (e) {
      if (!mounted) return;
      if (!isBulk) Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("خطأ: $e")));
    }
  }

  Future<void> _importFromExcel(String role) async {
    try {
      fp.FilePickerResult? result = await fp.FilePicker.platform.pickFiles(
        type: fp.FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
        withData: true,
      );
      if (result != null && result.files.first.bytes != null) {
        Uint8List bytes = result.files.first.bytes!;
        var excel = ed.Excel.decodeBytes(bytes);
        int importedCount = 0;
        for (var table in excel.tables.keys) {
          var sheet = excel.tables[table]!;
          for (int i = 1; i < sheet.maxRows; i++) {
            var row = sheet.rows[i];
            if (row.length < 2) continue;
            String name = row[0]?.value?.toString() ?? "";
            String email = row[1]?.value?.toString() ?? "";
            if (name.isNotEmpty && email.isNotEmpty) {
              await _saveUser(name, email, role, isBulk: true);
              importedCount++;
            }
          }
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("تم استيراد $importedCount بنجاح")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("فشل الاستيراد: $e")));
    }
  }

  void _showAddDialog(String role, String title) {
    final n = TextEditingController();
    final e = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(title, style: const TextStyle(fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: n,
              decoration: const InputDecoration(labelText: "الاسم الكامل"),
            ),
            TextField(
              controller: e,
              decoration: const InputDecoration(labelText: "البريد الإلكتروني"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
            ),
            onPressed: () => _saveUser(n.text, e.text, role),
            child: const Text("إضافة", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
