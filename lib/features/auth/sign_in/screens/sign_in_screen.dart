import 'package:flutter/material.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../../../../shared/styles/nasij_text_styles.dart';
import '../../../onboarding/widgets/nasij_background_glows.dart';
import '../../../onboarding/widgets/nasij_header_logo.dart';
import '../../registration/widgets/registration_field_style.dart';
import '../../validators/auth_validators.dart';
import '../../widgets/auth_password_visibility_toggle.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({
    super.key,
    this.onSignIn,
    this.onForgotPassword,
    this.onCreateAccount,
  });

  final Future<void> Function(String email, String password)? onSignIn;
  final ValueChanged<String>? onForgotPassword;
  final VoidCallback? onCreateAccount;

  static const Key illustrationKey = Key('sign-in-illustration');
  static const Key titleKey = Key('sign-in-title');
  static const Key subtitleKey = Key('sign-in-subtitle');
  static const Key emailKey = Key('sign-in-email');
  static const Key passwordKey = Key('sign-in-password');
  static const Key showPasswordKey = Key('sign-in-password-show');
  static const Key forgotPasswordKey = Key('sign-in-forgot-password');
  static const Key signInKey = Key('sign-in-continue');
  static const Key createAccountKey = Key('sign-in-create-account');

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  static const double _referenceWidth = 390;
  static const double _referenceHeight = 844;
  static const Color _background = Color(0xFFF7F5F0);
  static const Color _title = Color(0xFF202020);
  static const Color _secondary = Color(0xFF555555);
  static const Color _green = Color(0xFF164B3F);
  static const Color _cream = Color(0xFFF7F5F0);

  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _submitted = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    return AuthValidators.email(value, l10n);
  }

  String? _validatePassword(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    if ((value ?? '').isEmpty) return l10n.passwordRequired;
    return null;
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitted = true);
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    final callback = widget.onSignIn;
    if (callback == null) return;

    setState(() => _submitting = true);
    try {
      // TODO(api): Connect the real sign-in request.
      await callback(_emailController.text.trim(), _passwordController.text);
    } finally {
      if (mounted) setState(() => _submitting = false);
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

    Widget horizontal(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: 24 * scale),
      child: child,
    );

    Widget label(String text) => Text(
      text,
      style: NasijTextStyles.inter(
        fontSize: 14 * scale,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        color: _green,
      ),
    );

    Widget linkButton({
      required Key key,
      required VoidCallback? onPressed,
      required Widget child,
    }) => SizedBox(
      height: 48 * scale,
      child: TextButton(
        key: key,
        onPressed: onPressed,
        style: ButtonStyle(
          foregroundColor: const WidgetStatePropertyAll(_green),
          overlayColor: WidgetStatePropertyAll(_green.withValues(alpha: 0.06)),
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
        child: child,
      ),
    );

    final hero = SizedBox(
      width: width,
      height: 314 * scale,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 88 * scale,
            top: 49 * scale,
            width: 214 * scale,
            height: 214 * scale,
            child: ExcludeSemantics(
              child: Image.asset(
                key: SignInScreen.illustrationKey,
                'assets/images/onboarding_sign_in_rack_mannequin.png',
                width: 214 * scale,
                height: 214 * scale,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            width: width,
            height: 56 * scale,
            child: Align(
              alignment: Alignment.center,
              child: ExcludeSemantics(
                child: NasijHeaderLogo(
                  width: 86.24 * scale,
                  darkColor: const Color(0xFF000000),
                  greenColor: _green,
                ),
              ),
            ),
          ),
          Positioned(
            left: 24 * scale,
            top: 244 * scale,
            width: 342 * scale,
            height: 34 * scale,
            child: Text(
              key: SignInScreen.titleKey,
              l10n.signInTitle,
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
          Positioned(
            left: 24 * scale,
            top: 290 * scale,
            width: 342 * scale,
            height: 24 * scale,
            child: Text(
              key: SignInScreen.subtitleKey,
              l10n.signInSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NasijTextStyles.inter(
                fontSize: 16 * scale,
                height: 24 / 16,
                color: _secondary,
              ),
            ),
          ),
        ],
      ),
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: headerTop),
        hero,
        SizedBox(height: 30 * scale),
        horizontal(label(l10n.emailAddress)),
        SizedBox(height: 8 * scale),
        horizontal(
          TextFormField(
            key: SignInScreen.emailKey,
            controller: _emailController,
            focusNode: _emailFocus,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.username],
            textInputAction: TextInputAction.next,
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
            onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
            validator: (value) => _validateEmail(value, l10n),
          ),
        ),
        SizedBox(height: 24 * scale),
        horizontal(label(l10n.passwordLabel)),
        SizedBox(height: 8 * scale),
        horizontal(
          TextFormField(
            key: SignInScreen.passwordKey,
            controller: _passwordController,
            focusNode: _passwordFocus,
            obscureText: _obscurePassword,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            cursorColor: RegistrationFieldStyle.labelGreen,
            style: RegistrationFieldStyle.textStyle(
              s: scale,
              fill: _background,
            ),
            decoration:
                RegistrationFieldStyle.decoration(
                  s: scale,
                  hintText: l10n.enterPassword,
                  fill: _background,
                ).copyWith(
                  contentPadding: EdgeInsets.only(
                    left: 16 * scale,
                    right: 4 * scale,
                    top: 16 * scale,
                    bottom: 16 * scale,
                  ),
                  suffixIcon: AuthPasswordVisibilityToggle(
                    key: SignInScreen.showPasswordKey,
                    scale: scale,
                    obscure: _obscurePassword,
                    tooltip: _obscurePassword
                        ? l10n.showPassword
                        : l10n.hidePassword,
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  suffixIconConstraints: BoxConstraints.tight(
                    Size(48 * scale, 48 * scale),
                  ),
                ),
            onFieldSubmitted: (_) => _submit(),
            validator: (value) => _validatePassword(value, l10n),
          ),
        ),
        SizedBox(height: 12 * scale),
        horizontal(
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SizedBox(
              width: 148 * scale,
              child: linkButton(
                key: SignInScreen.forgotPasswordKey,
                onPressed: () =>
                    widget.onForgotPassword?.call(_emailController.text.trim()),
                child: Text(l10n.forgotPassword),
              ),
            ),
          ),
        ),
        SizedBox(height: 60 * scale),
        horizontal(
          SizedBox(
            width: 342 * scale,
            height: 56 * scale,
            child: FilledButton(
              key: SignInScreen.signInKey,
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
              child: Text(l10n.signIn),
            ),
          ),
        ),
        SizedBox(height: 8 * scale),
        horizontal(
          SizedBox(
            width: 342 * scale,
            child: linkButton(
              key: SignInScreen.createAccountKey,
              onPressed: widget.onCreateAccount,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.newToNasijCreateAccount),
              ),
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
