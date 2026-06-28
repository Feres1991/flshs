import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/features/homework/homework_controller.dart';
import 'package:my_school/features/homework/models/homework_model.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/date_utils.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/action_confirmation_dialog.dart';
import 'package:my_school/widgets/app_label.dart';

class HomeworkSubmissionScreen extends GetView<HomeworkController> {
  final HomeworkModel homework; // Assuming homework object is passed

  const HomeworkSubmissionScreen({super.key, required this.homework});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Homework Submission'),
        actions: [
          // Only show delete button if homework is completed and submitted
          if (homework.isSubmitted)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                Get.dialog(
                  ActionConfirmationDialog(
                    title: AppText.deleteTitle.replaceAll(':item', AppText.submission),
                    content: AppText.deleteAlertMessage.replaceAll(':item', AppText.submission),
                    onConfirm: () {
                      controller.deleteHomeworkSubmission(homework);
                      Get.back(); // Close the submission screen after deletion
                    },
                    confirmText: AppText.delete,
                  ),
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(homework.title, style: AppStyles.titleText), // Show homework title

            Text(homework.instructions),

            Divider(color: AppColors.muted, thickness: 1, height: 20),

            if (homework.submission?.message != null) _showMessage(),

            if (homework.submission?.attachment != null) _showAttachment(),

            if (homework.submission != null) ...[
              Row(children: [
                Expanded(child: Text('${AppText.submittedAt}: ${friendlyDate(homework.submission!.submittedAt)}', style: AppStyles.font(color: AppColors.primary))),
                AppLabel(homework.status.label, color: homework.status.color, light: true),
              ]),

              if (homework.submission!.mark != null) Text('${AppText.marks}: ${homework.submission!.mark} / ${homework.marks}'), // show marks awarded
            ],
          ],
        ),
      ),
    );
  }

  Widget _showMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppStyles.box(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Text('${AppText.message}:', style: AppStyles.bodyText),
          Text(homework.submission!.message ?? 'N/A', style: AppStyles.smallText),
        ],
      ),
    );
  }

  Widget _showAttachment() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppStyles.box(),
      child: Row(
        spacing: 10,
        children: [
          const Icon(Icons.insert_drive_file, size: 22, color: AppColors.primary),
          Expanded(child: Text(AppText.attachment, style: AppStyles.smallText)),
          TextButton(
            onPressed: () => controller.downloadAttachment(homework.submission!.attachment!),
            child: Text(AppText.view, style: AppStyles.smallText.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}
