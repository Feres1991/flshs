import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:my_school/controllers/settings_controller.dart';
import 'package:my_school/utils/image.dart';

class AppLogo extends StatelessWidget {
  final double width;
  final double height;
  final BoxFit fit;
  final Color? color;
  final bool? dark;

  const AppLogo({super.key, this.width = 150, this.height = 72, this.fit = BoxFit.contain, this.color, this.dark = false});

  @override
  Widget build(BuildContext context) {
    final settingsController = Get.find<SettingsController>();

    return Obx(() {
      final settings = settingsController.settings;
      final bool isDark = dark ?? Theme.of(context).brightness == Brightness.dark;
      final url = isDark ? settings?.darkLogo : settings?.lightLogo;

      return SizedBox(width: width.w, height: height.h, child: _buildLogo(url)); // wrap in a SizedBox for consistent layout
    });
  }

  Widget _buildLogo(String? url) {
    // 1. Return local logo immediately if no valid URL
    if (url == null || url.isEmpty) return _localPlaceholder;

    // 2. Handle both image and SVG fallback dynamically (if backend ever changes)
    if (url.toLowerCase().endsWith('.svg')) {
      return SvgPicture.network(url, fit: fit, colorFilter: colorFilter, placeholderBuilder: (_) => _localPlaceholder);
    }

    // 3. Default cached image for PNG/JPG
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      color: dark == null ? color : null,
      placeholder: (_, __) => _localPlaceholder,
      errorWidget: (_, __, ___) => _localPlaceholder,
    );
  }

  String get fallbackLogo => (dark ?? false) ? logoDark : logoLight;

  Widget get _localPlaceholder {
    if (fallbackLogo.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(fallbackLogo, fit: fit, colorFilter: colorFilter);
    }

    return Image.asset(fallbackLogo, fit: fit, color: (color != null && dark == null) ? color : null);
  }

  ColorFilter? get colorFilter => (color != null && dark == null) ? ColorFilter.mode(color!, BlendMode.srcIn) : null;
}
