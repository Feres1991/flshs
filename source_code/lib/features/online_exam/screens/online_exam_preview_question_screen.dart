import 'package:flutter/material.dart';
import 'package:my_school/features/online_exam/models/online_exam_model.dart';
import 'package:my_school/features/online_exam/models/question_model.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_label.dart';
import 'package:my_school/widgets/no_data.dart';

class OnlineExamPreviewQuestionScreen extends StatelessWidget {
  final OnlineExam exam;
  const OnlineExamPreviewQuestionScreen(this.exam, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(AppText.preview)),
      body: exam.questions.isEmpty
          ? NoData()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: exam.questions.length,
              itemBuilder: (context, index) {
                final question = exam.questions[index];
                return _buildQuestionCard(question, index);
              },
            ),
    );
  }

  Widget _buildQuestionCard(Question question, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.box(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Q. No: ${index + 1} (${AppText.marks}: ${question.marksObtained.toInt()} / ${question.marks.toInt()})', style: AppStyles.bodyText.copyWith(color: AppColors.grey)),
            if (question.studentAnswer == null) AppLabel(AppText.notAnswered, light: true, color: AppColors.warning),
          ]),
          const SizedBox(height: 8),
          Text(question.title, style: AppStyles.titleText.copyWith(fontSize: 16)),
          const SizedBox(height: 24),
          if (question.type == QuestionType.descriptive) _buildDescriptiveAnswer(question) else if (question.options != null) ...question.options!.map((option) => _buildOption(option, question)),
        ],
      ),
    );
  }

  Widget _buildOption(String option, Question question) {
    final correctAnswer = question.correctAnswer;
    final studentAnswer = question.studentAnswer;

    bool isCorrectOption(String opt) {
      if (correctAnswer == null) return false;
      if (question.type == QuestionType.multipleChoice) {
        return (correctAnswer as List?)?.contains(opt) ?? false;
      }
      return correctAnswer == opt;
    }

    bool isSelectedOption(String opt) {
      if (studentAnswer == null) return false;
      if (question.type == QuestionType.multipleChoice) {
        return (studentAnswer as List?)?.contains(opt) ?? false;
      }
      return studentAnswer == opt;
    }

    final bool isCorrect = isCorrectOption(option);
    final bool isSelected = isSelectedOption(option);

    Color borderColor = AppColors.border;
    Color bgColor = Colors.white;
    IconData? icon;
    Color? iconColor;

    if (isSelected && isCorrect) {
      borderColor = AppColors.success;
      bgColor = AppColors.success.withAlpha(30);
      icon = Icons.check_circle;
      iconColor = AppColors.success;
    } else if (isSelected && !isCorrect) {
      borderColor = AppColors.danger;
      bgColor = AppColors.danger.withAlpha(30);
      icon = Icons.cancel;
      iconColor = AppColors.danger;
    } else if (!isSelected && isCorrect) {
      borderColor = AppColors.success;
      bgColor = AppColors.success.withAlpha(30);
      icon = Icons.check_circle_outline;
      iconColor = AppColors.success;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8), border: Border.all(color: borderColor, width: 1)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(option, style: AppStyles.bodyText),
          if (icon != null) Icon(icon, color: iconColor),
        ],
      ),
    );
  }

  Widget _buildDescriptiveAnswer(Question question) {
    final hasCorrectAnswer = question.correctAnswer != null && (question.correctAnswer as String).isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppText.yourAnswer, style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: AppStyles.box(),
          child: Text(question.studentAnswer as String? ?? AppText.notAnswered, style: AppStyles.bodyText),
        ),
        if (hasCorrectAnswer) ...[
          const SizedBox(height: 16),
          Text(AppText.correctAnswer, style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.bold, color: AppColors.success)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: AppStyles.box(),
            child: Text(question.correctAnswer as String, style: AppStyles.bodyText),
          ),
        ]
      ],
    );
  }
}
