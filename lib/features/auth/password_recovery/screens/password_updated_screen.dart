import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../../../../shared/styles/nasij_text_styles.dart';
import '../../../onboarding/widgets/nasij_background_glows.dart';
import '../../../onboarding/widgets/nasij_header_logo.dart';

class PasswordUpdatedScreen extends StatelessWidget {
  const PasswordUpdatedScreen({super.key, this.onBackToSignIn});

  final VoidCallback? onBackToSignIn;

  static const String badgeAsset = 'assets/icons/account_ready_badge.png';
  static const String padlockAsset = 'assets/icons/forgot_password_padlock.png';

  static const Key headerKey = Key('password-updated-header');
  static const Key artworkKey = Key('password-updated-artwork');
  static const Key badgeKey = Key('password-updated-badge');
  static const Key padlockKey = Key('password-updated-padlock');
  static const Key titleKey = Key('password-updated-title');
  static const Key subtitleKey = Key('password-updated-subtitle');
  static const Key backToSignInKey = Key('password-updated-back-to-sign-in');

  static const Rect upperGlowBounds = NasijBackgroundGlows.authUpperBounds;
  static const Rect lowerGlowBounds = NasijBackgroundGlows.authLowerBounds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final scale = width / 390;
    const background = Color(0xFFF7F5F0);
    const green = Color(0xFF164B3F);
    const ink = Color(0xFF202020);
    const secondary = Color(0xFF555555);

    final topInset = mq.padding.top;
    final headerTop = topInset > 44 * scale ? topInset : 44 * scale;
    final insetShift = headerTop - 44 * scale;
    final contentHeight = headerTop + (844 - 44) * scale + mq.padding.bottom;

    return Scaffold(
      backgroundColor: background,
      resizeToAvoidBottomInset: false,
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: background)),
            const Positioned.fill(
              child: NasijBackgroundGlows(
                upperBounds: upperGlowBounds,
                lowerBounds: lowerGlowBounds,
              ),
            ),
            Positioned.fill(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
                child: SizedBox(
                  width: width,
                  height: contentHeight,
                  child: Stack(
                    children: [
                      Positioned(
                        top: headerTop,
                        left: 0,
                        right: 0,
                        height: 56 * scale,
                        child: SizedBox(
                          key: PasswordUpdatedScreen.headerKey,
                          height: 56 * scale,
                          child: Align(
                            alignment: Alignment.center,
                            child: ExcludeSemantics(
                              child: NasijHeaderLogo(
                                width: 86.24 * scale,
                                darkColor: const Color(0xFF000000),
                                greenColor: green,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        key: PasswordUpdatedScreen.artworkKey,
                        left: 26.969 * scale,
                        top: 116 * scale + insetShift,
                        width: 334.031 * scale,
                        height: 278 * scale,
                        child: Stack(
                          children: [
                            Positioned(
                              left: 0,
                              top: 0,
                              width: 278 * scale,
                              height: 278 * scale,
                              child: ExcludeSemantics(
                                child: Image.asset(
                                  key: PasswordUpdatedScreen.badgeKey,
                                  badgeAsset,
                                  width: 278 * scale,
                                  height: 278 * scale,
                                  fit: BoxFit.fill,
                                  filterQuality: FilterQuality.medium,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 139 * scale,
                              top: 61.419 * scale,
                              width: 195.031 * scale,
                              height: 195.031 * scale,
                              child: ExcludeSemantics(
                                child: Image.asset(
                                  key: PasswordUpdatedScreen.padlockKey,
                                  padlockAsset,
                                  width: 195.031 * scale,
                                  height: 195.031 * scale,
                                  fit: BoxFit.fill,
                                  filterQuality: FilterQuality.medium,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 24 * scale,
                        top: 400 * scale + insetShift,
                        width: 342 * scale,
                        child: Text(
                          key: PasswordUpdatedScreen.titleKey,
                          l10n.passwordUpdatedTitle,
                          textAlign: TextAlign.center,
                          style:
                              NasijTextStyles.inter(
                                fontSize: 28 * scale,
                                fontWeight: FontWeight.lerp(
                                  FontWeight.w600,
                                  FontWeight.w700,
                                  0.5,
                                )!,
                                height: 34 / 28,
                                color: ink,
                              ).copyWith(
                                fontVariations: const [
                                  FontVariation.weight(650),
                                ],
                              ),
                        ),
                      ),
                      Positioned(
                        left: 24 * scale,
                        top: 454 * scale + insetShift,
                        width: 342 * scale,
                        child: Text(
                          key: PasswordUpdatedScreen.subtitleKey,
                          l10n.passwordUpdatedSubtitle,
                          textAlign: TextAlign.center,
                          style: NasijTextStyles.inter(
                            fontSize: 16 * scale,
                            height: 24 / 16,
                            color: secondary,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 24 * scale,
                        top: 700 * scale + insetShift,
                        width: 342 * scale,
                        height: 56 * scale,
                        child: NasijPressScale(
                          child: FilledButton(
                            key: PasswordUpdatedScreen.backToSignInKey,
                            onPressed:
                                onBackToSignIn ??
                                () => Navigator.maybePop(context),
                            style: ButtonStyle(
                              backgroundColor: const WidgetStatePropertyAll(
                                green,
                              ),
                              foregroundColor: const WidgetStatePropertyAll(
                                background,
                              ),
                              overlayColor: WidgetStatePropertyAll(
                                Colors.white.withValues(alpha: 0.08),
                              ),
                              shape: WidgetStatePropertyAll(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    14 * scale,
                                  ),
                                ),
                              ),
                              padding: const WidgetStatePropertyAll(
                                EdgeInsets.zero,
                              ),
                              textStyle: WidgetStatePropertyAll(
                                NasijTextStyles.inter(
                                  fontSize: 16 * scale,
                                  fontWeight: FontWeight.w600,
                                  height: 24 / 16,
                                ),
                              ),
                              elevation: const WidgetStatePropertyAll(0),
                            ),
                            child: Text(l10n.backToSignIn),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
