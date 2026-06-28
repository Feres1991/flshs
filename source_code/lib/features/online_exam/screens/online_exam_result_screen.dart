import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:my_school/features/online_exam/models/online_exam_model.dart';
import 'package:my_school/features/online_exam/online_exam_controller.dart';
import 'package:my_school/features/online_exam/screens/online_exam_preview_question_screen.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_button.dart';
import 'package:my_school/widgets/no_data.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class OnlineExamResultScreen extends StatefulWidget {
  final OnlineExam exam;
  const OnlineExamResultScreen(this.exam, {super.key});

  @override
  State<OnlineExamResultScreen> createState() => _OnlineExamResultScreenState();
}

class _OnlineExamResultScreenState extends State<OnlineExamResultScreen> {
  late final OnlineExamController controller;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    controller = Get.find<OnlineExamController>();

    controller.currentExam = widget.exam;
    controller.fetchQuestions(widget.exam.id);

    // defer fetch to after first frame to avoid immediate rebuild loops
    // WidgetsBinding.instance.addPostFrameCallback((_) async {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Obx(() {
        final exam = controller.currentExam;
        if (exam == null) return NoData();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _showPercentage(exam),
              SizedBox(height: 20.h),
              _status(exam),
              SizedBox(height: 30.h),
              _showStates(exam),
              SizedBox(height: 40.h),
              _showNavigation(exam),
            ],
          ),
        );
      }),
    );
  }

  Widget _showPercentage(OnlineExam exam) {
    return CircularPercentIndicator(
      radius: 100.0.r,
      lineWidth: 20.0.w,
      percent: exam.marksPercentage / 100,
      center: Text("${exam.marksPercentage.toStringAsFixed(0)}%", style: AppStyles.font(size: 40.sp, weight: FontWeight.bold, color: AppColors.secondary)),
      progressColor: AppColors.primary,
      backgroundColor: Colors.grey.shade300,
      circularStrokeCap: CircularStrokeCap.round,
      startAngle: 0,
      animateFromLastPercent: true,
      animation: true,
    );
  }

  Widget _status(OnlineExam exam) {
    final message = exam.isPassed ? "You're Excellent!" : "You've Failed!";
    final color = exam.isPassed ? AppColors.success : AppColors.danger;

    return Text(message, style: AppStyles.titleText.copyWith(color: color, fontSize: 25.sp));
  }

  Widget _showStates(OnlineExam exam) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8.r), border: Border.all(color: const Color(0xFFD4DFF0), width: 1.w)),
      child: Column(
        children: [
          _buildResultRow(AppText.totalMarks, exam.totalMarks.toString(), AppColors.primary),
          Container(height: 1.h, width: double.infinity, color: AppColors.border),
          _buildResultRow(AppText.marksObtained, exam.marksObtained.toString(), exam.isPassed ? AppColors.success : AppColors.danger),
          _buildResultRow(AppText.totalQuestions, exam.totalQuestion.toString(), AppColors.primary),
          Container(height: 1.h, width: double.infinity, color: AppColors.border),
          _buildResultRow(AppText.totalAnswered, exam.totalAnswered.toString(), AppColors.success),
          Container(height: 1.h, width: double.infinity, color: AppColors.border),
          _buildResultRow(AppText.totalSkipped, exam.totalSkipped.toString(), AppColors.warning),
        ],
      ),
    );
  }

  Widget _buildResultRow(String title, String value, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: 16.sp, color: AppColors.text)),
          Text(value, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _showNavigation(OnlineExam exam) {
    void handlePreview() async {
      setState(() => loading = true);
      await controller.fetchCorrectAnswers(exam.id);
      setState(() => loading = false);
      Get.to(() => OnlineExamPreviewQuestionScreen(exam));
    }

    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: handlePreview,
            child: AppButton(AppText.preview, isLight: true, isLoading: loading),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: InkWell(
            onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
            child: AppButton(AppText.backToHome),
          ),
        ),
      ],
    );
  }
}
