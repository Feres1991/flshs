import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/features/homework/homework_controller.dart';
import 'package:my_school/features/homework/models/homework_model.dart';
import 'package:my_school/features/homework/models/homework_status.dart';
import 'package:my_school/features/homework/screens/homework_submission.dart';
import 'package:my_school/features/homework/screens/homework_submit_form.dart';
import 'package:my_school/features/homework/screens/homework_view.dart';
import 'package:my_school/screens/calendar/calendar_screen.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/date_utils.dart';
import 'package:my_school/utils/image.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_label.dart';
import 'package:my_school/widgets/no_data.dart';

class HomeworkScreen extends StatelessWidget {
  const HomeworkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeworkController());

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Obx(() {
        if (controller.isFetching && controller.homeworks.isEmpty) return const Center(child: CircularProgressIndicator());

        final homeworks = controller.filteredHomeworks;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, controller),
            const SizedBox(height: 5),
            Expanded(
              child: homeworks.isEmpty && !controller.hasMore
                  ? NoData()
                  : RefreshIndicator(
                      onRefresh: controller.refreshHomeworks,
                      child: _buildHomeworkList(homeworks, controller),
                    ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildHeader(BuildContext context, HomeworkController controller) {
    return AppBar(
      automaticallyImplyLeading: true,
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      title: Text(AppText.homework, style: AppStyles.bodyText),
      actions: [
        // Bouton Calendrier
        IconButton(
          icon: Icon(Icons.calendar_month, color: AppColors.primary),
          onPressed: () => Get.to(() => const CalendarScreen()),
          tooltip: 'Voir mon calendrier',
        ),

        // Dropdown pour filtrer par statut
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: DropdownButtonHideUnderline(
            child: Obx(() => DropdownButton<HomeworkStatus?>(
                  value: controller.selectedStatus,
                  dropdownColor: Colors.white,
                  icon: Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                  style: AppStyles.smallText.copyWith(color: AppColors.primary),
                  onChanged: controller.onStatusChanged,
                  items: [
                    DropdownMenuItem(value: null, child: Text(AppText.allStatus)),
                    ...HomeworkStatus.values.where((e) => e != HomeworkStatus.unknown).map((status) => DropdownMenuItem(value: status, child: Text(status.label))),
                  ],
                )),
          ),
        ),
      ],
    );
  }

  Widget _buildHomeworkCard(HomeworkModel homework, HomeworkController controller) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppStyles.box(),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(homework.subject.name, style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.w600))),
                  AppLabel(homework.status.label, color: homework.status.color, rounded: true, light: true),
                ],
              ),
              const SizedBox(height: 6),
              Text('${AppText.createdBy}: ${homework.creator.name}', style: AppStyles.smallText),
              const SizedBox(height: 4),
              Text('${AppText.startDate}: ${friendlyDate(homework.scheduleDate)}', style: AppStyles.font(color: AppColors.primary)),
              Text('${AppText.endDate}: ${friendlyDate(homework.submissionDate)}', style: AppStyles.font(color: AppColors.danger)),
              if (homework.attachmentUrl != null) ...[
                const SizedBox(height: 8),
                AppLabel(
                  AppText.attachment,
                  prefix: Img.icon(IconPath.download, color: AppColors.bg, size: 16),
                  onTap: () => controller.downloadAttachment(homework.attachmentUrl!),
                ),
              ],
            ],
          ),
          if (homework.isSubmissionOpen)
            Positioned(
              bottom: 0,
              right: 0,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(shape: const CircleBorder(), padding: const EdgeInsets.all(12)),
                onPressed: () => showSubmitForm(homework),
                child: Icon(Icons.upload_file, size: 20, color: AppColors.primary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHomeworkList(List<HomeworkModel> homeworks, HomeworkController controller) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            controller: controller.scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: homeworks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final homework = homeworks[index];
              return GestureDetector(
                onTap: () {
                  if (homework.status == HomeworkStatus.completed) {
                    Get.to(() => HomeworkSubmissionScreen(homework: homework));
                  } else {
                    showHomeworkModal(context, homework);
                  }
                },
                child: _buildHomeworkCard(homework, controller),
              );
            },
          ),
        ),

        if (controller.isFetching) const Center(child: CircularProgressIndicator(padding: EdgeInsets.all(8))) // show spinner
      ],
    );
  }

  void showHomeworkModal(BuildContext context, HomeworkModel homework) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: HomeworkModalContent(homework: homework),
      ),
    );
  }

  Future showSubmitForm(HomeworkModel homework) {
    return showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => HomeworkSubmitForm(homework: homework),
    );
  }
}
