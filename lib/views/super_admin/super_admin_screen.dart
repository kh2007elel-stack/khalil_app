import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:school_app/view_models/super_admin_viewmodel.dart';
import 'package:school_app/views/common/custom_button.dart';
import 'package:school_app/views/common/custom_textfield.dart';
import 'package:school_app/views/common/loading_widget.dart';
import 'package:intl/intl.dart';
import 'dart:ui' as ui;
import 'package:school_app/app_routes.dart';

class SuperAdminScreen extends StatefulWidget {
  const SuperAdminScreen({super.key});

  @override
  State<SuperAdminScreen> createState() => _SuperAdminScreenState();
}

class _SuperAdminScreenState extends State<SuperAdminScreen> {
  final SuperAdminViewModel viewModel = SuperAdminViewModel();

  // حساب الوقت المتبقي من 8 أشهر
  String _getRemainingTime(dynamic createdAt) {
    if (createdAt == null || createdAt is! Timestamp) return "غير محدد";
    DateTime start = createdAt.toDate();
    DateTime end = start.add(const Duration(days: 8 * 30));
    DateTime now = DateTime.now();
    Duration diff = end.difference(now);

    if (diff.isNegative) return "منتهي";
    int months = (diff.inDays / 30).floor();
    int days = diff.inDays % 30;
    return "$months شهر و $days يوم";
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        return Directionality(
          textDirection: ui.TextDirection.rtl,
          child: Stack(
            children: [
              Scaffold(
                backgroundColor: const Color(0xFFF0F2F5),
                appBar: AppBar(
                  title: const Text("نظام الإدارة العليا - مدارس أولى الأمجاد",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  backgroundColor: const Color(0xFF1A237E),
                  centerTitle: true,
                  elevation: 0,
                ),
                drawer: _buildProfessionalDrawer(),
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatisticsDashboard(),
                      const SizedBox(height: 35),
                      _buildSectionTitle("سجل المدارس التفصيلي"),
                      const SizedBox(height: 15),
                      _buildLargeDataTable(),
                    ],
                  ),
                ),
              ),
              if (viewModel.isLoading) const LoadingWidget(),
            ],
          ),
        );
      },
    );
  }

  // --- 1. داشبورد الإحصائيات (بطاقات ضخمة) ---
  Widget _buildStatisticsDashboard() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('schools').snapshots(),
      builder: (context, snapshot) {
        int schoolCount = snapshot.data?.docs.length ?? 0;
        // هنا يمكن إضافة logic لجلب إجمالي الطلاب من كافة المدارس عبر Future.wait
        return Wrap(
          spacing: 20,
          runSpacing: 20,
          children: [
            _buildStatCard("إجمالي المدارس", schoolCount.toString(),
                Icons.school, Colors.blue),
            _buildStatCard("إجمالي الطلاب", "---", Icons.groups, Colors.orange),
            _buildStatCard(
                "الاشتراكات النشطة", "---", Icons.check_circle, Colors.green),
            _buildStatCard("النظام", "مستقر", Icons.speed, Colors.purple),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.1), blurRadius: 10, spreadRadius: 2)
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(height: 10),
          Text(title,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          Text(value,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // --- 2. القائمة الجانبية (Drawer) ---
  Widget _buildProfessionalDrawer() {
    return Drawer(
      child: Column(
        children: [
          const UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Color(0xFF1A237E)),
            accountName: Text("المدير العام"),
            accountEmail: Text("super_admin@ola-almajd.com"),
            currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.security, size: 40)),
          ),
          _drawerItem(
              Icons.person_add, "إضافة سوبر آدمن", _showAddSuperAdminDialog),
          _drawerItem(
              Icons.add_business, "إضافة مدرسة جديدة", _showAddSchoolDialog),
          _drawerItem(Icons.analytics, "إحصائيات المسؤولين",
              () => _showSnack("قريباً: عرض قائمة السوبر آدمن")),
          const Spacer(),
          const Divider(),
          _drawerItem(Icons.logout, "تسجيل الخروج",
              () => Navigator.pushReplacementNamed(context, AppRoutes.login),
              color: Colors.red),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap,
      {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? const Color(0xFF1A237E)),
      title: Text(title,
          style: TextStyle(color: color, fontWeight: FontWeight.w600)),
      onTap: onTap,
    );
  }

  // --- 3. جدول البيانات الضخم ---
  Widget _buildLargeDataTable() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('schools').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text("خطأ في جلب البيانات: ${snapshot.error}"));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
              child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Text("لا توجد مدارس مسجلة حالياً"),
          ));
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)
            ],
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(Colors.grey[100]),
              dataRowMinHeight: 70,
              columnSpacing: 25,
              columns: const [
                DataColumn(label: Text('المدرسة')),
                DataColumn(label: Text('المدير')),
                DataColumn(label: Text('معلم/طالب/إداري')),
                DataColumn(label: Text('الاشتراك')),
                DataColumn(label: Text('التاريخ')),
                DataColumn(label: Text('المتبقي')),
                DataColumn(label: Text('التحكم')),
              ],
              rows: snapshot.data!.docs.map((doc) {
                var data = doc.data() as Map<String, dynamic>;
                bool active = data['isActive'] ?? false;

                // جلب التاريخ بأمان
                dynamic rawTimestamp =
                    data['subscriptionDate'] ?? data['createdAt'];
                Timestamp? timestamp =
                    rawTimestamp is Timestamp ? rawTimestamp : null;

                return DataRow(cells: [
                  DataCell(Text(data['schoolName'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(data['adminName'] ?? 'غير محدد')),
                  DataCell(Text(
                      "${data['teachersCount'] ?? 0} / ${data['studentsCount'] ?? 0} / ${data['staffCount'] ?? 0}")),
                  DataCell(_statusBadge(active)),
                  DataCell(Text(timestamp != null
                      ? DateFormat('yyyy/MM/dd').format(timestamp.toDate())
                      : '---')),
                  DataCell(Text(_getRemainingTime(timestamp),
                      style: const TextStyle(color: Colors.blueAccent))),
                  DataCell(
                    Switch(
                      value: active,
                      activeThumbColor: Colors.green,
                      onChanged: (val) =>
                          viewModel.updateSchoolStatus(doc.id, val),
                    ),
                  ),
                ]);
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  // --- 4. نوافذ الإضافة (Dialogs) ---
  void _showAddSuperAdminDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();

    _showStyledDialog(
      title: "إضافة سوبر آدمن جديد",
      content: [
        CustomTextField(
            controller: nameController,
            label: "اسم المسؤول",
            hint: "الاسم الكامل",
            prefixIcon: Icons.badge),
        const SizedBox(height: 15),
        CustomTextField(
            controller: emailController,
            label: "البريد الإلكتروني",
            hint: "email@system.com",
            prefixIcon: Icons.email),
        const Padding(
          padding: EdgeInsets.only(top: 10),
          child: Text("* كلمة المرور الافتراضية: 123456",
              style: TextStyle(color: Colors.red, fontSize: 12)),
        ),
      ],
      onConfirm: () async {
        if (nameController.text.isNotEmpty && emailController.text.isNotEmpty) {
          await viewModel.saveSuperAdmin(
            nameController.text.trim(),
            emailController.text.trim(),
            "123456", // كلمة مرور افتراضية
            true, // mustChangePassword
          );
          if (mounted) {
            Navigator.pop(context);
            _showSnack("تمت الإضافة بنجاح");
          }
        } else {
          _showSnack("يرجى ملء جميع الحقول المطلوبة");
        }
      },
    );
  }

  void _showAddSchoolDialog() {
    final schoolName = TextEditingController();
    final schoolId = TextEditingController();
    final adminName = TextEditingController();
    final adminEmail = TextEditingController();

    _showStyledDialog(
      title: "تأسيس مدرسة جديدة",
      content: [
        CustomTextField(
            controller: schoolName,
            label: "اسم المدرسة",
            hint: "مثلاً: فرع البنين",
            prefixIcon: Icons.school),
        const SizedBox(height: 15),
        CustomTextField(
            controller: schoolId,
            label: "ID المدرسة",
            hint: "رقم تعريفي فريد",
            prefixIcon: Icons.tag),
        const SizedBox(height: 15),
        CustomTextField(
            controller: adminName,
            label: "اسم المدير",
            hint: "الاسم الرباعي",
            prefixIcon: Icons.person),
        const SizedBox(height: 15),
        CustomTextField(
            controller: adminEmail,
            label: "إيميل المدير",
            hint: "admin@school.com",
            prefixIcon: Icons.email),
      ],
      onConfirm: () async {
        await viewModel.saveSchool(
          schoolName.text.trim(),
          schoolId.text.trim(),
          adminName.text.trim(),
          adminEmail.text.trim(),
          "123456", // كلمة مرور افتراضية
          true, // mustChangePassword
        );
        if (!mounted) return;
        Navigator.pop(context);
        _showSnack("تم تأسيس المدرسة بنجاح");
      },
    );
  }

  // --- دوال مساعدة ---
  Widget _statusBadge(bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(active ? "نشط" : "غير نشط",
          style: TextStyle(
              color: active ? Colors.green : Colors.red,
              fontSize: 12,
              fontWeight: FontWeight.bold)),
    );
  }

  void _showStyledDialog(
      {required String title,
      required List<Widget> content,
      required VoidCallback onConfirm}) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: ui.TextDirection.rtl,
        child: AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(title,
              style: const TextStyle(
                  color: Color(0xFF1A237E), fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: content)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("إلغاء")),
            CustomButton(text: "حفظ البيانات", onPressed: onConfirm),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Text(title,
      style: const TextStyle(
          fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)));
  void _showSnack(String msg) => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
}
