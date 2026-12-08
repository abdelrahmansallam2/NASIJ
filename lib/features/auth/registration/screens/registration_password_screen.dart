import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../../../../shared/widgets/nasij_back_button.dart';
import '../../../onboarding/widgets/nasij_background_glows.dart';
import '../../../onboarding/widgets/nasij_header_logo.dart';
import '../../validators/auth_validators.dart';
import '../services/registration_api_client.dart';
import '../services/registration_error_messages.dart';
import '../../widgets/auth_password_field.dart';
import '../models/choose_role_option.dart';
import '../models/registration_draft.dart';
import '../widgets/registration_field_style.dart';
import '../widgets/registration_progress_segment.dart';
import 'choose_role_screen.dart';

class RegistrationPasswordScreen extends StatefulWidget {
  const RegistrationPasswordScreen({
    super.key,
    required this.initialDraft,
    this.onBack,
    this.onSignIn,
    this.onContinue,
    this.onRoleSelected,
    this.onReviewDetails,
  });

  final RegistrationDraft initialDraft;
  final ValueChanged<RegistrationDraft>? onBack;
  final ValueChanged<RegistrationDraft>? onSignIn;
  final FutureOr<void> Function(RegistrationDraft draft)? onContinue;

  /// Called after a role change to Designer or Factory. The onboarding flow
  /// uses this to return to the details step so required role fields can be
  /// collected and validated again.
  final ValueChanged<RegistrationDraft>? onRoleSelected;

  /// Returns to the contact/details step after backend field-level errors.
  final ValueChanged<RegistrationDraft>? onReviewDetails;

  static const Key backKey = Key('registration-password-back');
  static const Key changeRoleKey = Key('registration-password-change-role');
  static const Key rolePillKey = Key('registration-password-role-pill');
  static const Key subtitleKey = Key('registration-password-subtitle');
  static const Key passwordKey = Key('registration-password-field');
  static const Key confirmPasswordKey = Key(
    'registration-confirm-password-field',
  );
  static const Key showPasswordKey = Key('registration-password-show');
  static const Key showConfirmPasswordKey = Key(
    'registration-confirm-password-show',
  );
  static const Key termsCheckboxKey = Key('registration-password-terms');
  static const Key termsTextKey = Key('registration-password-terms-text');
  static const Key termsErrorKey = Key('registration-password-terms-error');
  static const Key continueKey = Key('registration-password-continue');
  static const Key submissionErrorKey = Key(
    'registration-password-submission-error',
  );
  static const Key customerTypeCorrectionKey = Key(
    'registration-password-customer-type-correction',
  );
  static const Key reviewDetailsKey = Key(
    'registration-password-review-details',
  );
  static const Key conflictSignInKey = Key(
    'registration-password-conflict-sign-in',
  );
  static const Key fieldErrorsKey = Key('registration-password-field-errors');
  static const Key signInKey = Key('registration-password-sign-in');

  @override
  State<RegistrationPasswordScreen> createState() =>
      _RegistrationPasswordScreenState();
}

