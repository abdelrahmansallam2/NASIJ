import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../../../../shared/styles/nasij_text_styles.dart';
import '../../../../shared/widgets/nasij_back_button.dart';
import '../../../onboarding/widgets/nasij_background_glows.dart';
import '../../../onboarding/widgets/nasij_header_logo.dart';
import '../../validators/auth_validators.dart';
import '../../widgets/auth_password_field.dart';
import '../services/reset_password_api_client.dart';
import 'forgot_password_screen.dart';

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key, this.onBack, this.onUpdatePassword});

  final VoidCallback? onBack;
  final Future<void> Function(
    String password,
    String confirmPassword,
    bool Function() isRequestCurrent,
  )?
  onUpdatePassword;

  static const String padlockAsset = ForgotPasswordScreen.illustrationAsset;

  static const Key backKey = Key('new-password-back');
  static const Key headerKey = Key('new-password-header');
  static const Key padlockKey = Key('new-password-padlock');
  static const Key titleKey = Key('new-password-title');
  static const Key subtitleKey = Key('new-password-subtitle');
  static const Key passwordLabelKey = Key('new-password-label');
  static const Key passwordKey = Key('new-password-field');
  static const Key showPasswordKey = Key('new-password-show');
  static const Key confirmPasswordLabelKey = Key('new-password-confirm-label');
  static const Key confirmPasswordKey = Key('new-password-confirm-field');
  static const Key showConfirmPasswordKey = Key('new-password-confirm-show');
  static const Key submitErrorKey = Key('new-password-submit-error');
  static const Key updateKey = Key('new-password-update');

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  static const double _referenceWidth = 390;
  static const double _referenceHeight = 844;
  static const Color _background = Color(0xFFF7F5F0);
  static const Color _ink = Color(0xFF202020);
  static const Color _secondary = Color(0xFF555555);
  static const Color _green = Color(0xFF164B3F);
  static const Color _cream = Color(0xFFF7F5F0);
  static const Rect _upperGlowBounds = Rect.fromLTWH(278, 70, 194, 288);
  static const Rect _lowerGlowBounds = Rect.fromLTWH(-66, 414, 194, 288);

  late final TextEditingController _passwordController;
  late final TextEditingController _confirmController;
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _submitted = false;
  bool _submitting = false;
  String? _submitError;
  int _requestGeneration = 0;

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController();
    _confirmController = TextEditingController();
  }

  @override
  void dispose() {
    _requestGeneration++;
    _passwordController.dispose();
    _confirmController.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    return AuthValidators.registrationPassword(value, l10n);
  }

  String? _validateConfirm(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    return AuthValidators.confirmPassword(
      value,
      _passwordController.text,
      l10n,
    );
  }

  void _handlePasswordChanged(String _) => _handleInputsChanged();

  void _handleConfirmChanged(String _) => _handleInputsChanged();

  void _handleInputsChanged() {
    if (_submitting || _submitError != null) {
      if (_submitting) _requestGeneration++;
      setState(() {
        _submitting = false;
        _submitError = null;
      });
    }
    if (!_submitted) return;
    _formKey.currentState?.validate();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitted = true);
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    final callback = widget.onUpdatePassword;
    if (callback == null) return;

    final password = _passwordController.text;
    final confirmation = _confirmController.text;
    final generation = ++_requestGeneration;
    bool isRequestCurrent() =>
        mounted &&
        generation == _requestGeneration &&
        _passwordController.text == password &&
        _confirmController.text == confirmation;

    setState(() {
      _submitting = true;
      _submitError = null;
    });
    try {
      await callback(password, confirmation, isRequestCurrent);
    } catch (error) {
      if (!mounted ||
          !isRequestCurrent() ||
          !(ModalRoute.of(context)?.isCurrent ?? true)) {
        return;
      }
      final l10n = AppLocalizations.of(context)!;
      final uncertain =
          error is ResetPasswordApiException &&
          (error.kind == ResetPasswordFailureKind.timeout ||
              error.kind == ResetPasswordFailureKind.network ||
              error.kind == ResetPasswordFailureKind.unreadable);
      setState(
        () => _submitError = uncertain
            ? l10n.passwordResetUnconfirmed
            : l10n.passwordResetFailed,
      );
    } finally {
      if (mounted &&
          isRequestCurrent() &&
          (ModalRoute.of(context)?.isCurrent ?? true)) {
        setState(() => _submitting = false);
      }
    }
  }

  void _goBack() {
    final callback = widget.onBack;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.of(context).maybePop();
  }

  TextStyle _labelStyle(double scale) => NasijTextStyles.inter(
    fontSize: 14 * scale,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
    color: _green,
  );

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
      key: NewPasswordScreen.headerKey,
      height: 56 * scale,
      child: Stack(
        children: [
          Positioned(
            left: 16 * scale,
            bottom: 0,
            width: 48 * scale,
            height: 48 * scale,
            child: NasijBackButton(
              key: NewPasswordScreen.backKey,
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
        SizedBox(height: 12 * scale),
        Center(
          child: ExcludeSemantics(
            child: Image.asset(
              key: NewPasswordScreen.padlockKey,
              NewPasswordScreen.padlockAsset,
              width: 122 * scale,
              height: 122 * scale,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
        SizedBox(height: 14 * scale),
        horizontal(
          Text(
            key: NewPasswordScreen.titleKey,
            '${l10n.newPasswordTitleLine1}\n'
            '${l10n.newPasswordTitleLine2}',
            textAlign: TextAlign.start,
            style: NasijTextStyles.inter(
              fontSize: 28 * scale,
              fontWeight: FontWeight.w600,
              height: 34 / 28,
              color: _ink,
            ).copyWith(fontVariations: const [FontVariation.weight(650)]),
          ),
        ),
        SizedBox(height: 18 * scale),
        horizontal(
          Text(
            key: NewPasswordScreen.subtitleKey,
            l10n.createPasswordSubtitle,
            style: NasijTextStyles.inter(
              fontSize: 16 * scale,
              height: 24 / 16,
              color: _secondary,
            ),
          ),
        ),
        SizedBox(height: 38 * scale),
        horizontal(
          Form(
            key: _formKey,
            autovalidateMode: _submitted
                ? AutovalidateMode.always
                : AutovalidateMode.disabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  key: NewPasswordScreen.passwordLabelKey,
                  l10n.newPasswordLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _labelStyle(scale),
                ),
                SizedBox(height: 8 * scale),
                AuthPasswordField(
                  fieldKey: NewPasswordScreen.passwordKey,
                  toggleKey: NewPasswordScreen.showPasswordKey,
                  controller: _passwordController,
                  focusNode: _passwordFocus,
                  scale: scale,
                  hintText: l10n.enterNewPassword,
                  obscure: _obscurePassword,
                  toggleTooltip: _obscurePassword
                      ? l10n.showPassword
                      : l10n.hidePassword,
                  toggleColor: _ink,
                  onToggle: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  textInputAction: TextInputAction.next,
                  textDirection: TextDirection.ltr,
                  onChanged: _handlePasswordChanged,
                  onFieldSubmitted: (_) => _confirmFocus.requestFocus(),
                  validator: (value) => _validatePassword(value, l10n),
                ),
                SizedBox(height: 24 * scale),
                Text(
                  key: NewPasswordScreen.confirmPasswordLabelKey,
                  l10n.confirmNewPasswordLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _labelStyle(scale),
                ),
                SizedBox(height: 8 * scale),
                AuthPasswordField(
                  fieldKey: NewPasswordScreen.confirmPasswordKey,
                  toggleKey: NewPasswordScreen.showConfirmPasswordKey,
                  controller: _confirmController,
                  focusNode: _confirmFocus,
                  scale: scale,
                  hintText: l10n.reenterNewPassword,
                  obscure: _obscureConfirm,
                  toggleTooltip: _obscureConfirm
                      ? l10n.showConfirmPassword
                      : l10n.hideConfirmPassword,
                  toggleColor: _ink,
                  onToggle: () =>
                      setState(() => _obscureConfirm = !_obscureConfirm),
                  textInputAction: TextInputAction.done,
                  textDirection: TextDirection.ltr,
                  onChanged: _handleConfirmChanged,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (value) => _validateConfirm(value, l10n),
                ),
                NasijAnimatedMessage(
                  child: _submitError == null
                      ? null
                      : Padding(
                          padding: EdgeInsets.only(top: 12 * scale),
                          child: Text(
                            key: NewPasswordScreen.submitErrorKey,
                            _submitError!,
                            style: NasijTextStyles.inter(
                              fontSize: 12 * scale,
                              height: 16 / 12,
                              color: const Color(0xFFB3261E),
                            ),
                          ),
                        ),
                ),
                SizedBox(height: 112 * scale),
                SizedBox(
                  height: 56 * scale,
                  child: NasijPressScale(
                    enabled: !_submitting,
                    child: FilledButton(
                      key: NewPasswordScreen.updateKey,
                      onPressed: _submitting ? null : _submit,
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
                        child: _submitting
                            ? SizedBox(
                                key: const ValueKey('new-password-loading'),
                                width: 22 * scale,
                                height: 22 * scale,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(_cream),
                                ),
                              )
                            : Text(
                                key: const ValueKey(
                                  'new-password-button-label',
                                ),
                                l10n.updatePassword,
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 88 * scale + mq.padding.bottom),
      ],
    );

    return PopScope(
      canPop: widget.onBack == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _goBack();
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
                  upperBounds: _upperGlowBounds,
                  lowerBounds: _lowerGlowBounds,
                ),
              ),
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: contentHeight),
                    child: content,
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
