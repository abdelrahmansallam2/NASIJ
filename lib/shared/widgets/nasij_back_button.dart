import 'package:flutter/material.dart';

class NasijBackButton extends StatelessWidget {
  const NasijBackButton({
    super.key,
    required this.onPressed,
    this.color = defaultColor,
    this.scale = 1,
  });

  final VoidCallback? onPressed;
  final Color color;
  final double scale;

  static const Color defaultColor = Color(0xFF164B3F);
  static const double targetSize = 48;
  static const double iconSize = 24;

  @override
  Widget build(BuildContext context) {
    final size = targetSize * scale;
    return SizedBox(
      width: size,
      height: size,
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: BoxConstraints.tight(Size(size, size)),
        iconSize: iconSize * scale,
        icon: Icon(Icons.arrow_back, color: color, size: iconSize * scale),
      ),
    );
  }
}
