import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_school/features/attendance/attendance_status_enum.dart';
import 'package:my_school/features/attendance/models/attendance_model.dart';
import 'package:my_school/features/attendance/models/holiday_model.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_label.dart';

class AttendanceCalendar extends StatelessWidget {
  final DateTime selectedDate;
  final List<AttendanceModel> attendanceRecords;
  final List<HolidayModel> holidays;

  const AttendanceCalendar({super.key, required this.selectedDate, required this.attendanceRecords, required this.holidays});

  static List<String> get weekDays => [AppText.sun, AppText.mon, AppText.tue, AppText.wed, AppText.thu, AppText.fri, AppText.sat];

  Widget _buildDot(Color color, {double size = 6}) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(selectedDate.year, selectedDate.month + 1, 0).day;
    final firstDayOfMonth = DateTime(selectedDate.year, selectedDate.month, 1);
    final startingWeekday = firstDayOfMonth.weekday % 7; // Sunday → 0

    return Container(
      decoration: AppStyles.box().copyWith(
        borderRadius: BorderRadius.circular(5.sp),
      ),
      child: Table(
        border: TableBorder.all(color: AppColors.muted, width: 0.5.w),
        children: [
          _buildHeaderRow(),
          ..._buildCalendarRows(daysInMonth, startingWeekday),
        ],
      ),
    );
  }

  /// Header row with weekdays
  TableRow _buildHeaderRow() {
    return TableRow(
      children: weekDays.map((day) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 5.w),
          alignment: Alignment.center,
          child: AppLabel(day, color: AppColors.text, padding: EdgeInsets.zero, expandable: true),
        );
      }).toList(),
    );
  }

  /// Calendar grid rows
  List<TableRow> _buildCalendarRows(int daysInMonth, int startingWeekday) {
    List<Widget> cells = [];

    // Empty slots before the first day
    for (int i = 0; i < startingWeekday; i++) {
      cells.add(const SizedBox.shrink());
    }

    // Add each day
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(selectedDate.year, selectedDate.month, day);

      final attendance = attendanceRecords.firstWhere(
        (e) => e.date.year == date.year && e.date.month == date.month && e.date.day == date.day,
        orElse: () => AttendanceModel(
          id: 0,
          date: date,
          status: AttendanceStatus.unknown,
          note: '',
        ),
      );

      final isHoliday = holidays.any((h) => h.isDateInHoliday(date));

      AttendanceStatus status = isHoliday ? AttendanceStatus.holiday : attendance.status;

      cells.add(
        Container(
          padding: EdgeInsets.all(10.w),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 2.h,
            children: [
              if (status != AttendanceStatus.unknown) _buildDot(status.color),
              Text(day.toString(), style: AppStyles.smallText),
            ],
          ),
        ),
      );
    }

    // Fill trailing empty slots
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox.shrink());
    }

    // Split into rows of 7
    return List.generate(cells.length ~/ 7, (i) {
      final rowCells = cells.sublist(i * 7, i * 7 + 7);
      return TableRow(children: rowCells);
    });
  }
}
