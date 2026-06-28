import 'package:flutter/material.dart';

class AppInlineButton extends StatelessWidget {
  final String? text;
  final Widget? icon;
  final VoidCallback onTap;

  final Color color;
  final double spacing;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final MainAxisAlignment alignment;
  final TextStyle? textStyle;

  const AppInlineButton({
    super.key,
    required this.onTap,
    this.text,
    this.icon,
    this.color = Colors.blue,
    this.spacing = 4,
    this.padding = const EdgeInsets.all(8),
    this.margin = const EdgeInsets.all(8),
    this.alignment = MainAxisAlignment.center,
    this.textStyle,
  }) : assert(text != null || icon != null, 'Either text or icon must be provided');

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];

    if (icon != null) {
      children.add(icon!);
    }

    if (icon != null && text != null) {
      children.add(SizedBox(width: spacing));
    }

    if (text != null) {
      children.add(Text(text!, style: textStyle ?? TextStyle(color: color)));
    }

    final btn = Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: alignment, children: children);

    return Container(
      margin: margin,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(padding: padding, child: btn),
        ),
      ),
    );
  }
}
