import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_school/theme/app_colors.dart';

class AppStyles {
  // Text styles
  static TextStyle font({double size = 14, Color color = Colors.black, FontWeight weight = FontWeight.normal}) {
    return GoogleFonts.poppins(fontSize: size.sp, fontWeight: weight, color: color);
  }

  static TextStyle titleText = GoogleFonts.poppins(fontSize: 18.sp, fontWeight: FontWeight.w600, color: AppColors.text);

  static TextStyle bodyText = GoogleFonts.poppins(fontSize: 16.sp, fontWeight: FontWeight.normal, color: AppColors.text);

  static TextStyle smallText = GoogleFonts.poppins(fontSize: 14.sp, fontWeight: FontWeight.w400, color: AppColors.secondary);

  static TextStyle errorText = GoogleFonts.poppins(fontSize: 12.sp, fontWeight: FontWeight.w400, color: AppColors.error);

  static TextStyle caption = GoogleFonts.poppins(fontSize: 11.sp, fontWeight: FontWeight.w300, color: AppColors.grey);

  static BorderRadius borderRadius({double radius = 8, bool r = true}) => r ? BorderRadius.circular(radius).r : BorderRadius.circular(radius);

  static TextStyle errorTextStyle = TextStyle(fontSize: 12.sp, color: Colors.red);

  // Outline input border
  static OutlineInputBorder inputOutline({Color color = AppColors.border, double? width, double radius = 8}) {
    return OutlineInputBorder(borderRadius: borderRadius(radius: radius), borderSide: BorderSide(color: color, width: width ?? 1.0.w));
  }

  static InputDecoration input({Widget? suffix, Widget? prefix, String? label, String? hint}) {
    return InputDecoration(
      isDense: true,
      labelText: label,
      labelStyle: TextStyle(fontSize: 14.sp),
      hintText: hint,
      hintStyle: TextStyle(color: AppColors.muted, fontSize: 14.sp),
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
      errorStyle: font(color: AppColors.danger),
      border: const OutlineInputBorder(borderSide: BorderSide.none),
      enabledBorder: inputOutline(),
      focusedBorder: inputOutline(color: AppColors.primary, width: 1.2.w),
      errorBorder: inputOutline(color: AppColors.danger),
      focusedErrorBorder: inputOutline(color: AppColors.danger, width: 1.2.w),
      prefixIcon: prefix != null ? Padding(padding: REdgeInsets.all(12).r, child: prefix) : null,
      suffixIcon: suffix != null ? SizedBox(width: 24.w, child: Center(child: suffix)) : null,
    );
  }

  // Box decoration for cards/containers
  static BoxDecoration box({Color color = AppColors.white}) {
    return BoxDecoration(
      color: color,
      border: Border.all(color: AppColors.border, width: 1.w),
      borderRadius: borderRadius(radius: 12),
    );
  }
}
