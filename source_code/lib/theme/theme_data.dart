import 'package:flutter/material.dart';
import 'package:my_school/theme/app_colors.dart';
import 'app_typography.dart';

class AppTheme {
  static ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.bg,
    primaryColor: AppColors.primary,
    textTheme: AppTypography.lightTextTheme,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
  );

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.black,
    primaryColor: AppColors.primary,
    textTheme: AppTypography.darkTextTheme,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: Brightness.dark),
  );
}
