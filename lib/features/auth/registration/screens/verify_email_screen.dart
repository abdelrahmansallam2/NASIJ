import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../../../../shared/styles/nasij_text_styles.dart';
import '../../../../shared/widgets/nasij_back_button.dart';
import '../../../onboarding/widgets/nasij_background_glows.dart';
import '../../../onboarding/widgets/nasij_header_logo.dart';
import '../../widgets/otp_code_input.dart';
import '../../widgets/resend_code_area.dart';
import '../../widgets/verification_email_row.dart';
import '../controllers/verify_email_controller.dart';
import '../models/registration_draft.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({
    super.key,
    required this.initialDraft,
    this.onBack,
    this.onEditEmail,
    this.onVerified,
    this.controller,
    this.onVerifyRequest,
    this.onResendRequest,
  });

  final RegistrationDraft initialDraft;
  final ValueChanged<RegistrationDraft>? onBack;
  final ValueChanged<RegistrationDraft>? onEditEmail;
  final ValueChanged<String>? onVerified;
  final VerifyEmailController? controller;
  final VerifyEmailRequest? onVerifyRequest;
  final ResendCodeRequest? onResendRequest;

  static const Key backKey = Key('verify-email-back');
  static const Key headerKey = Key('verify-email-header');
  static const Key editEmailKey = Key('verify-email-edit-email');
  static const Key emailRowKey = Key('verify-email-email-row');
  static const Key emailKey = Key('verify-email-address');
  static const Key envelopeKey = Key('verify-email-envelope');
  static const Key titleKey = Key('verify-email-title');
  static const Key subtitleKey = Key('verify-email-subtitle');
  static const Key otpRowKey = Key('verify-email-otp-row');
  static const Key resendAreaKey = Key('verify-email-resend-area');
  static const Key resendTextKey = Key('verify-email-resend-text');
  static const Key resendKey = Key('verify-email-resend');
  static const Key verifyKey = Key('verify-email-submit');

  static Key otpKey(int index) => Key('verify-email-otp-$index');

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const double _dw = 390;
  static const double _dh = 844;
  static const Color _bg = Color(0xFFF7F5F0);
  static const Color _title = Color(0xFF202020);
  static const Color _desc = Color(0xFF555555);
  static const Color _green = Color(0xFF164B3F);
  static const Color _emailFill = Color(0xFFF2F2F2);
  static const Color _continueFg = Color(0xFFF7F5F0);
  static const String _placeholderEmail = 'alex@example.com';
  static const String _envelopeAsset = 'assets/icons/verify_email_envelope.png';

  late final VerifyEmailController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ??
        VerifyEmailController(
          verifyRequest: widget.onVerifyRequest,
          resendRequest: widget.onResendRequest,
          onVerified: widget.onVerified,
        );
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _handleBack() {
    final onBack = widget.onBack;
    if (onBack != null) {
      onBack(widget.initialDraft);
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _handleEditEmail() {
    final onEdit = widget.onEditEmail;
    if (onEdit != null) {
      onEdit(widget.initialDraft);
      return;
    }
    _handleBack();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mq = MediaQuery.of(context);
    final w = mq.size.width;
    final h = mq.size.height;
    final s = w / _dw;
    final topInset = mq.padding.top;
    final headerTop = topInset > 44 * s ? topInset : 44 * s;
    final keyboard = mq.viewInsets.bottom;
    final contentH = _dh * s;
    final contentWidth = 342 * s;
    final email = widget.initialDraft.email.trim().isEmpty
        ? _placeholderEmail
        : widget.initialDraft.email.trim();

    Widget widthBox(Widget child) => Center(
      child: SizedBox(width: contentWidth, child: child),
    );

    return PopScope(
      canPop: widget.onBack == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        backgroundColor: _bg,
        resizeToAvoidBottomInset: false,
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
                const Positioned.fill(child: ColoredBox(color: _bg)),
                const Positioned.fill(child: NasijBackgroundGlows()),
                Positioned.fill(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: keyboard),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: contentH),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: headerTop),
                          SizedBox(
                            key: VerifyEmailScreen.headerKey,
                            width: w,
                            height: 56 * s,
                            child: Stack(
                              children: [
                                Positioned(
                                  left: 16 * s,
                                  bottom: 0,
                                  width: 48 * s,
                                  height: 48 * s,
                                  child: NasijBackButton(
                                    key: VerifyEmailScreen.backKey,
                                    onPressed: _handleBack,
                                    scale: s,
                                  ),
                                ),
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
                              ],
                            ),
                          ),
                          SizedBox(height: 2 * s),
                          SizedBox(
                            height: 190 * s,
                            child: Center(
                              child: Image.asset(
                                key: VerifyEmailScreen.envelopeKey,
                                _envelopeAsset,
                                width: 190 * s,
                                height: 190 * s,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          SizedBox(height: 12 * s),
                          widthBox(
                            Text(
                              key: VerifyEmailScreen.titleKey,
                              l10n.verifyEmailTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: NasijTextStyles.inter(
                                fontSize: 28 * s,
                                fontWeight: FontWeight.lerp(
                                  FontWeight.w600,
                                  FontWeight.w700,
                                  0.5,
                                )!,
                                height: 34 / 28,
                                color: _title,
                              ),
                            ),
                          ),
                          SizedBox(height: 16 * s),
                          widthBox(
                            Text(
                              key: VerifyEmailScreen.subtitleKey,
                              '${l10n.verifyEmailSubtitleLine1}\n'
                              '${l10n.verifyEmailSubtitleLine2}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: NasijTextStyles.inter(
                                fontSize: 16 * s,
                                height: 24 / 16,
                                color: _desc,
                              ),
                            ),
                          ),
                          SizedBox(height: 24 * s),
                          widthBox(
                            VerificationEmailRow(
                              rowKey: VerifyEmailScreen.emailRowKey,
                              emailKey: VerifyEmailScreen.emailKey,
                              editKey: VerifyEmailScreen.editEmailKey,
                              email: email,
                              scale: s,
                              onEdit: _handleEditEmail,
                              backgroundColor: _emailFill,
                              textColor: _title,
                              accentColor: _green,
                            ),
                          ),
                          SizedBox(height: 32 * s),
                          widthBox(
                            OtpCodeInput(
                              rowKey: VerifyEmailScreen.otpRowKey,
                              fieldKey: VerifyEmailScreen.otpKey,
                              controller: _controller,
                              scale: s,
                              activeColor: _green,
                              inactiveColor: _green,
                              textColor: _title,
                              fillColor: _bg,
                            ),
                          ),
                          SizedBox(height: 28 * s),
                          widthBox(
                            ResendCodeArea(
                              areaKey: VerifyEmailScreen.resendAreaKey,
                              textKey: VerifyEmailScreen.resendTextKey,
                              resendKey: VerifyEmailScreen.resendKey,
                              controller: _controller,
                              scale: s,
                              width: contentWidth,
                              textColor: _desc,
                              accentColor: _green,
                            ),
                          ),
                          SizedBox(height: 90 * s),
                          widthBox(
                            SizedBox(
                              height: 56 * s,
                              child: AnimatedBuilder(
                                animation: _controller,
                                builder: (context, _) {
                                  final enabled =
                                      _controller.isCodeComplete &&
                                      !_controller.isSubmitting &&
                                      !_controller.isResending;
                                  return NasijPressScale(
                                    enabled: enabled,
                                    child: FilledButton(
                                      key: VerifyEmailScreen.verifyKey,
                                      onPressed: enabled
                                          ? _controller.verify
                                          : null,
                                      style: ButtonStyle(
                                        backgroundColor:
                                            const WidgetStatePropertyAll(
                                              _green,
                                            ),
                                        foregroundColor:
                                            const WidgetStatePropertyAll(
                                              _continueFg,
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
                                          TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 16 * s,
                                            fontWeight: FontWeight.w600,
                                            height: 24 / 16,
                                          ),
                                        ),
                                        elevation: const WidgetStatePropertyAll(
                                          0,
                                        ),
                                      ),
                                      child: NasijMotionSwitcher(
                                        child: _controller.isSubmitting
                                            ? SizedBox(
                                                key: const ValueKey(
                                                  'verify-email-loading',
                                                ),
                                                width: 22 * s,
                                                height: 22 * s,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2 * s,
                                                  valueColor:
                                                      const AlwaysStoppedAnimation(
                                                        _continueFg,
                                                      ),
                                                ),
                                              )
                                            : Text(
                                                key: const ValueKey(
                                                  'verify-email-label',
                                                ),
                                                l10n.verifyEmailAction,
                                              ),
                                      ),
                                    ),
                                  );
                                },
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
