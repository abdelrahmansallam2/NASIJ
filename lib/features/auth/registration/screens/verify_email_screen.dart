import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../../../../shared/widgets/nasij_back_button.dart';
import '../../../onboarding/widgets/nasij_background_glows.dart';
import '../../../onboarding/widgets/nasij_header_logo.dart';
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

  static String formatCountdown(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainder = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainder';
  }

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const double _dw = 390;
  static const double _dh = 844;
  static const double _otpHeight = 56;
  static const double _otpGap = 8;
  static const Color _bg = Color(0xFFF7F5F0);
  static const Color _title = Color(0xFF202020);
  static const Color _desc = Color(0xFF555555);
  static const Color _green = Color(0xFF164B3F);
  static const Color _emailFill = Color(0xFFF2F2F2);
  static const Color _continueFg = Color(0xFFF7F5F0);
  static const String _placeholderEmail = 'alex@example.com';
  static const String _envelopeAsset = 'assets/icons/verify_email_envelope.png';

  late final VerifyEmailController _controller;
  late final List<TextEditingController> _otpControllers;
  late final List<FocusNode> _focusNodes;
  int _activeIndex = 0;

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
    _otpControllers = List.generate(
      VerifyEmailController.codeLength,
      (_) => TextEditingController(),
    );
    _focusNodes = List.generate(VerifyEmailController.codeLength, (index) {
      return FocusNode(
        onKeyEvent: (node, event) => _handleKeyEvent(index, event),
      );
    });
    for (var i = 0; i < _focusNodes.length; i++) {
      _focusNodes[i].addListener(() {
        if (_focusNodes[i].hasFocus && mounted) {
          setState(() => _activeIndex = i);
        }
      });
    }
    _controller.addListener(_syncOtpControllers);
    _syncOtpControllers();
  }

  @override
  void dispose() {
    _controller.removeListener(_syncOtpControllers);
    if (widget.controller == null) {
      _controller.dispose();
    }
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      final target = _controller.deleteBackward(index);
      _focus(target);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _syncOtpControllers() {
    for (var i = 0; i < _otpControllers.length; i++) {
      final value = _controller.digitAt(i);
      if (_otpControllers[i].text != value) {
        _otpControllers[i].text = value;
        _otpControllers[i].selection = TextSelection.collapsed(
          offset: value.length,
        );
      }
    }
  }

  void _focus(int index) {
    final clamped = index < 0
        ? 0
        : index >= VerifyEmailController.codeLength
        ? VerifyEmailController.codeLength - 1
        : index;
    _focusNodes[clamped].requestFocus();
    if (_activeIndex != clamped) {
      setState(() => _activeIndex = clamped);
    }
  }

  void _handleChanged(int index, String value) {
    final target = _controller.setDigit(index, value);
    _focus(target);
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
    final resendHeight = 20 * s;
    final email = widget.initialDraft.email.trim().isEmpty
        ? _placeholderEmail
        : widget.initialDraft.email.trim();

    Widget widthBox(Widget child) => Center(
      child: SizedBox(width: contentWidth, child: child),
    );

    OutlineInputBorder otpBorder(int index) {
      final active = index == _activeIndex;
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(10 * s),
        borderSide: BorderSide(
          color: active ? _green : _green.withValues(alpha: 0.4),
          width: active ? 2 * s : 1 * s,
        ),
      );
    }

    Widget otpField(int index, double width) {
      final border = otpBorder(index);
      return SizedBox(
        width: width,
        height: _otpHeight,
        child: TextField(
          key: VerifyEmailScreen.otpKey(index),
          controller: _otpControllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          textInputAction: index == VerifyEmailController.codeLength - 1
              ? TextInputAction.done
              : TextInputAction.next,
          autofillHints: index == 0 ? const [AutofillHints.oneTimeCode] : null,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autocorrect: false,
          enableSuggestions: false,
          expands: true,
          minLines: null,
          maxLines: null,
          textAlign: TextAlign.center,
          textAlignVertical: TextAlignVertical.center,
          showCursor: true,
          cursorColor: _green,
          cursorWidth: 2 * s,
          cursorHeight: 24 * s,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16 * s,
            fontWeight: FontWeight.w600,
            height: 24 / 16,
            color: _title,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: _bg,
            counterText: '',
            isDense: false,
            contentPadding: EdgeInsets.zero,
            constraints: BoxConstraints.tightFor(height: _otpHeight),
            border: border,
            enabledBorder: border,
            focusedBorder: border,
          ),
          onChanged: (value) => _handleChanged(index, value),
          onSubmitted: (_) => _focus(
            index + 1 < VerifyEmailController.codeLength ? index + 1 : index,
          ),
        ),
      );
    }

    Widget otpRow = LayoutBuilder(
      key: VerifyEmailScreen.otpRowKey,
      builder: (context, constraints) {
        final gap = _otpGap;
        final available = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : contentWidth;
        final boxWidth = (available - gap * 5) / 6;
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              for (var i = 0; i < VerifyEmailController.codeLength; i++) ...[
                otpField(i, boxWidth),
                if (i < VerifyEmailController.codeLength - 1)
                  SizedBox(width: gap),
              ],
            ],
          ),
        );
      },
    );

    Widget resendArea = AnimatedBuilder(
      key: VerifyEmailScreen.resendAreaKey,
      animation: _controller,
      builder: (context, _) {
        if (!_controller.canResend) {
          return SizedBox(
            height: resendHeight,
            child: Center(
              child: Text(
                key: VerifyEmailScreen.resendTextKey,
                l10n.resendCodeIn(
                  VerifyEmailScreen.formatCountdown(
                    _controller.remainingSeconds,
                  ),
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14 * s,
                  fontWeight: FontWeight.w500,
                  height: 20 / 14,
                  color: _desc,
                ),
              ),
            ),
          );
        }
        return SizedBox(
          height: resendHeight,
          child: TextButton(
            key: VerifyEmailScreen.resendKey,
            onPressed: _controller.isResending ? null : _controller.resend,
            style: ButtonStyle(
              foregroundColor: const WidgetStatePropertyAll(_green),
              overlayColor: WidgetStatePropertyAll(
                _green.withValues(alpha: 0.06),
              ),
              padding: const WidgetStatePropertyAll(EdgeInsets.zero),
              fixedSize: WidgetStatePropertyAll(
                Size(contentWidth, resendHeight),
              ),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: WidgetStatePropertyAll(
                TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14 * s,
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
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 28 * s,
                                fontWeight: FontWeight.lerp(
                                  FontWeight.w600,
                                  FontWeight.w700,
                                  0.5,
                                ),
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
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16 * s,
                                fontWeight: FontWeight.w400,
                                height: 24 / 16,
                                color: _desc,
                              ),
                            ),
                          ),
                          SizedBox(height: 24 * s),
                          widthBox(
                            Container(
                              key: VerifyEmailScreen.emailRowKey,
                              height: 48 * s,
                              padding: EdgeInsets.only(
                                left: 14 * s,
                                right: 4 * s,
                              ),
                              decoration: BoxDecoration(
                                color: _emailFill,
                                borderRadius: BorderRadius.circular(12 * s),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.mail_outline,
                                    size: 20 * s,
                                    color: _title,
                                  ),
                                  SizedBox(width: 12 * s),
                                  Expanded(
                                    child: Text(
                                      key: VerifyEmailScreen.emailKey,
                                      email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 14 * s,
                                        fontWeight: FontWeight.w500,
                                        height: 20 / 14,
                                        color: _title,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12 * s),
                                  SizedBox(
                                    width: 56 * s,
                                    height: 48 * s,
                                    child: TextButton(
                                      key: VerifyEmailScreen.editEmailKey,
                                      onPressed: _handleEditEmail,
                                      style: ButtonStyle(
                                        foregroundColor:
                                            const WidgetStatePropertyAll(
                                              _green,
                                            ),
                                        overlayColor: WidgetStatePropertyAll(
                                          _green.withValues(alpha: 0.06),
                                        ),
                                        padding: const WidgetStatePropertyAll(
                                          EdgeInsets.zero,
                                        ),
                                        minimumSize: WidgetStatePropertyAll(
                                          Size(56 * s, 48 * s),
                                        ),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        textStyle: WidgetStatePropertyAll(
                                          TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 14 * s,
                                            fontWeight: FontWeight.w600,
                                            height: 20 / 14,
                                          ),
                                        ),
                                      ),
                                      child: Text(l10n.editEmail),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 32 * s),
                          widthBox(SizedBox(height: _otpHeight, child: otpRow)),
                          SizedBox(height: 28 * s),
                          widthBox(resendArea),
                          SizedBox(height: 90 * s),
                          widthBox(
                            SizedBox(
                              height: 56 * s,
                              child: AnimatedBuilder(
                                animation: _controller,
                                builder: (context, _) {
                                  final enabled =
                                      _controller.isCodeComplete &&
                                      !_controller.isSubmitting;
                                  return FilledButton(
                                    key: VerifyEmailScreen.verifyKey,
                                    onPressed: enabled
                                        ? _controller.verify
                                        : null,
                                    style: ButtonStyle(
                                      backgroundColor:
                                          const WidgetStatePropertyAll(_green),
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
                                    child: Text(l10n.verifyEmailAction),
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
