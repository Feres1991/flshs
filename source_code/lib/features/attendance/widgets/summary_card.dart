import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/widgets/dot.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.title, required this.value, required this.color, this.expanded = true});

  final String title;
  final int value;
  final Color color;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 10.w),
      decoration: AppStyles.box().copyWith(borderRadius: BorderRadius.all(Radius.circular(5.sp))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(spacing: 5, children: [Dot(color: color), Text(title, style: AppStyles.font(size: 15, color: AppColors.muted))]),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(value.toString(), style: AppStyles.font(size: 16.sp, weight: FontWeight.w600, color: color)),
          ),
        ],
      ),
    );

    return expanded ? Expanded(child: card) : card;
  }
}
