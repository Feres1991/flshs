import 'package:flutter/material.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/utils/strings.dart';

enum OnlineExamStatus {
  draft,
  scheduled,
  active,
  completed,
  cancelled,
  unknown;

  String get value => name;
  String get label => AppText.trf(value.toLowerCase());

  static OnlineExamStatus from(String value) {
    return OnlineExamStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => OnlineExamStatus.unknown,
    );
  }

  Color get color => switch (this) {
        OnlineExamStatus.completed => AppColors.success,
        OnlineExamStatus.active => AppColors.primary,
        OnlineExamStatus.scheduled => AppColors.info,
        OnlineExamStatus.cancelled => AppColors.danger,
        _ => AppColors.warning,
      };
}