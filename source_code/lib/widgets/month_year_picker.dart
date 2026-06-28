import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_label.dart';

class MonthYearPicker extends StatefulWidget {
  final DateTime initialDate;
  final ValueChanged<DateTime> onChanged;

  MonthYearPicker({
    super.key,
    DateTime? initialDate,
    required this.onChanged,
  }) : initialDate = initialDate ?? DateTime.now();

  @override
  State<MonthYearPicker> createState() => _MonthYearPickerState();
}

class _MonthYearPickerState extends State<MonthYearPicker> {
  late int selectedMonth;
  late int selectedYear;
  late ScrollController _yearScrollController;

  final List<String> months = [AppText.jan, AppText.feb, AppText.mar, AppText.apr, AppText.may, AppText.jun, AppText.jul, AppText.aug, AppText.sep, AppText.oct, AppText.nov, AppText.dec];

  @override
  void initState() {
    super.initState();
    selectedMonth = widget.initialDate.month;
    selectedYear = widget.initialDate.year;
  }

  @override
  void dispose() {
    _yearScrollController.dispose();
    super.dispose();
  }

  void _onConfirm() {
    widget.onChanged(DateTime(selectedYear, selectedMonth));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- Header ---
            Text(AppText.selectMonthYear, style: AppStyles.titleText),
            const SizedBox(height: 16),

            // --- Month Grid ---
            GridView.count(
              crossAxisCount: 3, // 👈 always 3 per row
              shrinkWrap: true, // make it fit its content
              physics: const NeverScrollableScrollPhysics(), // disable inner scrolling
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 2.5,
              children: List.generate(12, (index) {
                final isSelected = selectedMonth == index + 1;

                return AppLabel(
                  months[index],
                  color: isSelected ? AppColors.primary : AppColors.muted.withAlpha(20),
                  padding: EdgeInsets.zero,
                  onTap: () => setState(() => selectedMonth = index + 1),
                );
              }),
            ),

            const SizedBox(height: 20),

            // --- Year Selector ---
            Row(
              spacing: 5.sp,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => selectedYear--)),
                AppLabel((selectedYear - 1).toString(), color: AppColors.muted.withAlpha(20), onTap: () => setState(() => selectedYear--)),
                AppLabel("$selectedYear"),
                AppLabel((selectedYear + 1).toString(), color: AppColors.muted.withAlpha(20), onTap: () => setState(() => selectedYear++)),
                IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => setState(() => selectedYear++)),
              ],
            ),

            const SizedBox(height: 20),

            // --- Action Buttons ---
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: Text(AppText.cancel)),
                ElevatedButton(
                  onPressed: _onConfirm,
                  style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  child: Text(AppText.confirm),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
