import 'package:flutter/material.dart';

class AppShadows {
  static Color _shadowColor({double opacity = 0.05, Color color = Colors.black}) {
    final double alpha = (opacity * 255).clamp(0, 255).toDouble();
    return color.withValues(alpha: alpha);
  }

  static List<BoxShadow> light = [
    BoxShadow(color: _shadowColor(opacity: 0.05), offset: Offset(0, 2), blurRadius: 4),
  ];

  static List<BoxShadow> medium = [
    BoxShadow(color: _shadowColor(opacity: 0.1), offset: Offset(0, 4), blurRadius: 8),
  ];

  static List<BoxShadow> heavy = [
    BoxShadow(color: _shadowColor(opacity: 0.15), offset: Offset(0, 6), blurRadius: 12),
  ];
}
