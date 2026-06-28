import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_school/theme/app_colors.dart';

class AppTypography {
  static final TextTheme lightTextTheme = TextTheme(
    headlineLarge: GoogleFonts.poppins(fontSize: 32.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
    titleMedium: GoogleFonts.poppins(fontSize: 18.sp, fontWeight: FontWeight.w600, color: AppColors.primary),
    bodyLarge: GoogleFonts.poppins(fontSize: 16.sp, fontWeight: FontWeight.normal, color: AppColors.primary),
    bodySmall: GoogleFonts.poppins(fontSize: 12.sp, fontWeight: FontWeight.w400, color: AppColors.secondary),
    labelLarge: GoogleFonts.poppins(fontSize: 14.sp, fontWeight: FontWeight.w500, color: AppColors.white),
  );

  static final TextTheme darkTextTheme = TextTheme(
    headlineLarge: GoogleFonts.poppins(fontSize: 32.sp, fontWeight: FontWeight.bold, color: AppColors.white),
    titleMedium: GoogleFonts.poppins(fontSize: 18.sp, fontWeight: FontWeight.w600, color: AppColors.white),
    bodyLarge: GoogleFonts.poppins(fontSize: 16.sp, fontWeight: FontWeight.normal, color: AppColors.white),
    bodySmall: GoogleFonts.poppins(fontSize: 12.sp, fontWeight: FontWeight.w400, color: AppColors.white),
    labelLarge: GoogleFonts.poppins(fontSize: 14.sp, fontWeight: FontWeight.w500, color: AppColors.white),
  );
}
