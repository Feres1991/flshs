import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/theme/color_set.dart';
import 'package:my_school/utils/color_utils.dart';

class AppLabel extends StatelessWidget {
  final String text;
  final Color color;
  final bool light;
  final bool rounded;
  final bool expandable; // NEW: allow auto expand
  final TextStyle? textStyle;
  final EdgeInsetsGeometry? padding;
  final Widget? prefix;
  final VoidCallback? onTap;

  const AppLabel(
    this.text, {
    this.color = AppColors.primary,
    this.light = false,
    this.rounded = false,
    this.expandable = false, // default: not expandable
    this.textStyle,
    this.padding,
    this.prefix,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Estimate brightness of the base color
    final isDark = ThemeData.estimateBrightnessForColor(color) == Brightness.dark;

    final textColor = isDark ? Colors.white : Colors.black;

    final ColorSet colorSet = getColorSet(color);

    final BorderRadius borderRadius = BorderRadius.circular(rounded ? 400.r : 10.r);
    final TextStyle style = textStyle ?? AppStyles.font(color: light ? colorSet.text : textColor, weight: FontWeight.w500);

    final BoxDecoration decoration = BoxDecoration(
      color: light ? colorSet.bg : color,
      borderRadius: borderRadius,
      border: light ? Border.all(color: colorSet.border) : null,
    );

    final labelContent = Row(
      mainAxisSize: expandable ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 4.w,
      children: [
        if (prefix != null) prefix!,
        Flexible(
          child: Text(
            text,
            style: style,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );

    final label = Container(
      width: expandable ? double.infinity : null,
      padding: padding ?? EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
      decoration: decoration,
      child: labelContent,
    );

    return onTap != null ? InkWell(onTap: onTap, borderRadius: borderRadius, child: label) : label;
  }
}
