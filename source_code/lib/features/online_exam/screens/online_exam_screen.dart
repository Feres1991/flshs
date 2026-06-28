import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/features/online_exam/models/online_exam_model.dart';
import 'package:my_school/features/online_exam/models/online_exam_status.dart';
import 'package:my_school/features/online_exam/online_exam_controller.dart';
import 'package:my_school/features/online_exam/screens/online_exam_result_screen.dart';
import 'package:my_school/features/online_exam/screens/online_exam_start_screen.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/date_utils.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_label.dart';
import 'package:my_school/widgets/no_data.dart';

class OnlineExamScreen extends StatelessWidget {
  const OnlineExamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnlineExamController());

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(AppText.onlineExam)),
      body: Obx(() {
        if (controller.isFetching && controller.exams.isEmpty) return const Center(child: CircularProgressIndicator());

        if (controller.exams.isEmpty) return NoData();

        return RefreshIndicator(
          onRefresh: controller.refreshExams,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.exams.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final exam = controller.exams[index];
              return _buildExamCard(exam);
            },
          ),
        );
      }),
    );
  }

  Widget _buildExamCard(OnlineExam exam) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.box(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(exam.title, style: AppStyles.titleText.copyWith(fontSize: 16)),
          const SizedBox(height: 8),
          Text(exam.subject, style: AppStyles.bodyText.copyWith(color: AppColors.grey)),
          const SizedBox(height: 8),
          Text('${AppText.duration}: ${formatDuration(exam.duration)}', style: AppStyles.bodyText.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${AppText.date}: ${formatDateTime(exam.startAt)}', style: AppStyles.bodyText.copyWith(color: AppColors.danger, fontWeight: FontWeight.bold)),
          if (exam.isRunning) ...[const SizedBox(height: 16), _startBtn(exam)],
          if (exam.status == OnlineExamStatus.completed) ...[
            const SizedBox(height: 16),
            AppLabel(
              AppText.viewResults,
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
              onTap: () => Get.to(() => OnlineExamResultScreen(exam)),
            )
          ],
        ],
      ),
    );
  }

  Widget _startBtn(OnlineExam exam) {
    return AppLabel(
      AppText.startExam,
      rounded: true,
      color: AppColors.primary,
      onTap: () => Get.to(() => OnlineExamStartScreen(exam)),
      prefix: const Icon(Icons.play_arrow, color: AppColors.bg),
    );
  }
}
