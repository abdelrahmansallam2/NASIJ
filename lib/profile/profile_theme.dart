import 'package:flutter/material.dart';

/// Colors estimated by eye from the NASIJ profile screenshots.
/// Replace any value with the exact hex from Figma if it differs.
abstract final class NasijColors {
  static const Color background = Color(0xFFF4F2EA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE9E6DA);
  static const Color divider = Color(0xFFE9E6DA);
  static const Color primary = Color(0xFF1B4D3E);
  static const Color primaryTint = Color(0xFFD3E3D8);
  static const Color sage = Color(0xFFD8E0D5);
  static const Color sageBorder = Color(0xFFC4D1C6);
  static const Color textPrimary = Color(0xFF16231E);
  static const Color textMuted = Color(0xFF6B776F);
  static const Color navBackground = Color(0xFFFBFAF6);
  static const Color notificationDot = Color(0xFFE5484D);
  static const Color moodBoxBackground = Color(0xFFF1EFE6);
}

/// Corner radii used across the profile page.
abstract final class NasijRadii {
  static const BorderRadius card = BorderRadius.all(Radius.circular(20));
  static const BorderRadius tile = BorderRadius.all(Radius.circular(12));
  static const BorderRadius swatch = BorderRadius.all(Radius.circular(10));
  static const BorderRadius moodBox = BorderRadius.all(Radius.circular(14));
}

/// Shared spacing values (design pixels).
abstract final class NasijSpacing {
  static const double pageHorizontal = 24;
  static const double sectionGap = 26;
  static const double headerToContent = 8;
  static const double cardGap = 12;
}

/// Soft shadows for cards and the floating bottom bar.
abstract final class NasijShadows {
  static const BoxShadow card = BoxShadow(
    color: Color(0x0F1B4D3E),
    blurRadius: 16,
    offset: Offset(0, 4),
  );
  static const BoxShadow nav = BoxShadow(
    color: Color(0x261B4D3E),
    blurRadius: 24,
    offset: Offset(0, 8),
  );
}

/// Set [fontFamily] to a registered custom font to override Flutter's default.
abstract final class NasijText {
  static const String? fontFamily = null;

  static const TextStyle logo = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w900,
    letterSpacing: -1,
    height: 1,
    color: NasijColors.primary,
  );
  static const TextStyle eyebrow = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
    color: NasijColors.primary,
  );
  static const TextStyle pageTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.15,
    color: NasijColors.primary,
  );
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: NasijColors.primary,
  );
  static const TextStyle action = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: NasijColors.primary,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: NasijColors.textMuted,
  );
  static const TextStyle captionSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: NasijColors.textMuted,
  );
  static const TextStyle microLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
    color: NasijColors.textMuted,
  );
  static const TextStyle pillLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: NasijColors.primary,
  );
  static const TextStyle cardTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: NasijColors.textPrimary,
  );
  static const TextStyle rowTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: NasijColors.textPrimary,
  );
  static const TextStyle fieldValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: NasijColors.textPrimary,
  );
  static const TextStyle statValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: NasijColors.textPrimary,
  );
  static const TextStyle tileValue = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: NasijColors.textPrimary,
  );
  static const TextStyle signOut = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: NasijColors.textMuted,
  );
}
