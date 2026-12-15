import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/shared/styles/nasij_text_styles.dart';

void main() {
  test('Inter styles apply exact variable weights and Arabic fallbacks', () {
    final weights = <FontWeight>[
      FontWeight.w400,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.lerp(FontWeight.w600, FontWeight.w700, 0.5)!,
    ];

    for (final weight in weights) {
      final style = NasijTextStyles.inter(
        fontSize: 16,
        fontWeight: weight,
        height: 24 / 16,
      );

      expect(style.fontFamily, 'Inter');
      expect(style.fontWeight, weight);
      expect(style.fontSize, 16);
      expect(style.height, 24 / 16);
      expect(style.fontFamilyFallback, contains('Noto Sans Arabic'));
      expect(style.fontVariations, isNull);

      final changed = style.copyWith(fontWeight: FontWeight.w700);
      expect(changed.fontWeight, FontWeight.w700);
      expect(changed.fontVariations, isNull);
    }
  });

  test('light and dark themes apply Inter with Arabic fallbacks', () {
    for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
      for (final style in <TextStyle?>[
        theme.textTheme.bodyLarge,
        theme.textTheme.bodyMedium,
        theme.textTheme.labelLarge,
        theme.textTheme.titleLarge,
      ]) {
        expect(style?.fontFamily, 'Inter');
        expect(style?.fontFamilyFallback, contains('Noto Sans Arabic'));
      }
    }
  });
}
