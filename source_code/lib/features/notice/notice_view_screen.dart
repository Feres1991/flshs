import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_school/features/notice/notice_model.dart';
import 'package:my_school/theme/app_styles.dart';

class NoticeViewScreen extends StatelessWidget {
  final NoticeModel notice;

  const NoticeViewScreen({super.key, required this.notice});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(notice.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (notice.image != null) _banner(), // if image url available

            const SizedBox(height: 16),

            Text(notice.title, style: AppStyles.titleText),

            const SizedBox(height: 8),

            Text(notice.timeAge, style: AppStyles.caption),

            const SizedBox(height: 16),

            Html(data: notice.description),
          ],
        ),
      ),
    );
  }

  Widget _banner() {
    final loader = CircularProgressIndicator(color: Colors.white, strokeWidth: 2);
    return ClipRRect(
      borderRadius: BorderRadius.circular(10.w),
      child: Image.network(
        notice.image!,
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
        loadingBuilder: (_, child, loadingProgress) => (loadingProgress == null) ? child : loader,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.grey),
      ),
    );
  }
}
