import 'package:flutter/material.dart';
import 'package:nasij/core/motion/nasij_motion_widgets.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/l10n/app_localizations.dart';

import '../../../../shared/widgets/nasij_back_button.dart';
import '../../../onboarding/widgets/nasij_background_glows.dart';
import '../../../onboarding/widgets/nasij_header_logo.dart';
import '../../validators/auth_validators.dart';
import '../models/choose_role_option.dart';
import '../models/registration_draft.dart';
import '../widgets/registration_field_style.dart';
import '../widgets/registration_progress_segment.dart';
import 'choose_role_screen.dart';

class RegistrationNameScreen extends StatefulWidget {
  const RegistrationNameScreen({
    super.key,
    required this.initialDraft,
    this.onBack,
    this.onSignIn,
    this.onContinue,
  });

  final RegistrationDraft initialDraft;
  final VoidCallback? onBack;
  final ValueChanged<RegistrationDraft>? onSignIn;
  final ValueChanged<RegistrationDraft>? onContinue;

  static const Key backKey = Key('registration-name-back');
  static const Key changeRoleKey = Key('registration-name-change-role');
  static const Key firstNameKey = Key('registration-name-first-name');
  static const Key lastNameKey = Key('registration-name-last-name');
  static const Key continueKey = Key('registration-name-continue');
  static const Key signInKey = Key('registration-name-sign-in');
  static const Key rolePillKey = Key('registration-name-role-pill');

  @override
  State<RegistrationNameScreen> createState() => _RegistrationNameScreenState();
}

class _RegistrationNameScreenState extends State<RegistrationNameScreen> {
  static const double _dw = 390;
  static const double _dh = 844;
  static const Color _bg = Color(0xFFF7F5F0);
  static const Color _title = Color(0xFF202020);
  static const Color _desc = Color(0xFF555555);
  static const Color _green = Color(0xFF164B3F);
  static const Color _continueFg = Color(0xFFF7F5F0);

