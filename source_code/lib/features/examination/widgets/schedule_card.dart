import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:my_school/features/examination/models/examination_model.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';

class ScheduleCard extends StatelessWidget {
  final Schedule schedule;
  const ScheduleCard(this.schedule, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppStyles.box(),
      child: Row(
        children: [
          Container(
            width: 65.w,
            height: 65.h,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(DateFormat('MMM').format(schedule.date), style: AppStyles.bodyText.copyWith(color: Colors.white)),
                Text(DateFormat('dd').format(schedule.date), style: AppStyles.titleText.copyWith(color: Colors.white)),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(schedule.subject, style: AppStyles.titleText.copyWith(fontSize: 16)),
                SizedBox(height: 4.h),
                Text('${AppText.time}: ${DateFormat.jm().format(DateFormat('HH:mm:ss').parse(schedule.start))} - ${DateFormat.jm().format(DateFormat('HH:mm:ss').parse(schedule.end))}', style: AppStyles.bodyText.copyWith(color: AppColors.primary)),
                SizedBox(height: 4.h),
                Text('${AppText.room}: ${schedule.room}', style: AppStyles.bodyText.copyWith(color: AppColors.danger)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
