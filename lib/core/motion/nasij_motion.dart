import 'package:flutter/material.dart';

/// Shared timing and easing for the NASIJ customer experience.
abstract final class NasijMotion {
  static const Duration micro = Duration(milliseconds: 180);
  static const Duration element = Duration(milliseconds: 240);
  static const Duration screen = Duration(milliseconds: 320);
  static const Duration cardEntrance = Duration(milliseconds: 440);
  static const Duration sectionReveal = Duration(milliseconds: 520);
  static const Duration image = Duration(milliseconds: 400);
  static const Duration heroEntrance = Duration(milliseconds: 980);
  static const Duration sheetEntrance = Duration(milliseconds: 320);
  static const Duration sheetExit = Duration(milliseconds: 260);
  static const Duration scrollToSection = Duration(milliseconds: 460);
  static const Duration scrollToTop = Duration(milliseconds: 420);
  static const Duration shimmer = Duration(milliseconds: 1350);
  static const Duration staggerInterval = Duration(milliseconds: 62);

  static const Curve standard = Curves.easeInOutCubic;
  static const Curve enter = Curves.easeOutCubic;
  static const Curve emphasized = Curves.fastOutSlowIn;

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;
}
