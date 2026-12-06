import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../widgets/nasij_background_glows.dart';
import '../widgets/nasij_header_logo.dart';

class TogetherScreen extends StatelessWidget {
  const TogetherScreen({
    super.key,
    this.onSkip,
    this.onContinue,
    this.onSignIn,
  });

  final VoidCallback? onSkip;
  final VoidCallback? onContinue;
  final VoidCallback? onSignIn;

  static const Key skipKey = Key('together-skip');
  static const Key continueKey = Key('together-continue');
  static const Key signInKey = Key('together-sign-in');
  static const Key machineKey = Key('together-machine');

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

          // Sewing machine x=49.5 y=173 291x291
          pos(
            49.5,
            173,
            291,
            291,
            Image.asset(
              'assets/images/onboarding_together_machine.png',
              key: machineKey,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
          ),

          // Role badges - positions measured from 04_Together.png (389x843) mapped to 390x844
          // Measured: Customer x=128 y=129 116x32, Designer x=24 y=163 100x32, Maker x=270 y=163 96x32
          pos(
            128,
            129,
            116,
            32,
            _badge(
              l10n.roleCustomer,
              s,
              key: const Key('together-badge-customer'),
            ),
          ),
          pos(
            24,
            163,
            100,
            32,
            _badge(
              l10n.roleDesigner,
              s,
              key: const Key('together-badge-designer'),
            ),
          ),
          pos(
            270,
            163,
            96,
            32,
            _badge(l10n.roleMaker, s, key: const Key('together-badge-maker')),
          ),

          pos(
            24,
            490,
            342,
            72,
            Text(
              '${l10n.togetherTitleLine1}\n${l10n.togetherTitleLine2}',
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
              '${l10n.togetherDescriptionLine1}\n${l10n.togetherDescriptionLine2}',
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

          // Progress: 3rd active
          pos(166, 656, 6, 6, _dot(false, s)),
          pos(188, 656, 6, 6, _dot(false, s)),
          pos(210, 656, 14, 6, _dot(true, s)),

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

  static Widget _badge(String label, double s, {Key? key}) => Container(
    key: key,
    decoration: BoxDecoration(
      color: _green,
      borderRadius: BorderRadius.circular(16 * s),
    ),
    alignment: Alignment.center,
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14 * s,
        fontWeight: FontWeight.w800,
        height: 18 / 14,
        color: _bg,
      ),
    ),
  );

  static Widget _dot(bool active, double s) => Container(
    decoration: BoxDecoration(
      color: active ? _green : _dotInactive,
      borderRadius: BorderRadius.circular(3 * s),
    ),
  );
}
