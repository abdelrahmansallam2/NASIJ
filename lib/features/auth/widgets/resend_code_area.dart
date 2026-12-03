import 'package:flutter/material.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../controllers/otp_code_controller.dart';

class ResendCodeArea extends StatelessWidget {
  const ResendCodeArea({
    super.key,
    required this.controller,
    required this.scale,
    required this.width,
    this.areaKey,
    this.textKey,
    this.resendKey,
    this.textColor = const Color(0xFF555555),
    this.accentColor = const Color(0xFF164B3F),
  });

  final OtpCodeController controller;
  final double scale;
  final double width;
  final Key? areaKey;
  final Key? textKey;
  final Key? resendKey;
  final Color textColor;
  final Color accentColor;

  static String formatCountdown(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainder = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainder';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final height = 20 * scale;
    return AnimatedBuilder(
      key: areaKey,
      animation: controller,
      builder: (context, _) {
        if (controller.isResending) {
          return SizedBox(
            height: height,
            child: Center(
              child: SizedBox(
                width: 16 * scale,
                height: 16 * scale,
                child: CircularProgressIndicator(
                  strokeWidth: 2 * scale,
                  color: accentColor,
                ),
              ),
            ),
          );
        }
        if (!controller.canResend) {
          return SizedBox(
            height: height,
            child: Center(
              child: Text(
                key: textKey,
                l10n.resendCodeIn(formatCountdown(controller.remainingSeconds)),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14 * scale,
                  fontWeight: FontWeight.w500,
                  height: 20 / 14,
                  color: textColor,
                ),
              ),
            ),
          );
        }
        return SizedBox(
          height: height,
          child: TextButton(
            key: resendKey,
            onPressed: controller.resend,
            style: ButtonStyle(
              foregroundColor: WidgetStatePropertyAll(accentColor),
              overlayColor: WidgetStatePropertyAll(
                accentColor.withValues(alpha: 0.06),
              ),
              padding: const WidgetStatePropertyAll(EdgeInsets.zero),
              fixedSize: WidgetStatePropertyAll(Size(width, height)),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: WidgetStatePropertyAll(
                TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14 * scale,
                  fontWeight: FontWeight.w600,
                  height: 20 / 14,
                ),
              ),
            ),
            child: Text(l10n.resendCode),
          ),
        );
      },
    );
  }
}
