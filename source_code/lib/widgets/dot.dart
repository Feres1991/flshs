import 'package:flutter/widgets.dart';
import 'package:my_school/theme/app_colors.dart';

class Dot extends StatelessWidget {
  final Color color;
  final double size;

  const Dot({super.key, this.color = AppColors.primary, this.size = 8});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
