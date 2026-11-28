import 'dart:ui';

import 'package:flutter/widgets.dart';

/// Shared background glows for NASIJ onboarding/auth intro screens.
/// Reference viewport: 390 x 844.
class NasijBackgroundGlows extends StatelessWidget {
  const NasijBackgroundGlows({super.key});

  static const Key upperKey = Key('nasij-glow-upper');
  static const Key lowerKey = Key('nasij-glow-lower');

  static const double referenceWidth = 390;
  static const double referenceHeight = 844;
  static const double glowWidth = 194;
  static const double glowHeight = 288;
  static const double blurSigma = 47;
  static const Color glowColor = Color(0x0F0C9A7A); // #0C9A7A @ 6%

  static const Rect upperBounds = Rect.fromLTWH(278, 70, glowWidth, glowHeight);
  static const Rect lowerBounds = Rect.fromLTWH(
    -66,
    414,
    glowWidth,
    glowHeight,
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final s = w / referenceWidth;
        final sigma = blurSigma * s;
        final pad = sigma * 3;

        Widget glow({
          required Key key,
          required double left,
          required double top,
        }) {
          final gw = glowWidth * s;
          final gh = glowHeight * s;
          return Positioned(
            key: key,
            left: left - pad,
            top: top - pad,
            width: gw + pad * 2,
            height: gh + pad * 2,
            child: ClipRect(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                child: Padding(
                  padding: EdgeInsets.all(pad),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(
                        Radius.elliptical(glowWidth / 2, glowHeight / 2),
                      ),
                      color: glowColor,
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return ClipRect(
          child: Stack(
            children: [
              glow(
                key: upperKey,
                left: upperBounds.left * s,
                top: upperBounds.top * s,
              ),
              glow(
                key: lowerKey,
                left: lowerBounds.left * s,
                top: lowerBounds.top * s,
              ),
            ],
          ),
        );
      },
    );
  }
}
