import 'package:flutter/material.dart';

class NasijTextStyles {
  static const String fontFamily = 'Inter';
  static const List<String> fontFamilyFallback = <String>[
    'Noto Sans Arabic',
    'Noto Naskh Arabic',
    'Geeza Pro',
    'Arial',
  ];

  static TextStyle inter({
    required double fontSize,
    required double height,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      color: color,
    );
  }

  /// Editorial serif used by the atelier banners. Arabic falls back to the
  /// bundled Arabic fallbacks, which are also serif-flavoured.
  static const String serifFamily = 'Cormorant Garamond';

  static TextStyle serif({
    required double fontSize,
    required double height,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: serifFamily,
      fontFamilyFallback: fontFamilyFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      color: color,
    );
  }
}
