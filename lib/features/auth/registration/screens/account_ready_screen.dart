import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../../../../shared/styles/nasij_text_styles.dart';
import '../../../onboarding/widgets/nasij_background_glows.dart';
import '../../../onboarding/widgets/nasij_header_logo.dart';

class AccountReadyScreen extends StatelessWidget {
  const AccountReadyScreen({super.key, this.onContinue});

  final VoidCallback? onContinue;

  static const Key headerKey = Key('account-ready-header');
  static const Key badgeKey = Key('account-ready-badge');
  static const Key titleKey = Key('account-ready-title');
  static const Key subtitleKey = Key('account-ready-subtitle');
  static const Key continueKey = Key('account-ready-continue');

  static const Rect upperGlowBounds = NasijBackgroundGlows.authUpperBounds;
  static const Rect lowerGlowBounds = NasijBackgroundGlows.authLowerBounds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mq = MediaQuery.of(context);
    final w = mq.size.width;
    final h = mq.size.height;
    final s = w / 390;
    final topInset = mq.padding.top;
    final headerTop = topInset > 44 * s ? topInset : 44 * s;
    final contentH = 844 * s;
    final bg = Color(0xFFF7F5F0);
    const title = Color(0xFF202020);
    const desc = Color(0xFF555555);
    const green = Color(0xFF164B3F);
    const continueFg = Color(0xFFF7F5F0);

    Widget widthBox(Widget child) => Center(
      child: SizedBox(width: 342 * s, child: child),
    );

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: bg,
        body: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: SizedBox(
            width: w,
            height: contentH > h ? contentH : h,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(child: ColoredBox(color: bg)),
                const Positioned.fill(
                  child: NasijBackgroundGlows(
                    upperBounds: upperGlowBounds,
                    lowerBounds: lowerGlowBounds,
                  ),
                ),
                Positioned.fill(
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: contentH),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: headerTop),
                          SizedBox(
                            key: AccountReadyScreen.headerKey,
                            width: w,
                            height: 56 * s,
                            child: Align(
                              alignment: Alignment.center,
                              child: ExcludeSemantics(
                                child: NasijHeaderLogo(
                                  width: 86 * s,
                                  darkColor: const Color(0xFF000000),
                                  greenColor: green,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 44 * s),
                          SizedBox(
                            width: 246 * s,
                            height: 246 * s,
                            child: Image.asset(
                              key: AccountReadyScreen.badgeKey,
                              'assets/icons/account_ready_badge.png',
                              width: 246 * s,
                              height: 246 * s,
                              fit: BoxFit.contain,
                            ),
                          ),
                          SizedBox(height: 2 * s),
                          widthBox(
                            Text(
                              key: AccountReadyScreen.titleKey,
                              '${l10n.accountReadyTitleLine1}\n'
                              '${l10n.accountReadyTitleLine2}',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: NasijTextStyles.inter(
                                fontSize: 28 * s,
                                fontWeight: FontWeight.lerp(
                                  FontWeight.w600,
                                  FontWeight.w700,
                                  0.5,
                                )!,
                                height: 34 / 28,
                                color: title,
                              ),
                            ),
                          ),
                          SizedBox(height: 22 * s),
                          widthBox(
                            SizedBox(
                              height: 24 * s,
                              child: Text(
                                key: AccountReadyScreen.subtitleKey,
                                l10n.accountReadySubtitle,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: NasijTextStyles.inter(
                                  fontSize: 16 * s,
                                  height: 24 / 16,
                                  color: desc,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 194 * s),
                          widthBox(
                            SizedBox(
                              height: 56 * s,
                              child: NasijPressScale(
                                child: FilledButton(
                                  key: AccountReadyScreen.continueKey,
                                  onPressed: onContinue,
                                  style: ButtonStyle(
                                    backgroundColor:
                                        const WidgetStatePropertyAll(green),
                                    foregroundColor:
                                        const WidgetStatePropertyAll(
                                          continueFg,
                                        ),
                                    overlayColor: WidgetStatePropertyAll(
                                      Colors.white.withValues(alpha: 0.08),
                                    ),
                                    shape: WidgetStatePropertyAll(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          14 * s,
                                        ),
                                      ),
                                    ),
                                    padding: const WidgetStatePropertyAll(
                                      EdgeInsets.zero,
                                    ),
                                    textStyle: WidgetStatePropertyAll(
                                      NasijTextStyles.inter(
                                        fontSize: 16 * s,
                                        fontWeight: FontWeight.w600,
                                        height: 24 / 16,
                                      ),
                                    ),
                                    elevation: const WidgetStatePropertyAll(0),
                                  ),
                                  child: Text(l10n.goToHome),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 88 * s),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
