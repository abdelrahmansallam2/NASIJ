import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../widgets/nasij_background_glows.dart';
import '../widgets/nasij_header_logo.dart';

class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key, this.onSkip, this.onContinue, this.onSignIn});

  final VoidCallback? onSkip;
  final VoidCallback? onContinue;
  final VoidCallback? onSignIn;

  static const Key skipKey = Key('preview-skip');
  static const Key continueKey = Key('preview-continue');
  static const Key signInKey = Key('preview-sign-in');
  static const Key modelKey = Key('preview-model');
  static const Key badgeKey = Key('preview-badge');

  static const double _dw = 390;
  static const double _dh = 844;
  static const Color _bg = Color(0xFFF7F5F0);
  static const Color _title = Color(0xFF202020);
  static const Color _desc = Color(0xFF555555);
  static const Color _green = Color(0xFF164B3F);
  static const Color _continueFg = Color(0xFFF7F5F0);
  static const Color _dotInactive = Color(0x4D164B3F);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mq = MediaQuery.of(context);
    final w = mq.size.width;
    final h = mq.size.height;
    final s = w / _dw;
    final topInset = mq.padding.top;
    final topAdjust = topInset > 44 * s ? topInset - 44 * s : 0.0;
    final contentH = _dh * s + topAdjust + mq.padding.bottom;

    Widget pos(double x, double y, double ww, double hh, Widget child) {
      return Positioned(
        left: x * s,
        top: topAdjust + y * s,
        width: ww * s,
        height: hh * s,
        child: child,
      );
    }

    final canvas = SizedBox(
      width: w,
      height: contentH > h ? contentH : h,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: 0,
            top: topAdjust + 44 * s,
            width: w,
            height: 56 * s,
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.center,
                  child: ExcludeSemantics(
                    child: NasijHeaderLogo(
                      width: 86 * s,
                      darkColor: const Color(0xFF000000),
                      greenColor: _green,
                    ),
                  ),
                ),
                Positioned(
                  right: 24 * s,
                  bottom: 0,
                  width: 48 * s,
                  height: 48 * s,
                  child: TextButton(
                    key: skipKey,
                    onPressed: onSkip,
                    style: ButtonStyle(
                      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                      minimumSize: WidgetStatePropertyAll(Size(48 * s, 48 * s)),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      alignment: Alignment.center,
                      foregroundColor: WidgetStateProperty.resolveWith(
                        (_) => _green,
                      ),
                      overlayColor: WidgetStatePropertyAll(
                        _green.withValues(alpha: 0.06),
                      ),
                      textStyle: WidgetStatePropertyAll(
                        TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14 * s,
                          fontWeight: FontWeight.w600,
                          height: 20 / 14,
                        ),
                      ),
                    ),
                    child: Text(l10n.skip),
                  ),
                ),
              ],
            ),
          ),

          // Model crop window x=112 y=117 162x358. Asset is 162x358 pre-cropped.
          pos(
            112,
            117,
            162,
            358,
            Image.asset(
              'assets/images/onboarding_preview_model.png',
              key: modelKey,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
          ),

          // Badge x=258 y=189 106x32 r16
          pos(
            258,
            189,
            106,
            32,
            Container(
              key: badgeKey,
              decoration: BoxDecoration(
                color: _green,
                borderRadius: BorderRadius.circular(16 * s),
              ),
              alignment: Alignment.center,
              child: Text(
                l10n.virtualFitting,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12 * s,
                  fontWeight: FontWeight.w800,
                  height: 16 / 12,
                  color: _bg,
                ),
              ),
            ),
          ),

          pos(
            24,
            490,
            342,
            72,
            Text(
              '${l10n.previewTitleLine1}\n${l10n.previewTitleLine2}',
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 30 * s,
                fontWeight: FontWeight.w600,
                height: 36 / 30,
                color: _title,
              ),
            ),
          ),
          pos(
            24,
            578,
            342,
            48,
            Text(
              '${l10n.previewDescriptionLine1}\n${l10n.previewDescriptionLine2}',
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16 * s,
                fontWeight: FontWeight.w400,
                height: 24 / 16,
                color: _desc,
              ),
            ),
          ),

          // Progress: 2nd active
          pos(166, 656, 6, 6, _dot(false, s)),
          pos(188, 656, 14, 6, _dot(true, s)),
          pos(210, 656, 6, 6, _dot(false, s)),

          pos(
            24,
            700,
            342,
            56,
            NasijPressScale(
              child: FilledButton(
                key: continueKey,
                onPressed: onContinue,
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (_) => _green,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (_) => _continueFg,
                  ),
                  overlayColor: WidgetStatePropertyAll(
                    Colors.white.withValues(alpha: 0.08),
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14 * s),
                    ),
                  ),
                  textStyle: WidgetStatePropertyAll(
                    TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16 * s,
                      fontWeight: FontWeight.w600,
                      height: 24 / 16,
                    ),
                  ),
                  elevation: const WidgetStatePropertyAll(0),
                  padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                ),
                child: Text(l10n.continueAction),
              ),
            ),
          ),
          pos(
            24,
            764,
            342,
            48,
            TextButton(
              key: signInKey,
              onPressed: onSignIn,
              style: ButtonStyle(
                foregroundColor: WidgetStateProperty.resolveWith((_) => _green),
                overlayColor: WidgetStatePropertyAll(
                  _green.withValues(alpha: 0.06),
                ),
                textStyle: WidgetStatePropertyAll(
                  TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14 * s,
                    fontWeight: FontWeight.w600,
                    height: 20 / 14,
                  ),
                ),
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                minimumSize: WidgetStatePropertyAll(Size(342 * s, 48 * s)),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(l10n.signIn),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: _bg,
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: _bg)),
            const Positioned.fill(child: NasijBackgroundGlows()),
            if (contentH > h) SingleChildScrollView(child: canvas) else canvas,
          ],
        ),
      ),
    );
  }

  static Widget _dot(bool active, double s) => Container(
    decoration: BoxDecoration(
      color: active ? _green : _dotInactive,
      borderRadius: BorderRadius.circular(3 * s),
    ),
  );
}
