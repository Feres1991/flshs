import 'package:flutter/material.dart';
import 'package:my_school/theme/color_set.dart';

ColorSet getColorSet(Color base, {double opacity = 0.1}) {
  final int alpha = (opacity * 255).clamp(0, 255).toInt();
  // final isDark = ThemeData.estimateBrightnessForColor(base) == Brightness.dark;

  return ColorSet(
    bg: base.withAlpha(alpha),
    border: base.withAlpha((alpha + 10).clamp(0, 255).toInt()),
    text: base,
  );
}

// ColorSet getColorSet(Color base, {double opacity = 0.1}) {
//   final int alpha = (opacity * 255).clamp(0, 255).toInt();

//   // Estimate brightness of the base color
//   final isDark = ThemeData.estimateBrightnessForColor(base) == Brightness.dark;

//   // Background = base color but transparent
//   final bg = base.withAlpha(alpha);

//   // Border = slightly stronger than bg, but still visible
//   final border = isDark
//       ? base.withAlpha((alpha + 40).clamp(0, 255).toInt()) // lighter border on dark
//       : base.withAlpha((alpha + 20).clamp(0, 255).toInt()); // darker border on light

//   // Text = opposite brightness for readability
//   final text = isDark ? Colors.white : Colors.black;

//   return ColorSet(
//     bg: bg,
//     border: border,
//     text: text,
//   );
// }
