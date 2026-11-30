import 'package:flutter/material.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

class AppTheme {
  static const Color _seedColor = Color(0xFF1F4D3A);

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: NasijTextStyles.fontFamily,
      fontFamilyFallback: NasijTextStyles.fontFamilyFallback,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
    );
  }

  static ThemeData get dark {
    // Provisional dark palette derived from the NASIJ seed until an approved
    // dark design reference is supplied.
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: NasijTextStyles.fontFamily,
      fontFamilyFallback: NasijTextStyles.fontFamilyFallback,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
    );
  }
}