class _RegistrationPasswordScreenState
    extends State<RegistrationPasswordScreen> {
  static const double _dw = 390;
  static const double _dh = 844;
  static const Color _bg = Color(0xFFF7F5F0);
  static const Color _title = Color(0xFF202020);
  static const Color _desc = Color(0xFF555555);
  static const Color _green = Color(0xFF164B3F);
  static const Color _continueFg = Color(0xFFF7F5F0);

  late RegistrationDraft _draft;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmController;
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _submitted = false;
  bool _submitting = false;
  String? _submissionError;
  List<String> _fieldErrorMessages = const [];
  bool _customerTypeCorrectionAvailable = false;
  bool _reviewDetailsAvailable = false;
  bool _showConflictSignIn = false;
  bool _changingRole = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialDraft;
    _passwordController = TextEditingController(text: _draft.password);
    _confirmController = TextEditingController();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  String _roleLabel(AppLocalizations l10n, ChooseRoleOption role) {
    switch (role) {
      case ChooseRoleOption.customer:
        return l10n.roleCardCustomerTitle;
      case ChooseRoleOption.designer:
        return l10n.roleCardDesignerTitle;
      case ChooseRoleOption.factoryTailor:
        return l10n.roleCardFactoryTitle;
    }
  }

  void _syncDraftFromFields() {
    _draft = _draft.copyWith(password: _passwordController.text);
  }

  void _handleBack() {
    if (_submitting) return;
    _syncDraftFromFields();
    final onBack = widget.onBack;
    if (onBack != null) {
      onBack(_draft);
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _openSignIn() {
    if (_submitting) return;
    _syncDraftFromFields();
    widget.onSignIn?.call(_draft);
  }

  void _openReviewDetails() {
    if (_submitting) return;
    _syncDraftFromFields();
    widget.onReviewDetails?.call(_draft);
  }

  void _openChangeRole() {
    if (_changingRole || _submitting) return;
    _changingRole = true;
    _syncDraftFromFields();
    final previousRole = _draft.role;
    var selectedCustomerType = _draft.customerType;
    Navigator.of(context)
        .push<ChooseRoleOption>(
          NasijPageRoute<ChooseRoleOption>(
            builder: (_) => ChooseRoleScreen(
              key: const Key('registration-password-edit-role'),
              initialSelection: _draft.role,
              initialCustomerType: _draft.customerType,
              onCustomerTypeChanged: (type) => selectedCustomerType = type,
              onBack: () => Navigator.of(context).pop(),
              onContinue: (role) => Navigator.of(context).pop(role),
            ),
          ),
        )
        .then((selected) {
          if (!mounted) return;
          if (selected != null) {
            setState(
              () => _draft = _draft.copyWith(
                role: selected,
                customerType: selectedCustomerType,
                clearCustomerType: selectedCustomerType == null,
              ),
            );
            // Designer and Factory profiles need required fields that live on
            // the details step. Return there instead of submitting an empty
            // role profile.
            if (selected != previousRole &&
                selected != ChooseRoleOption.customer) {
              widget.onRoleSelected?.call(_draft);
            }
          } else if (selectedCustomerType != _draft.customerType) {
            setState(
              () => _draft = _draft.copyWith(
                customerType: selectedCustomerType,
                clearCustomerType: selectedCustomerType == null,
              ),
            );
          }
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _changingRole = false;
          });
        });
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

  static const Set<String> _detailsFields = {
    'name',
    'email',
    'phonenumber',
    'specialization',
    'bio',
    'experienceyears',
    'factoryname',
    'country',
    'city',
    'address',
    'productioncapacitypermonth',
  };

  String _errorMessage(AppLocalizations l10n, RegistrationApiException error) {
    return RegistrationErrorMessages.general(error, l10n);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitted = true);
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid || !_draft.acceptedTerms) return;
    final next = _draft.copyWith(
      password: _passwordController.text,
      confirmPassword: _confirmController.text,
    );
    _draft = next;
    final onContinue = widget.onContinue;
    if (onContinue == null) return;

    setState(() {
      _submitting = true;
      _submissionError = null;
      _fieldErrorMessages = const [];
      _customerTypeCorrectionAvailable = false;
      _reviewDetailsAvailable = false;
      _showConflictSignIn = false;
    });
    try {
      await onContinue(next);
    } on RegistrationApiException catch (error) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _submissionError = _errorMessage(l10n, error);
          _fieldErrorMessages = RegistrationErrorMessages.fieldMessages(
            error,
            l10n,
          );
          _customerTypeCorrectionAvailable = RegistrationErrorMessages.hasField(
            error,
            const {'customertype'},
          );
          _reviewDetailsAvailable =
              error.kind == RegistrationFailureKind.validationError &&
              RegistrationErrorMessages.hasField(error, _detailsFields);
          _showConflictSignIn = error.isDuplicateAccount;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _submissionError = AppLocalizations.of(
            context,
          )!.registrationFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mq = MediaQuery.of(context);
    final w = mq.size.width;
    final h = mq.size.height;
    final s = w / _dw;
    final topInset = mq.padding.top;
    final topAdjust = topInset > 44 * s ? topInset - 44 * s : 0.0;
    final keyboard = mq.viewInsets.bottom;
    final contentH = _dh * s + topAdjust + mq.padding.bottom;
    final roleLabel = _roleLabel(l10n, _draft.role);
    final showTermsError = _submitted && !_draft.acceptedTerms;

    Widget pos(double x, double y, double ww, double hh, Widget child) {
      return Positioned(
        left: x * s,
        top: topAdjust + y * s,
        width: ww * s,
        height: hh * s,
        child: child,
      );
    }

    Widget fieldLabel(String text) => Text(
      text,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14 * s,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        color: _green,
      ),
    );

    final canvas = SizedBox(
      width: w,
      height: contentH > h ? contentH : h,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          const Positioned.fill(child: ColoredBox(color: _bg)),
          const Positioned.fill(child: NasijBackgroundGlows()),
          Positioned(
            left: 0,
            top: topAdjust + 44 * s,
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
                    key: RegistrationPasswordScreen.backKey,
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
          pos(24, 124, 110, 4, _progress(true, s)),
          pos(140, 124, 110, 4, _progress(true, s)),
          pos(256, 124, 110, 4, _progress(true, s, animateOnFirstFrame: true)),
          pos(
            24,
            144,
            342,
            20,
            Text(
              l10n.registrationStep3Of3,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13 * s,
                fontWeight: FontWeight.w500,
                height: 20 / 13,
                color: _desc,
              ),
            ),
          ),
          Positioned(
            key: RegistrationPasswordScreen.rolePillKey,
            left: 24 * s,
            top: topAdjust + 184 * s,
            height: 32 * s,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: 119 * s, minHeight: 32 * s),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10 * s),
                decoration: BoxDecoration(
                  color: _bg,
                  borderRadius: BorderRadius.circular(16 * s),
                  border: Border.all(color: _green, width: 1 * s),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person_outline, size: 18 * s, color: _green),
                    SizedBox(width: 8 * s),
                    Text(
                      roleLabel,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13 * s,
                        fontWeight: FontWeight.w600,
                        height: 18 / 13,
                        color: _green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 254 * s,
            top: topAdjust + 176 * s,
            width: 112 * s,
            height: 48 * s,
            child: TextButton(
              key: RegistrationPasswordScreen.changeRoleKey,
              onPressed: _openChangeRole,
              style: ButtonStyle(
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                minimumSize: WidgetStatePropertyAll(Size(112 * s, 48 * s)),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: const WidgetStatePropertyAll(_green),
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
              child: Text(l10n.changeRole),
            ),
          ),
          pos(
            24,
            248,
            342,
            40,
            Text(
              l10n.createPasswordTitle,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 28 * s,
                fontWeight: FontWeight.w600,
                height: 34 / 28,
                color: _title,
              ),
            ),
          ),
          pos(
            24,
            294,
            342,
            24,
            Text(
              key: RegistrationPasswordScreen.subtitleKey,
              l10n.createPasswordSubtitle,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16 * s,
                fontWeight: FontWeight.w400,
                height: 24 / 16,
                color: _desc,
              ),
            ),
          ),
          Positioned(
            left: 24 * s,
            top: topAdjust + 356 * s,
            width: 342 * s,
            bottom: mq.padding.bottom,
            child: Form(
              key: _formKey,
              autovalidateMode: _submitted
                  ? AutovalidateMode.always
                  : AutovalidateMode.disabled,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: keyboard),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            fieldLabel(l10n.passwordLabel),
                            SizedBox(height: 8 * s),
                            SizedBox(
                              width: 342 * s,
                              child: AuthPasswordField(
                                fieldKey:
                                    RegistrationPasswordScreen.passwordKey,
                                toggleKey:
                                    RegistrationPasswordScreen.showPasswordKey,
                                controller: _passwordController,
                                focusNode: _passwordFocus,
                                enabled: !_submitting,
                                scale: s,
                                hintText: l10n.enterPassword,
                                obscure: _obscurePassword,
                                toggleTooltip: _obscurePassword
                                    ? l10n.showPassword
                                    : l10n.hidePassword,
                                onToggle: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                textInputAction: TextInputAction.next,
                                onFieldSubmitted: (_) =>
                                    _confirmFocus.requestFocus(),
                                validator: (v) => _validatePassword(v, l10n),
                              ),
                            ),
                            SizedBox(height: 24 * s),
                            fieldLabel(l10n.confirmPasswordLabel),
                            SizedBox(height: 8 * s),
                            SizedBox(
                              width: 342 * s,
                              child: AuthPasswordField(
                                fieldKey: RegistrationPasswordScreen
                                    .confirmPasswordKey,
                                toggleKey: RegistrationPasswordScreen
                                    .showConfirmPasswordKey,
                                controller: _confirmController,
                                focusNode: _confirmFocus,
                                enabled: !_submitting,
                                scale: s,
                                hintText: l10n.enterConfirmPassword,
                                obscure: _obscureConfirm,
                                toggleTooltip: _obscureConfirm
                                    ? l10n.showConfirmPassword
                                    : l10n.hideConfirmPassword,
                                onToggle: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm,
                                ),
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _submit(),
                                validator: (v) => _validateConfirm(v, l10n),
                              ),
                            ),
                            SizedBox(height: 14 * s),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 48 * s,
                                  height: 48 * s,
                                  child: InkWell(
                                    key: RegistrationPasswordScreen
                                        .termsCheckboxKey,
                                    onTap: _submitting
                                        ? null
                                        : () => setState(
                                            () => _draft = _draft.copyWith(
                                              acceptedTerms:
                                                  !_draft.acceptedTerms,
                                            ),
                                          ),
                                    child: Center(
                                      child: Container(
                                        width: 20 * s,
                                        height: 20 * s,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            4 * s,
                                          ),
                                          border: Border.all(
                                            color: _draft.acceptedTerms
                                                ? _green
                                                : RegistrationFieldStyle.border,
                                            width: 1 * s,
                                          ),
                                          color: _draft.acceptedTerms
                                              ? _green
                                              : Colors.transparent,
                                        ),
                                        child: _draft.acceptedTerms
                                            ? Icon(
                                                Icons.check,
                                                size: 14 * s,
                                                color: _bg,
                                              )
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 4 * s),
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 20 * s),
                                    child: RichText(
                                      key: RegistrationPasswordScreen
                                          .termsTextKey,
                                      text: TextSpan(
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12 * s,
                                          fontWeight: FontWeight.w400,
                                          height: 16 / 12,
                                          color: _desc,
                                        ),
                                        children: [
                                          TextSpan(text: '${l10n.iAgreeTo} '),
                                          TextSpan(
                                            text: l10n.termsOfService,
                                            style: const TextStyle(
                                              decoration:
                                                  TextDecoration.underline,
                                              color: _title,
                                            ),
                                          ),
                                          TextSpan(text: ' ${l10n.andTerms}\n'),
                                          TextSpan(
                                            text: l10n.privacyPolicy,
                                            style: const TextStyle(
                                              decoration:
                                                  TextDecoration.underline,
                                              color: _title,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            NasijAnimatedMessage(
                              child: showTermsError
                                  ? Padding(
                                      padding: EdgeInsets.only(
                                        left: 52 * s,
                                        top: 8 * s,
                                      ),
                                      child: Text(
                                        key: RegistrationPasswordScreen
                                            .termsErrorKey,
                                        l10n.termsRequired,
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12 * s,
                                          height: 16 / 12,
                                          color: RegistrationFieldStyle.error,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                            if (_submissionError != null)
                              Padding(
                                padding: EdgeInsets.only(top: 8 * s),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      key: RegistrationPasswordScreen
                                          .submissionErrorKey,
                                      _submissionError!,
                                      textAlign: TextAlign.start,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 12 * s,
                                        height: 16 / 12,
                                        color: RegistrationFieldStyle.error,
                                      ),
                                    ),
                                    if (_fieldErrorMessages.isNotEmpty)
                                      Padding(
                                        key: RegistrationPasswordScreen
                                            .fieldErrorsKey,
                                        padding: EdgeInsets.only(top: 4 * s),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            for (final message
                                                in _fieldErrorMessages)
                                              Text(
                                                message,
                                                textAlign: TextAlign.start,
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 12 * s,
                                                  height: 16 / 12,
                                                  color: RegistrationFieldStyle
                                                      .error,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    if (_showConflictSignIn)
                                      TextButton(
                                        key: RegistrationPasswordScreen
                                            .conflictSignInKey,
                                        onPressed: _openSignIn,
                                        style: TextButton.styleFrom(
                                          foregroundColor: _green,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 4 * s,
                                            vertical: 4 * s,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        child: Text(
                                          l10n.signIn,
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 13 * s,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    if (_customerTypeCorrectionAvailable)
                                      TextButton(
                                        key: RegistrationPasswordScreen
                                            .customerTypeCorrectionKey,
                                        onPressed: _openChangeRole,
                                        style: TextButton.styleFrom(
                                          foregroundColor: _green,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 4 * s,
                                            vertical: 4 * s,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        child: Text(
                                          l10n.reviewCustomerType,
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 13 * s,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    if (_reviewDetailsAvailable &&
                                        widget.onReviewDetails != null)
                                      TextButton(
                                        key: RegistrationPasswordScreen
                                            .reviewDetailsKey,
                                        onPressed: _openReviewDetails,
                                        style: TextButton.styleFrom(
                                          foregroundColor: _green,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 4 * s,
                                            vertical: 4 * s,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        child: Text(
                                          l10n.reviewDetails,
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 13 * s,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            SizedBox(height: 24 * s),
                            const Spacer(),
                            SizedBox(
                              width: 342 * s,
                              height: 56 * s,
                              child: NasijPressScale(
                                enabled: !_submitting,
                                child: FilledButton(
                                  key: RegistrationPasswordScreen.continueKey,
                                  onPressed: _submitting ? null : _submit,
                                  style: ButtonStyle(
                                    backgroundColor:
                                        WidgetStateProperty.resolveWith(
                                          (_) => _green,
                                        ),
                                    foregroundColor:
                                        WidgetStateProperty.resolveWith(
                                          (_) => _continueFg,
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
                                    elevation: const WidgetStatePropertyAll(0),
                                  ),
                                  child: NasijMotionSwitcher(
                                    child: _submitting
                                        ? SizedBox(
                                            key: const ValueKey(
                                              'registration-loading',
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
                                              'registration-label',
                                            ),
                                            l10n.createAccount,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 8 * s),
                            SizedBox(
                              width: 342 * s,
                              height: 48 * s,
                              child: TextButton(
                                key: RegistrationPasswordScreen.signInKey,
                                onPressed:
                                    _submitting || widget.onSignIn == null
                                    ? null
                                    : _openSignIn,
                                style: ButtonStyle(
                                  foregroundColor:
                                      WidgetStateProperty.resolveWith(
                                        (_) => _green,
                                      ),
                                  overlayColor: WidgetStatePropertyAll(
                                    _green.withValues(alpha: 0.06),
                                  ),
                                  padding: const WidgetStatePropertyAll(
                                    EdgeInsets.zero,
                                  ),
                                  minimumSize: WidgetStatePropertyAll(
                                    Size(342 * s, 48 * s),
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
                                child: Text(l10n.alreadyHaveAccountSignIn),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );

    return PopScope(
      canPop: !_submitting && widget.onBack == null,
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
          child: canvas,
        ),
      ),
    );
  }

  static Widget _progress(
    bool active,
    double s, {
    bool animateOnFirstFrame = false,
  }) => RegistrationProgressSegment(
    active: active,
    scale: s,
    animateOnFirstFrame: animateOnFirstFrame,
  );
}
