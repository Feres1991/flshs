import 'package:flutter/material.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/utils/strings.dart';

enum HomeworkStatus {
  unknown,
  upcoming,
  pending,
  completed,
  dateOver;

  String get value => name; // e.g.
  String get label => AppText.trf(value.toLowerCase()); // e.g. "Pending" translated

  // String get value => toString().split('.').last.toLowerCase();
  // String get label => value[0].toUpperCase() + value.substring(1); // e.g. "Pending"

  static HomeworkStatus from(String value) {
    return HomeworkStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => HomeworkStatus.unknown,
    );
  }

  Color get color => switch (this) {
        HomeworkStatus.completed => AppColors.success,
        HomeworkStatus.dateOver => AppColors.danger,
        HomeworkStatus.upcoming => AppColors.primary,
        HomeworkStatus.pending || HomeworkStatus.unknown => AppColors.warning,
      };
}
