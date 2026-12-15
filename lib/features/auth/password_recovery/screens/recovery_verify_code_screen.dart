import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../../../../shared/styles/nasij_text_styles.dart';
import '../../../../shared/widgets/nasij_back_button.dart';
import '../../../onboarding/widgets/nasij_background_glows.dart';
import '../../../onboarding/widgets/nasij_header_logo.dart';
import '../../controllers/otp_code_controller.dart';
import '../../widgets/otp_code_input.dart';
import '../../widgets/resend_code_area.dart';
import '../../widgets/verification_email_row.dart';

class RecoveryVerifyCodeScreen extends StatefulWidget {
  const RecoveryVerifyCodeScreen({
    super.key,
    this.initialEmail = '',
    this.onBack,
    this.onEditEmail,
    this.onBackToSignIn,
    this.onCodeSubmitted,
    this.onCodeChanged,
    this.controller,
    this.onResendRequest,
  });

  final String initialEmail;
  final VoidCallback? onBack;
  final VoidCallback? onEditEmail;
  final VoidCallback? onBackToSignIn;
  final Future<void> Function(String code)? onCodeSubmitted;
  final ValueChanged<String>? onCodeChanged;
  final OtpCodeController? controller;
  final ResendCodeRequest? onResendRequest;

  static const String envelopeAsset = 'assets/icons/verify_email_envelope.png';

  static const Key backKey = Key('recovery-verify-back');
  static const Key headerKey = Key('recovery-verify-header');
  static const Key pillKey = Key('recovery-verify-pill');
  static const Key pillTextKey = Key('recovery-verify-pill-text');
  static const Key envelopeKey = Key('recovery-verify-envelope');
  static const Key titleKey = Key('recovery-verify-title');
  static const Key subtitleKey = Key('recovery-verify-subtitle');
  static const Key emailRowKey = Key('recovery-verify-email-row');
  static const Key emailKey = Key('recovery-verify-email-address');
  static const Key editEmailKey = Key('recovery-verify-edit-email');
  static const Key otpRowKey = Key('recovery-verify-otp-row');
  static const Key resendAreaKey = Key('recovery-verify-resend-area');
  static const Key resendTextKey = Key('recovery-verify-resend-text');
  static const Key resendKey = Key('recovery-verify-resend');
  static const Key verifyKey = Key('recovery-verify-submit');
  static const Key backToSignInKey = Key('recovery-verify-back-to-sign-in');

  static Key otpKey(int index) => Key('recovery-verify-otp-$index');

  @override
  State<RecoveryVerifyCodeScreen> createState() =>
      _RecoveryVerifyCodeScreenState();
}

class _RecoveryVerifyCodeScreenState extends State<RecoveryVerifyCodeScreen> {
  static const double _referenceWidth = 390;
  static const double _referenceHeight = 844;
  static const Color _background = Color(0xFFF7F5F0);
  static const Color _ink = Color(0xFF202020);
  static const Color _secondary = Color(0xFF555555);
  static const Color _green = Color(0xFF164B3F);
  static const Color _rowFill = Color(0xFFF2F2F2);
  static const Color _cream = Color(0xFFF7F5F0);
  static const String _placeholderEmail = 'alex@example.com';

  late final OtpCodeController _controller;
  late final String _email;
  bool _advancing = false;

