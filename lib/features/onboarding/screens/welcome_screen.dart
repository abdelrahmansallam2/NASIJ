import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../widgets/nasij_background_glows.dart';
import '../widgets/nasij_header_logo.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.onCreateAccount, this.onSignIn});

  final VoidCallback? onCreateAccount;
  final VoidCallback? onSignIn;

  static const Key createAccountKey = Key('welcome-create-account');
  static const Key signInKey = Key('welcome-sign-in');
  static const Key shirtKey = Key('welcome-shirt');
  static const Key shortsKey = Key('welcome-shorts');

  static const double _dw = 390;
  static const double _dh = 844;
  static const Color _bg = Color(0xFFF7F5F0);
  static const Color _title = Color(0xFF202020);
  static const Color _desc = Color(0xFF555555);
  static const Color _green = Color(0xFF164B3F);
  static const Color _primaryFg = Color(0xFFF7F5F0);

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
          // Header y=44 h=56, centered logo, no skip, no progress
          Positioned(
            left: 0,
            top: topAdjust + 44 * s,
            width: w,
            height: 56 * s,
            child: Align(
              alignment: Alignment.center,
              child: ExcludeSemantics(
                child: NasijHeaderLogo(
                  width: 86 * s,
                  darkColor: const Color(0xFF000000),
                  greenColor: _green,
                ),
              ),
            ),
          ),

          // Artwork: shirt 322x322, shorts 142x142 overlapping bottom-left of shirt.
          pos(
            34,
            100,
            322,
            322,
            Image.asset(
              'assets/images/onboarding_create_shirt.png',
              key: shirtKey,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
            ),
          ),
          pos(
            49,
            265,
            142,
            142,
            Image.asset(
              'assets/images/onboarding_welcome_shorts.png',
              key: shortsKey,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
          ),

          pos(
            24,
            454,
            342,
            68,
            Text(
              '${l10n.welcomeTitleLine1}\n${l10n.welcomeTitleLine2}',
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 28 * s,
                fontWeight: FontWeight.w600,
                height: 34 / 28,
                color: _title,
              ),
            ),
          ),
          pos(
            24,
            534,
            342,
            48,
            Text(
              '${l10n.welcomeDescriptionLine1}\n${l10n.welcomeDescriptionLine2}',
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

          pos(
            24,
            624,
            342,
            56,
            NasijPressScale(
              child: FilledButton(
                key: createAccountKey,
                onPressed: onCreateAccount,
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (_) => _green,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (_) => _primaryFg,
                  ),
                  overlayColor: WidgetStatePropertyAll(
                    Colors.white.withValues(alpha: 0.08),
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14 * s),
                    ),
                  ),
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 24 * s, vertical: 16 * s),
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
                ),
                child: Text(l10n.createAccount),
              ),
            ),
          ),
          pos(
            24,
            692,
            342,
            56,
            OutlinedButton(
              key: signInKey,
              onPressed: onSignIn,
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((_) => _bg),
                foregroundColor: WidgetStateProperty.resolveWith((_) => _green),
                overlayColor: WidgetStatePropertyAll(
                  _green.withValues(alpha: 0.06),
                ),
                side: WidgetStatePropertyAll(
                  BorderSide(color: _green, width: 1 * s),
                ),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14 * s),
                  ),
                ),
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 24 * s, vertical: 16 * s),
                ),
                textStyle: WidgetStatePropertyAll(
                  TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16 * s,
                    fontWeight: FontWeight.w600,
                    height: 24 / 16,
                  ),
                ),
              ),
              child: Text(l10n.signIn),
            ),
          ),

          pos(
            24,
            764,
            342,
            72,
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 342 * s,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.legalPrefix,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12 * s,
                        fontWeight: FontWeight.w400,
                        height: 16 / 12,
                        color: _desc,
                      ),
                    ),
                    Text(
                      l10n.termsAndPrivacy,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12 * s,
                        fontWeight: FontWeight.w400,
                        height: 16 / 12,
                        color: _title,
                      ),
                    ),
                  ],
                ),
              ),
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
}
