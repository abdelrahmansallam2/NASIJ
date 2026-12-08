import 'package:flutter/widgets.dart';

class NasijBackgroundGlows extends StatelessWidget {
  const NasijBackgroundGlows({
    super.key,
    this.upperBounds = defaultUpperBounds,
    this.lowerBounds = defaultLowerBounds,
  });

  static const Key upperKey = Key('nasij-glow-upper');
  static const Key lowerKey = Key('nasij-glow-lower');

  static const double referenceWidth = 390;
  static const String upperAsset = 'assets/images/nasij_glow_upper.png';
  static const String lowerAsset = 'assets/images/nasij_glow_lower.png';

  static const Rect defaultUpperBounds = Rect.fromLTWH(186, 0, 204, 452);
  static const Rect defaultLowerBounds = Rect.fromLTWH(0, 320, 222, 476);
  static const Rect authUpperBounds = Rect.fromLTWH(226.52, 0.34, 204, 452);
  static const Rect authLowerBounds = Rect.fromLTWH(-31.83, 320.34, 222, 476);

  final Rect upperBounds;
  final Rect lowerBounds;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / referenceWidth;

        Widget glow({
          required Key key,
          required Rect bounds,
          required String asset,
        }) {
          return Positioned(
            key: key,
            left: bounds.left * scale,
            top: bounds.top * scale,
            width: bounds.width * scale,
            height: bounds.height * scale,
            child: Image.asset(asset, fit: BoxFit.fill, gaplessPlayback: true),
          );
        }

        return ExcludeSemantics(
          excluding: true,
          child: IgnorePointer(
            ignoring: true,
            child: ClipRect(
              child: Stack(
                children: [
                  glow(key: upperKey, bounds: upperBounds, asset: upperAsset),
                  glow(key: lowerKey, bounds: lowerBounds, asset: lowerAsset),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
