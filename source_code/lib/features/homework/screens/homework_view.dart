import 'package:flutter/material.dart';
import 'package:my_school/features/homework/models/homework_model.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/date_utils.dart';
import 'package:my_school/utils/strings.dart';

class HomeworkModalContent extends StatelessWidget {
  final HomeworkModel homework;

  const HomeworkModalContent({super.key, required this.homework});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Placeholder for image or preview
            // Container(
            //   height: 150,
            //   width: double.infinity,
            //   decoration: BoxDecoration(
            //     color: Colors.grey[300],
            //     borderRadius: BorderRadius.circular(10),
            //   ),
            // ),
            // const SizedBox(height: 16),

            Text(homework.title, style: AppStyles.titleText),

            const SizedBox(height: 6),

            Text('${AppText.createdBy}: ${homework.creator.name}', style: AppStyles.smallText),
            const SizedBox(height: 4),
            Text('${AppText.submissionDate}: ${friendlyDate(homework.submissionDate)}', style: AppStyles.font(color: AppColors.danger)),

            Text('${AppText.marks}:  ${homework.marks}'),
            //
            const SizedBox(height: 12),
            Text(homework.instructions),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.check, color: Colors.blue),
                  label: const Text("Ok"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary.withAlpha(10),
                    foregroundColor: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
