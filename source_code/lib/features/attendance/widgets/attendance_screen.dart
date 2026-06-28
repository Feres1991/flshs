import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:my_school/features/attendance/attendance_controller.dart';
import 'package:my_school/features/attendance/attendance_status_enum.dart';
import 'package:my_school/features/attendance/widgets/summary_card.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_label.dart';
import 'package:my_school/widgets/dot.dart';
import 'package:my_school/widgets/month_year_picker.dart';

class AttendanceScreen extends StatelessWidget {
  AttendanceScreen({super.key});

  final AttendanceController controller = Get.put(AttendanceController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        elevation: 0,
        titleSpacing: 0,
        backgroundColor: AppColors.bg,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Get.back()),
        title: Text(AppText.attendance, style: AppStyles.titleText),
        actions: [_showMonthYear(context, controller)],
      ),
      body: Obx(() {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryGrid(controller),
              const SizedBox(height: 24),
              const Text("Attendance Report", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              _buildCalendar(controller),
            ],
          ),
        );
      }),
    );
  }

  Widget _showMonthYear(BuildContext context, AttendanceController controller) {
    return Obx(() {
      final color = AppColors.primary;
      final monthYear = DateFormat("MMM yyyy").format(controller.selectedDate);
      return TextButton.icon(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => MonthYearPicker(initialDate: controller.selectedDate, onChanged: controller.changeMonth),
          );
        },
        icon: Icon(Icons.calendar_today, size: 16.sp, color: color),
        label: Text(monthYear, style: AppStyles.smallText.copyWith(color: color)),
      );
    });
  }

  Widget _buildSummaryGrid(AttendanceController controller) {
    final statuses = AttendanceStatus.values.where((s) => s != AttendanceStatus.unknown).toList();
    final spacing = 10.sp;

    // Break into chunks of 3
    List<Widget> rows = [];
    for (int i = 0; i < statuses.length; i += 3) {
      final chunk = statuses.skip(i).take(3).toList();

      rows.add(
        Row(
          spacing: spacing,
          children: chunk.map((status) {
            return SummaryCard(title: status.label, value: controller.statusCount(status), color: status.color);
          }).toList(),
        ),
      );
    }

    return Column(spacing: spacing, children: rows);
  }

  Widget _buildCalendar(AttendanceController controller) {
    final month = controller.selectedDate;
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final daysInMonth = lastDay.day;

    final weekdays = [AppText.sun, AppText.mon, AppText.tue, AppText.wed, AppText.thu, AppText.fri, AppText.sat];

    List<TableRow> rows = [];

    // Header row
    rows.add(
      TableRow(
        children: weekdays.map((day) {
          return Container(
            padding: EdgeInsets.all(6),
            alignment: Alignment.center,
            child: AppLabel(day, color: AppColors.text, padding: EdgeInsets.zero, expandable: true),
          );
        }).toList(),
      ),
    );

    // Day cells
    List<Widget> cells = [];

    // Empty cells before first day
    for (int i = 0; i < firstDay.weekday % 7; i++) {
      cells.add(const SizedBox.shrink());
    }

    // Days of the month
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      final status = controller.getStatusForDate(date);

      cells.add(
        Container(
          padding: EdgeInsets.all(10.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (status != AttendanceStatus.unknown) Dot(color: status.color, size: 6.w),
              Text(day.toString(), style: AppStyles.smallText),
            ],
          ),
        ),
      );
    }

    // Pad last row with empty cells if needed
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox.shrink());
    }

    // Chunk cells into rows of 7
    for (int i = 0; i < cells.length; i += 7) {
      rows.add(TableRow(children: cells.sublist(i, i + 7)));
    }

    return Table(
      border: TableBorder.all(color: AppColors.muted, width: 0.5),
      children: rows,
    );
  }
}