  late RegistrationDraft _draft;
  late final TextEditingController _firstController;
  late final TextEditingController _lastController;
  final FocusNode _firstFocus = FocusNode();
  final FocusNode _lastFocus = FocusNode();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _submitted = false;
  bool _changingRole = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialDraft;
    _firstController = TextEditingController(text: _draft.firstName);
    _lastController = TextEditingController(text: _draft.lastName);
  }

  @override
  void dispose() {
    _firstController.dispose();
    _lastController.dispose();
    _firstFocus.dispose();
    _lastFocus.dispose();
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
    _draft = _draft.copyWith(
      firstName: _firstController.text,
      lastName: _lastController.text,
    );
  }

  void _openSignIn() {
    _syncDraftFromFields();
    widget.onSignIn?.call(_draft);
  }

  void _openChangeRole() {
    if (_changingRole) return;
    _changingRole = true;
    _syncDraftFromFields();
    var selectedCustomerType = _draft.customerType;
    Navigator.of(context)
        .push<ChooseRoleOption>(
          NasijPageRoute<ChooseRoleOption>(
            builder: (_) => ChooseRoleScreen(
              key: const Key('registration-name-edit-role'),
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

  String? _validateName(
    String? value,
    String requiredMessage,
    String tooLongMessage,
  ) {
    if (!_submitted) return null;
    final text = value?.trim() ?? '';
    if (text.isEmpty) return requiredMessage;
    if (text.length > AuthValidators.nameMaxLength) return tooLongMessage;
    return null;
  }

  void _submit() {
    setState(() => _submitted = true);
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    final next = _draft.copyWith(
      firstName: _firstController.text.trim(),
      lastName: _lastController.text.trim(),
    );
    _draft = next;
    widget.onContinue?.call(next);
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
    final scroll = keyboard > 0 || contentH > h;

    Widget pos(double x, double y, double ww, double hh, Widget child) {
      return Positioned(
        left: x * s,
        top: topAdjust + y * s,
        width: ww * s,
        height: hh * s,
        child: child,
      );
    }

    InputDecoration decoration(String hint) {
      return RegistrationFieldStyle.decoration(s: s, hintText: hint, fill: _bg);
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

    final roleLabel = _roleLabel(l10n, _draft.role);

    final canvas = SizedBox(
      width: w,
      height: scroll ? contentH : h,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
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
                    key: RegistrationNameScreen.backKey,
                    onPressed:
                        widget.onBack ?? () => Navigator.of(context).maybePop(),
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
          pos(24, 124, 110, 4, _progress(true, s, animateOnFirstFrame: true)),
          pos(140, 124, 110, 4, _progress(false, s)),
          pos(256, 124, 110, 4, _progress(false, s)),
          pos(
            24,
            144,
            342,
            20,
            Text(
              l10n.registrationStep1Of3,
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
            key: RegistrationNameScreen.rolePillKey,
            left: 24 * s,
            top: topAdjust + 184 * s,
            height: 32 * s,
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
                      fontSize: 14 * s,
                      fontWeight: FontWeight.w500,
                      height: 20 / 14,
                      color: _green,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 254 * s,
            top: topAdjust + 176 * s,
            width: 112 * s,
            height: 48 * s,
            child: TextButton(
              key: RegistrationNameScreen.changeRoleKey,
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
              l10n.whatsYourNameTitle,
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
              l10n.letsStartWithBasics,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16 * s,
                fontWeight: FontWeight.w400,
                height: 24 / 16,
                color: _desc,
              ),
            ),
          ),
          pos(
            24,
            356,
            342,
            320,
            Form(
              key: _formKey,
              autovalidateMode: _submitted
                  ? AutovalidateMode.always
                  : AutovalidateMode.disabled,
              child: SingleChildScrollView(
                primary: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    fieldLabel(l10n.firstName),
                    SizedBox(height: 8 * s),
                    SizedBox(
                      width: 342 * s,
                      child: TextFormField(
                        key: RegistrationNameScreen.firstNameKey,
                        controller: _firstController,
                        focusNode: _firstFocus,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.name,
                        autofillHints: const [AutofillHints.givenName],
                        textCapitalization: TextCapitalization.words,
                        cursorColor: RegistrationFieldStyle.labelGreen,
                        style: RegistrationFieldStyle.textStyle(
                          s: s,
                          fill: _bg,
                        ),
                        decoration: decoration(l10n.enterFirstName),
                        onFieldSubmitted: (_) => _lastFocus.requestFocus(),
                        validator: (v) => _validateName(
                          v,
                          l10n.firstNameRequired,
                          l10n.registrationNameTooLong,
                        ),
                      ),
                    ),
                    SizedBox(height: 24 * s),
                    fieldLabel(l10n.lastName),
                    SizedBox(height: 8 * s),
                    SizedBox(
                      width: 342 * s,
                      child: TextFormField(
                        key: RegistrationNameScreen.lastNameKey,
                        controller: _lastController,
                        focusNode: _lastFocus,
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.name,
                        autofillHints: const [AutofillHints.familyName],
                        textCapitalization: TextCapitalization.words,
                        cursorColor: RegistrationFieldStyle.labelGreen,
                        style: RegistrationFieldStyle.textStyle(
                          s: s,
                          fill: _bg,
                        ),
                        decoration: decoration(l10n.enterLastName),
                        onFieldSubmitted: (_) => _submit(),
                        validator: (v) => _validateName(
                          v,
                          l10n.lastNameRequired,
                          l10n.registrationNameTooLong,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          pos(
            24,
            700,
            342,
            56,
            NasijPressScale(
              child: FilledButton(
                key: RegistrationNameScreen.continueKey,
                onPressed: _submit,
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (_) => _green,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (_) => _continueFg,
                  ),
                  overlayColor: WidgetStatePropertyAll(
                    Colors.white.withValues(alpha: 0.08),
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14 * s),
                    ),
                  ),
                  padding: const WidgetStatePropertyAll(EdgeInsets.zero),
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
                child: Text(l10n.continueAction),
              ),
            ),
          ),
          pos(
            24,
            764,
            342,
            48,
            TextButton(
              key: RegistrationNameScreen.signInKey,
              onPressed: widget.onSignIn == null ? null : _openSignIn,
              style: ButtonStyle(
                foregroundColor: WidgetStateProperty.resolveWith((_) => _green),
                overlayColor: WidgetStatePropertyAll(
                  _green.withValues(alpha: 0.06),
                ),
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                minimumSize: WidgetStatePropertyAll(Size(342 * s, 48 * s)),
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
              child: Text(l10n.alreadyHaveAccountSignIn),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: _bg,
      resizeToAvoidBottomInset: true,
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: _bg)),
            const Positioned.fill(child: NasijBackgroundGlows()),
            if (scroll)
              SingleChildScrollView(
                padding: EdgeInsets.only(bottom: keyboard),
                child: canvas,
              )
            else
              canvas,
          ],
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
