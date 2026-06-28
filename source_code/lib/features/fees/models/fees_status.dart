import 'package:flutter/material.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/utils/strings.dart';

enum FeesStatus {
  unknown,
  paid,
  partial,
  overPaid,
  unpaid;

  String get value => name;
  String get label => AppText.trf(value.toLowerCase());

  static FeesStatus from(String value) {
    return FeesStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => FeesStatus.unknown,
    );
  }

  Color get color => switch (this) {
        FeesStatus.paid => AppColors.success,
        FeesStatus.partial => AppColors.warning,
        FeesStatus.unpaid => AppColors.danger,  
        FeesStatus.overPaid => AppColors.danger,
        FeesStatus.unknown => AppColors.muted,
      };
}
