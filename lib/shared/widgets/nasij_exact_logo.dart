import 'package:flutter/material.dart';

class NasijExactLogo extends StatelessWidget {
  const NasijExactLogo({
    super.key,
    this.height = 28,
    this.width,
    this.fit = BoxFit.contain,
  });

  final double? height;
  final double? width;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logos/nasij_wordmark.png',
      height: height,
      width: width,
      fit: fit,
      semanticLabel: 'NASIJ',
    );
  }
}
