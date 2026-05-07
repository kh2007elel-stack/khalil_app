import 'package:flutter/material.dart';

class LoadingWidget extends StatelessWidget {
  final String? message;
  final Color? color;

  const LoadingWidget({
    super.key,
    this.message,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // مؤشر التحميل بتصميم متوافق مع ألوان نظامك
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              color ??
                  const Color(
                      0xFF1A237E), // الكحلي الملكي الذي استخدمناه للسوبر آدمن
            ),
            strokeWidth: 3,
          ),

          // عرض الرسالة إذا تم تمريرها (مثل: "جاري جلب البيانات...")
          if (message != null) ...[
            const SizedBox(height: 15),
            Text(
              message!,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
