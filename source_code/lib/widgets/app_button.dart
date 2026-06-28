import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';

enum ButtonType {
  primary(text: AppColors.white, bg: AppColors.primary, border: AppColors.primary),
  secondary(text: AppColors.white, bg: AppColors.secondary, border: AppColors.secondary),
  success(text: AppColors.white, bg: AppColors.success, border: AppColors.success),
  danger(text: AppColors.white, bg: AppColors.danger, border: AppColors.danger);
  // light(text: AppColors.primary, bg: AppColors.primary.withOpacity(0.1), border: AppColors.border.withOpacity(0.1));

  final Color text;
  final Color bg;
  final Color border;

  const ButtonType({required this.text, required this.bg, required this.border}); // Constructor for button types with colors

  Map<String, Color> get colors => {'text': text, 'bg': bg, 'border': border}; // Returns a map of colors for the button type

  /// Returns a lightened color map for this button type
  Map<String, Color> lightColors([double opacity = 0.1]) {
    final int alpha = (opacity * 255).clamp(0, 255).toInt();
    return {'text': bg, 'bg': bg.withAlpha(alpha), 'border': border.withAlpha(alpha)};
  }

  /// Dimmed version using 30% opacity
  Map<String, Color> dimmedColors() => lightColors(0.3);
}

class AppButton extends StatelessWidget {
  final String text;
  final bool isLoading;
  final ButtonType type;
  final bool isOutlined;
  final Widget? icon;
  final double borderRadius;
  final double py;
  final double px;
  final double fontSize;
  final FontWeight fontWeight;
  final double? width;
  final Alignment alignment;
  final bool isLight;

  const AppButton(
    this.text, {
    super.key,
    this.isLoading = false,
    this.icon,
    this.width,
    this.py = 14,
    this.px = 0,
    this.fontSize = 16,
    this.borderRadius = 8,
    this.isOutlined = false,
    this.type = ButtonType.primary,
    this.fontWeight = FontWeight.normal,
    this.alignment = Alignment.center,
    this.isLight = false,
  });

  Map<String, Color> _resolveColors() {
    final colors = isLight ? type.lightColors() : type.colors;
    return {
      'bg': isOutlined ? Colors.transparent : colors['bg']!,
      'text': isOutlined ? colors['bg']! : colors['text']!,
      'border': isOutlined ? colors['bg']! : colors['border']!,
    };
  }

  @override
  Widget build(BuildContext context) {
    // Determine colors based on button type and outlined state
    // final bgColor = isOutlined ? Colors.transparent : type.bg;
    // final textColor = isOutlined ? bgColor : type.text;
    // final borderColor = isOutlined ? bgColor : Colors.transparent;

    final resolved = _resolveColors();
    final bgColor = resolved['bg']!;
    final textColor = resolved['text']!;
    final borderColor = resolved['border']!;

    final decoration = BoxDecoration(
      color: isLoading ? AppColors.muted : bgColor,
      borderRadius: BorderRadius.circular(borderRadius.r),
      border: Border.all(color: isLoading ? AppColors.muted : borderColor, width: 1.2),
    );

    final loader = SizedBox(
      width: fontSize,
      height: fontSize,
      child: CircularProgressIndicator(strokeWidth: 2, color: textColor),
    );

    final btn = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[icon!, SizedBox(width: 8.w)],
        Text(text, style: AppStyles.font(color: textColor, size: fontSize.sp, weight: fontWeight)),
        if (isLoading) ...[SizedBox(width: 8.w), loader],
      ],
    );

    return Container(
      width: width ?? double.infinity,
      padding: EdgeInsets.symmetric(vertical: py.h, horizontal: px.w),
      decoration: decoration,
      alignment: alignment,
      child: btn,
    );
  }
}
