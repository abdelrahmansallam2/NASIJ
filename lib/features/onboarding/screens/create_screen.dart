import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../widgets/nasij_background_glows.dart';
import '../widgets/nasij_header_logo.dart';

class CreateScreen extends StatelessWidget {
  const CreateScreen({super.key, this.onSkip, this.onContinue, this.onSignIn});

  final VoidCallback? onSkip;
  final VoidCallback? onContinue;
  final VoidCallback? onSignIn;

  static const Key skipKey = Key('create-skip');
  static const Key continueKey = Key('create-continue');
  static const Key signInKey = Key('create-sign-in');
  static const Key sketchKey = Key('create-sketch');
  static const Key shirtKey = Key('create-shirt');
  static const Key logoKey = Key('create-logo');

  static const double _dw = 390;
  static const double _dh = 844;

  static const Color _bg = Color(0xFFF7F5F0);
  static const Color _title = Color(0xFF202020);
  static const Color _desc = Color(0xFF555555);
  static const Color _green = Color(0xFF164B3F);
  static const Color _continueFg = Color(0xFFF7F5F0);
  static const Color _dotInactive = Color(0x4D164B3F); // rgba(22,75,63,0.30)

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mq = MediaQuery.of(context);
    final w = mq.size.width;
    final h = mq.size.height;
    final s = w / _dw;
    final topInset = mq.padding.top;
    // Design y=44 is below status bar in 844 frame. Account for inset once:
    // if device inset > 44*s, push content down by the difference.
    final topAdjust = math.max(0.0, topInset - 44 * s);
    final contentH = _dh * s + topAdjust + mq.padding.bottom;

    Widget positioned(double x, double y, double ww, double hh, Widget child) {
      return Positioned(
        left: x * s,
        top: topAdjust + y * s,
        width: ww * s,
        height: hh * s,
        child: child,
      );
    }

    final titleStyle = TextStyle(
      fontFamily: 'Inter',
      fontSize: 30 * s,
      fontWeight: FontWeight.w600, // 650 if variable; closest available
      height: 36 / 30,
      color: _title,
    );
    final descStyle = TextStyle(
      fontFamily: 'Inter',
      fontSize: 16 * s,
      fontWeight: FontWeight.w400,
      height: 24 / 16,
      color: _desc,
    );

    final canvas = SizedBox(
      width: w,
      height: math.max(h, contentH),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Header y=44, h=56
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
                      key: logoKey,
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

          // Hero: sketch behind, shirt front. Coordinates relative to full frame.
          positioned(
            36,
            161,
            233.775,
            266,
            Image.asset(
              'assets/images/onboarding_create_sketch.png',
              key: sketchKey,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
            ),
          ),
          positioned(
            82,
            134,
            322,
            322,
            Image.asset(
              'assets/images/onboarding_create_shirt.png',
              key: shirtKey,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
            ),
          ),

          // Title
          positioned(
            24,
            490,
            342,
            72,
            Text(
              '${l10n.createTitleLine1}\n${l10n.createTitleLine2}',
              textAlign: TextAlign.start,
              style: titleStyle,
            ),
          ),
          // Description
          positioned(
            24,
            578,
            342,
            48,
            Text(
              '${l10n.createDescriptionLine1}\n${l10n.createDescriptionLine2}',
              textAlign: TextAlign.start,
              style: descStyle,
            ),
          ),

          // Progress indicators y=656
          positioned(166, 656, 14, 6, _dot(active: true, s: s)),
          positioned(188, 656, 6, 6, _dot(active: false, s: s)),
          positioned(210, 656, 6, 6, _dot(active: false, s: s)),

          // Continue
          positioned(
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

          // Sign in
          positioned(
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

  static Widget _dot({required bool active, required double s}) {
    return Container(
      decoration: BoxDecoration(
        color: active ? _green : _dotInactive,
        borderRadius: BorderRadius.circular(3 * s),
      ),
    );
  }
}
