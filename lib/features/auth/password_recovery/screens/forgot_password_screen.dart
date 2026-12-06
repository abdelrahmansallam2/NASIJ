import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../../../../shared/styles/nasij_text_styles.dart';
import '../../../../shared/widgets/nasij_back_button.dart';
import '../../../onboarding/widgets/nasij_background_glows.dart';
import '../../../onboarding/widgets/nasij_header_logo.dart';
import '../../registration/widgets/registration_field_style.dart';
import '../../validators/auth_validators.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    this.initialEmail = '',
    this.onBack,
    this.onSendCode,
  });

  final String initialEmail;
  final VoidCallback? onBack;
  final Future<void> Function(String email, bool Function() isRequestCurrent)?
  onSendCode;

  static const String illustrationAsset =
      'assets/icons/forgot_password_padlock.png';
  static const Key backKey = Key('forgot-password-back');
  static const Key illustrationKey = Key('forgot-password-illustration');
  static const Key titleKey = Key('forgot-password-title');
  static const Key subtitleKey = Key('forgot-password-subtitle');
  static const Key emailLabelKey = Key('forgot-password-email-label');
  static const Key emailKey = Key('forgot-password-email');
  static const Key sendCodeKey = Key('forgot-password-send-code');
  static const Key backToSignInKey = Key('forgot-password-back-to-sign-in');

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const double _referenceWidth = 390;
  static const double _referenceHeight = 844;
  static const Color _background = Color(0xFFF7F5F0);
  static const Color _title = Color(0xFF202020);
  static const Color _secondary = Color(0xFF555555);
  static const Color _green = Color(0xFF164B3F);
  static const Color _cream = Color(0xFFF7F5F0);

  late final TextEditingController _emailController;
  final FocusNode _emailFocus = FocusNode();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _submitted = false;
  bool _submitting = false;
  int _requestGeneration = 0;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _requestGeneration++;
    _emailController.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    return AuthValidators.email(value, l10n);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitted = true);
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    final callback = widget.onSendCode;
    if (callback == null) return;

    final email = _emailController.text.trim();
    final generation = ++_requestGeneration;
    bool isRequestCurrent() =>
        mounted &&
        generation == _requestGeneration &&
        _emailController.text.trim() == email;

    setState(() => _submitting = true);
    try {
      await callback(email, isRequestCurrent);
    } finally {
      if (mounted && isRequestCurrent()) {
        setState(() => _submitting = false);
      }
    }
  }

  void _handleEmailChanged(String _) {
    if (!_submitting) return;
    _requestGeneration++;
    setState(() => _submitting = false);
  }

  void _goBack() {
    final callback = widget.onBack;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.of(context).maybePop();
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

    Widget horizontal(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: 24 * scale),
      child: child,
    );

    final header = SizedBox(
      height: 56 * scale,
      child: Stack(
        children: [
          Positioned(
            left: 16 * scale,
            bottom: 0,
            width: 48 * scale,
            height: 48 * scale,
            child: NasijBackButton(
              key: ForgotPasswordScreen.backKey,
              onPressed: _goBack,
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
        SizedBox(height: 26.5 * scale),
        Center(
          child: ExcludeSemantics(
            child: Image.asset(
              key: ForgotPasswordScreen.illustrationKey,
              ForgotPasswordScreen.illustrationAsset,
              width: 159 * scale,
              height: 159 * scale,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
        SizedBox(height: 26.5 * scale),
        horizontal(
          Text(
            key: ForgotPasswordScreen.titleKey,
            l10n.forgotPasswordTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NasijTextStyles.inter(
              fontSize: 28 * scale,
              fontWeight: FontWeight.w600,
              height: 34 / 28,
              color: _title,
            ),
          ),
        ),
        SizedBox(height: 16 * scale),
        horizontal(
          Text(
            key: ForgotPasswordScreen.subtitleKey,
            '${l10n.forgotPasswordSubtitleLine1}\n'
            '${l10n.forgotPasswordSubtitleLine2}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: NasijTextStyles.inter(
              fontSize: 16 * scale,
              height: 24 / 16,
              color: _secondary,
            ),
          ),
        ),
        SizedBox(height: 40 * scale),
        horizontal(
          Text(
            key: ForgotPasswordScreen.emailLabelKey,
            l10n.emailAddress,
            style: NasijTextStyles.inter(
              fontSize: 14 * scale,
              fontWeight: FontWeight.w600,
              height: 20 / 14,
              color: _green,
            ),
          ),
        ),
        SizedBox(height: 8 * scale),
        horizontal(
          TextFormField(
            key: ForgotPasswordScreen.emailKey,
            controller: _emailController,
            focusNode: _emailFocus,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            textDirection: TextDirection.ltr,
            cursorColor: RegistrationFieldStyle.labelGreen,
            style: RegistrationFieldStyle.textStyle(
              s: scale,
              fill: _background,
            ),
            decoration: RegistrationFieldStyle.decoration(
              s: scale,
              hintText: l10n.enterEmailAddress,
              fill: _background,
            ),
            onChanged: _handleEmailChanged,
            onFieldSubmitted: (_) => _submit(),
            validator: (value) => _validateEmail(value, l10n),
          ),
        ),
        SizedBox(height: 166 * scale),
        horizontal(
          SizedBox(
            height: 56 * scale,
            child: NasijPressScale(
              enabled: !_submitting,
              child: FilledButton(
                key: ForgotPasswordScreen.sendCodeKey,
                onPressed: _submitting ? null : _submit,
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (_) => _green,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (_) => _cream,
                  ),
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
                  child: _submitting
                      ? SizedBox(
                          key: const ValueKey('forgot-password-loading'),
                          width: 22 * scale,
                          height: 22 * scale,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _cream,
                          ),
                        )
                      : Text(
                          key: const ValueKey('forgot-password-label'),
                          l10n.sendCode,
                        ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 8 * scale),
        horizontal(
          SizedBox(
            height: 48 * scale,
            child: TextButton(
              key: ForgotPasswordScreen.backToSignInKey,
              onPressed: _goBack,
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

    return Scaffold(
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
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _submitted
                        ? AutovalidateMode.always
                        : AutovalidateMode.disabled,
                    child: content,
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
