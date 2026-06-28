import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/theme/app_colors.dart';

class Alert {
  static void show(
    String title,
    String message, {
    Color? backgroundColor,
    Color? textColor,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor ?? AppColors.error.withAlpha(242),
      colorText: textColor ?? Colors.white,
      borderRadius: 12,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      icon: icon != null ? Icon(icon, color: textColor ?? Colors.white, size: 28) : null,
      shouldIconPulse: false,
      duration: duration,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInCubic,
      animationDuration: const Duration(milliseconds: 500),
      boxShadows: [
        BoxShadow(color: Colors.black.withAlpha(38), blurRadius: 12, offset: const Offset(0, 4)),
      ],
      mainButton: TextButton(
        onPressed: () => Get.back(),
        child: Icon(Icons.close_rounded, color: textColor ?? Colors.white, size: 20),
        // child: Text('Dismiss', style: TextStyle(color: textColor ?? Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  static void success(String title, String message) {
    show(
      title,
      message,
      backgroundColor: const Color(0xFF10B981).withAlpha(242), // Green (~95% opacity)
      textColor: Colors.white,
      icon: Icons.check_circle_rounded,
    );
  }

  static void error(String title, String message) {
    show(
      title,
      message,
      backgroundColor: const Color(0xFFEF4444).withAlpha(242), // Red (~95% opacity)
      textColor: Colors.white,
      icon: Icons.error_rounded,
    );
  }

  static void info(String title, String message) {
    show(
      title,
      message,
      backgroundColor: const Color(0xFF3B82F6).withAlpha(242), // Blue (~95% opacity)
      textColor: Colors.white,
      icon: Icons.info_rounded,
    );
  }

  static void warning(String title, String message) {
    show(
      title,
      message,
      backgroundColor: const Color(0xFFF59E0B).withAlpha(242), // Amber (~95% opacity)
      textColor: Colors.white,
      icon: Icons.warning_rounded,
    );
  }
}
