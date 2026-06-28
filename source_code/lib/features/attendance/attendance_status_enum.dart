import 'package:flutter/material.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/utils/strings.dart';

enum AttendanceStatus {
  present,
  absent,
  late,
  halfDay,
  holiday,
  unknown;

  static AttendanceStatus from(String value) {
    return AttendanceStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase().replaceAll('_', ''),
      orElse: () => AttendanceStatus.unknown,
    );
  }

  Color get color => switch (this) {
        AttendanceStatus.present => AppColors.primary,
        AttendanceStatus.absent => AppColors.danger,
        AttendanceStatus.late => AppColors.warning,
        AttendanceStatus.halfDay => AppColors.success,
        AttendanceStatus.holiday => AppColors.secondary,
        AttendanceStatus.unknown => AppColors.border,
      };

  String get label => switch (this) {
        AttendanceStatus.present => AppText.present,
        AttendanceStatus.absent => AppText.absent,
        AttendanceStatus.late => AppText.late,
        AttendanceStatus.halfDay => AppText.halfDay,
        AttendanceStatus.holiday => AppText.holiday,
        AttendanceStatus.unknown => AppText.unknown,
      };
}
