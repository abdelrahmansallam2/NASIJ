import 'package:flutter/material.dart';

class RegistrationFieldStyle {
  static const Color background = Color(0xFFF7F5F0);
  static const Color labelGreen = Color(0xFF164B3F);
  static const Color hint = Color(0xFF707070);
  static const Color border = Color(0xFF8A8A8A);
  static const Color error = Color(0xFFB3261E);

  static Color foregroundFor(Color fill) {
    return ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
        ? const Color(0xFFF7F5F0)
        : const Color(0xFF202020);
  }

  static TextStyle textStyle({required double s, required Color fill}) {
    final color = foregroundFor(fill);
    return TextStyle(
      fontFamily: 'Inter',
      fontSize: 16 * s,
      fontWeight: FontWeight.w400,
      height: 24 / 16,
      color: color,
    );
  }

  static InputDecoration decoration({
    required double s,
    required String hintText,
    required Color fill,
  }) {
    final baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12 * s),
      borderSide: BorderSide(color: border, width: 1 * s),
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12 * s),
      borderSide: BorderSide(color: error, width: 1 * s),
    );
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 16 * s,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
        color: hint,
      ),
      filled: true,
      fillColor: fill,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16 * s,
        vertical: 16 * s,
      ),
      border: baseBorder,
      enabledBorder: baseBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12 * s),
        borderSide: BorderSide(color: labelGreen, width: 1.5 * s),
      ),
      errorBorder: errorBorder,
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12 * s),
        borderSide: BorderSide(color: error, width: 1.5 * s),
      ),
      errorStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 12 * s,
        height: 16 / 12,
        color: error,
      ),
    );
  }
}