  @override
  void initState() {
    super.initState();
    _email = widget.initialEmail.trim().isEmpty
        ? _placeholderEmail
        : widget.initialEmail.trim();
    _controller =
        widget.controller ??
        OtpCodeController(resendRequest: widget.onResendRequest);
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _handleBack() {
    final callback = widget.onBack;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _handleEditEmail() {
    final callback = widget.onEditEmail;
    if (callback != null) {
      callback();
      return;
    }
    _handleBack();
  }

  void _handleBackToSignIn() {
    final callback = widget.onBackToSignIn;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _handleVerify() async {
    if (!_controller.isCodeComplete || _controller.isResending || _advancing) {
      return;
    }
    final callback = widget.onCodeSubmitted;
    if (callback == null) return;
    final code = _controller.code;
    setState(() => _advancing = true);
    try {
      await callback(code);
    } finally {
      if (mounted) setState(() => _advancing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    final scale = width / _referenceWidth;
    final topInset = mq.padding.top;
    final headerTop = topInset > 44 * scale ? topInset : 44 * scale;
    final contentHeight =
        headerTop + (_referenceHeight - 44) * scale + mq.padding.bottom;
    final contentWidth = 342 * scale;

    Widget horizontal(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: 24 * scale),
      child: child,
    );

    final header = SizedBox(
      key: RecoveryVerifyCodeScreen.headerKey,
      height: 56 * scale,
      child: Stack(
        children: [
          Positioned(
            left: 16 * scale,
            bottom: 0,
            width: 48 * scale,
            height: 48 * scale,
            child: NasijBackButton(
              key: RecoveryVerifyCodeScreen.backKey,
              onPressed: _handleBack,
              scale: scale,
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: ExcludeSemantics(
              child: NasijHeaderLogo(
                width: 86.24 * scale,
                darkColor: const Color(0xFF000000),
                greenColor: _green,
              ),
            ),
          ),
        ],
      ),
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: headerTop),
        header,
        SizedBox(height: 146 * scale),
        Center(
          child: Container(
            key: RecoveryVerifyCodeScreen.pillKey,
            constraints: BoxConstraints(
              minWidth: 134 * scale,
              minHeight: 28 * scale,
              maxWidth: contentWidth,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: 20 * scale,
              vertical: 6 * scale,
            ),
            decoration: BoxDecoration(
              color: _rowFill,
              borderRadius: BorderRadius.circular(14 * scale),
            ),
            child: Text(
              key: RecoveryVerifyCodeScreen.pillTextKey,
              l10n.passwordResetPill,
              textAlign: TextAlign.center,
              style: NasijTextStyles.inter(
                fontSize: 12 * scale,
                fontWeight: FontWeight.w600,
                height: 16 / 12,
                color: _ink,
              ),
            ),
          ),
        ),
        SizedBox(height: 30 * scale),
        horizontal(
          Text(
            key: RecoveryVerifyCodeScreen.titleKey,
            l10n.recoveryVerifyTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NasijTextStyles.inter(
              fontSize: 28 * scale,
              fontWeight: FontWeight.lerp(
                FontWeight.w600,
                FontWeight.w700,
                0.5,
              )!,
              height: 34 / 28,
              color: _ink,
            ),
          ),
        ),
        SizedBox(height: 16 * scale),
        horizontal(
          Text(
            key: RecoveryVerifyCodeScreen.subtitleKey,
            '${l10n.verifyEmailSubtitleLine1}\n'
            '${l10n.verifyEmailSubtitleLine2}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: NasijTextStyles.inter(
              fontSize: 16 * scale,
              height: 24 / 16,
              color: _secondary,
            ),
          ),
        ),
        SizedBox(height: 24 * scale),
        horizontal(
          VerificationEmailRow(
            rowKey: RecoveryVerifyCodeScreen.emailRowKey,
            emailKey: RecoveryVerifyCodeScreen.emailKey,
            editKey: RecoveryVerifyCodeScreen.editEmailKey,
            email: _email,
            scale: scale,
            onEdit: _handleEditEmail,
            backgroundColor: _rowFill,
            textColor: _ink,
            accentColor: _green,
          ),
        ),
        SizedBox(height: 32 * scale),
        horizontal(
          OtpCodeInput(
            rowKey: RecoveryVerifyCodeScreen.otpRowKey,
            fieldKey: RecoveryVerifyCodeScreen.otpKey,
            controller: _controller,
            scale: scale,
            activeColor: _green,
            inactiveColor: _green,
            textColor: _ink,
            fillColor: _background,
            onCodeChanged: widget.onCodeChanged,
          ),
        ),
        SizedBox(height: 28 * scale),
        horizontal(
          ResendCodeArea(
            areaKey: RecoveryVerifyCodeScreen.resendAreaKey,
            textKey: RecoveryVerifyCodeScreen.resendTextKey,
            resendKey: RecoveryVerifyCodeScreen.resendKey,
            controller: _controller,
            scale: scale,
            width: contentWidth,
            textColor: _secondary,
            accentColor: _green,
          ),
        ),
        SizedBox(height: 90 * scale),
        horizontal(
          SizedBox(
            height: 56 * scale,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return NasijPressScale(
                  enabled: !_advancing,
                  child: FilledButton(
                    key: RecoveryVerifyCodeScreen.verifyKey,
                    onPressed: _advancing ? null : _handleVerify,
                    style: ButtonStyle(
                      backgroundColor: const WidgetStatePropertyAll(_green),
                      foregroundColor: const WidgetStatePropertyAll(_cream),
                      overlayColor: WidgetStatePropertyAll(
                        Colors.white.withValues(alpha: 0.08),
                      ),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14 * scale),
                        ),
                      ),
                      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                      textStyle: WidgetStatePropertyAll(
                        NasijTextStyles.inter(
                          fontSize: 16 * scale,
                          fontWeight: FontWeight.w600,
                          height: 24 / 16,
                        ),
                      ),
                      elevation: const WidgetStatePropertyAll(0),
                    ),
                    child: NasijMotionSwitcher(
                      child: _advancing
                          ? SizedBox(
                              key: const ValueKey('recovery-verify-loading'),
                              width: 20 * scale,
                              height: 20 * scale,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _cream,
                              ),
                            )
                          : Text(
                              key: const ValueKey('recovery-verify-label'),
                              l10n.verifyCodeAction,
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        SizedBox(height: 8 * scale),
        horizontal(
          SizedBox(
            height: 48 * scale,
            child: TextButton(
              key: RecoveryVerifyCodeScreen.backToSignInKey,
              onPressed: _handleBackToSignIn,
              style: ButtonStyle(
                foregroundColor: const WidgetStatePropertyAll(_green),
                overlayColor: WidgetStatePropertyAll(
                  _green.withValues(alpha: 0.06),
                ),
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                minimumSize: WidgetStatePropertyAll(Size(0, 48 * scale)),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: WidgetStatePropertyAll(
                  NasijTextStyles.inter(
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.w600,
                    height: 20 / 14,
                  ),
                ),
              ),
              child: Text(l10n.backToSignIn),
            ),
          ),
        ),
        SizedBox(height: 32 * scale + mq.padding.bottom),
      ],
    );

    return PopScope(
      canPop: widget.onBack == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        backgroundColor: _background,
        resizeToAvoidBottomInset: false,
        body: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: Stack(
            children: [
              const Positioned.fill(child: ColoredBox(color: _background)),
              const Positioned.fill(
                child: NasijBackgroundGlows(
                  upperBounds: NasijBackgroundGlows.authUpperBounds,
                  lowerBounds: NasijBackgroundGlows.authLowerBounds,
                ),
              ),
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: contentHeight),
                    child: Stack(
                      children: [
                        Positioned(
                          left: 100 * scale,
                          top: headerTop + 34 * scale,
                          width: 190 * scale,
                          height: 190 * scale,
                          child: IgnorePointer(
                            child: Image.asset(
                              key: RecoveryVerifyCodeScreen.envelopeKey,
                              RecoveryVerifyCodeScreen.envelopeAsset,
                              width: 190 * scale,
                              height: 190 * scale,
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.medium,
                            ),
                          ),
                        ),
                        content,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
