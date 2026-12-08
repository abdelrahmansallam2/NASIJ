import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nasij/core/motion/nasij_motion.dart';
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

class RegistrationContactScreen extends StatefulWidget {
  const RegistrationContactScreen({
    super.key,
    required this.initialDraft,
    this.onBack,
    this.onSignIn,
    this.onContinue,
  });

  final RegistrationDraft initialDraft;
  final ValueChanged<RegistrationDraft>? onBack;
  final ValueChanged<RegistrationDraft>? onSignIn;
  final ValueChanged<RegistrationDraft>? onContinue;

  static const Key backKey = Key('registration-contact-back');
  static const Key changeRoleKey = Key('registration-contact-change-role');
  static const Key emailKey = Key('registration-contact-email');
  static const Key mobileKey = Key('registration-contact-mobile');
  static const Key callingCodeKey = Key('registration-contact-calling-code');
  static const Key continueKey = Key('registration-contact-continue');
  static const Key signInKey = Key('registration-contact-sign-in');
  static const Key rolePillKey = Key('registration-contact-role-pill');
  static const Key helperTextKey = Key('registration-contact-helper');
  static const Key specializationKey = Key(
    'registration-contact-specialization',
  );
  static const Key bioKey = Key('registration-contact-bio');
  static const Key experienceYearsKey = Key(
    'registration-contact-experience-years',
  );
  static const Key factoryNameKey = Key('registration-contact-factory-name');
  static const Key countryKey = Key('registration-contact-country');
  static const Key cityKey = Key('registration-contact-city');
  static const Key addressKey = Key('registration-contact-address');
  static const Key productionCapacityKey = Key(
    'registration-contact-production-capacity',
  );

  @override
  State<RegistrationContactScreen> createState() =>
      _RegistrationContactScreenState();
}

class _RegistrationContactScreenState extends State<RegistrationContactScreen> {
  static const double _dw = 390;
  static const double _dh = 844;
  static const Color _bg = Color(0xFFF7F5F0);
  static const Color _title = Color(0xFF202020);
  static const Color _desc = Color(0xFF555555);
  static const Color _green = Color(0xFF164B3F);
  static const Color _continueFg = Color(0xFFF7F5F0);

  static const List<_CallingCodeOption> _callingCodes = [
    _CallingCodeOption(code: '+20', country: 'EG', min: 10, max: 10),
    _CallingCodeOption(code: '+966', country: 'SA', min: 9, max: 9),
    _CallingCodeOption(code: '+971', country: 'AE', min: 9, max: 9),
    _CallingCodeOption(code: '+965', country: 'KW', min: 8, max: 8),
    _CallingCodeOption(code: '+974', country: 'QA', min: 8, max: 8),
    _CallingCodeOption(code: '+973', country: 'BH', min: 8, max: 8),
    _CallingCodeOption(code: '+968', country: 'OM', min: 8, max: 8),
    _CallingCodeOption(code: '+962', country: 'JO', min: 9, max: 9),
    _CallingCodeOption(code: '+1', country: 'US', min: 10, max: 10),
    _CallingCodeOption(code: '+44', country: 'GB', min: 10, max: 10),
  ];

  late RegistrationDraft _draft;
  late final TextEditingController _emailController;
  late final TextEditingController _mobileController;
  late final TextEditingController _specializationController;
  late final TextEditingController _bioController;
  late final TextEditingController _experienceYearsController;
  late final TextEditingController _factoryNameController;
  late final TextEditingController _countryController;
  late final TextEditingController _cityController;
  late final TextEditingController _addressController;
  late final TextEditingController _productionCapacityController;
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _mobileFocus = FocusNode();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _submitted = false;
  bool _changingRole = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialDraft;
    _emailController = TextEditingController(text: _draft.email);
    _mobileController = TextEditingController(text: _draft.mobileNumber);
    _specializationController = TextEditingController(
      text: _draft.specialization,
    );
    _bioController = TextEditingController(text: _draft.bio);
    _experienceYearsController = TextEditingController(
      text: _draft.experienceYears,
    );
    _factoryNameController = TextEditingController(text: _draft.factoryName);
    _countryController = TextEditingController(text: _draft.country);
    _cityController = TextEditingController(text: _draft.city);
    _addressController = TextEditingController(text: _draft.address);
    _productionCapacityController = TextEditingController(
      text: _draft.productionCapacityPerMonth,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _mobileController.dispose();
    _specializationController.dispose();
    _bioController.dispose();
    _experienceYearsController.dispose();
    _factoryNameController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _productionCapacityController.dispose();
    _emailFocus.dispose();
    _mobileFocus.dispose();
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

  _CallingCodeOption get _selectedCallingCode => _callingCodes.firstWhere(
    (c) => c.code == _draft.callingCode,
    orElse: () => _callingCodes.first,
  );

  void _syncDraftFromFields() {
    _draft = _draft.copyWith(
      email: _emailController.text,
      mobileNumber: _mobileController.text,
      specialization: _specializationController.text,
      bio: _bioController.text,
      experienceYears: _experienceYearsController.text,
      factoryName: _factoryNameController.text,
      country: _countryController.text,
      city: _cityController.text,
      address: _addressController.text,
      productionCapacityPerMonth: _productionCapacityController.text,
    );
  }

  void _syncRoleControllers() {
    _specializationController.text = _draft.specialization;
    _bioController.text = _draft.bio;
    _experienceYearsController.text = _draft.experienceYears;
    _factoryNameController.text = _draft.factoryName;
    _countryController.text = _draft.country;
    _cityController.text = _draft.city;
    _addressController.text = _draft.address;
    _productionCapacityController.text = _draft.productionCapacityPerMonth;
  }

  void _handleBack() {
    _syncDraftFromFields();
    final onBack = widget.onBack;
    if (onBack != null) {
      onBack(_draft);
      return;
    }
    Navigator.of(context).maybePop();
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
              key: const Key('registration-contact-edit-role'),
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
            // copyWith clears role-specific values on a role change, so the
            // text controllers must mirror that cleanup.
            _syncRoleControllers();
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

  Future<void> _selectCallingCode() async {
    _syncDraftFromFields();
    final l10n = AppLocalizations.of(context)!;
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _bg,
      sheetAnimationStyle: AnimationStyle(
        duration: NasijMotion.reduced(context)
            ? Duration.zero
            : NasijMotion.sheetEntrance,
        reverseDuration: NasijMotion.reduced(context)
            ? Duration.zero
            : NasijMotion.sheetExit,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: RegistrationFieldStyle.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.selectCallingCode,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _title,
                  ),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final option in _callingCodes)
                      ListTile(
                        key: Key('calling-code-${option.country}'),
                        title: Text(
                          '${option.country} ${option.code}',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            color: _title,
                          ),
                        ),
                        trailing: option.code == _draft.callingCode
                            ? const Icon(Icons.check, color: _green)
                            : null,
                        onTap: () => Navigator.of(ctx).pop(option.code),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
    if (!mounted || selected == null) return;
    setState(() => _draft = _draft.copyWith(callingCode: selected));
  }

  String? _validateEmail(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    return AuthValidators.email(value, l10n);
  }

  void _openSignIn() {
    _syncDraftFromFields();
    widget.onSignIn?.call(_draft);
  }

  String? _validateMobile(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    final raw = (value ?? '').replaceAll(RegExp(r'[\s\-()]'), '');
    if (raw.isEmpty) return l10n.mobileRequired;
    if (!RegExp(r'^\d+$').hasMatch(raw)) return l10n.mobileInvalid;
    final opt = _selectedCallingCode;
    if (raw.length < opt.min || raw.length > opt.max) return l10n.mobileInvalid;
    return null;
  }

  String? _validateSpecialization(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    return AuthValidators.requiredText(
      value,
      requiredMessage: l10n.specializationRequired,
      tooLongMessage: l10n.specializationTooLong,
      maxLength: AuthValidators.specializationMaxLength,
    );
  }

  String? _validateBio(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    return AuthValidators.optionalText(
      value,
      tooLongMessage: l10n.bioTooLong,
      maxLength: AuthValidators.bioMaxLength,
    );
  }

  String? _validateExperience(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    return AuthValidators.wholeNumber(
      value,
      requiredMessage: l10n.experienceYearsRequired,
      invalidMessage: l10n.experienceYearsInvalid,
    );
  }

  String? _validateFactoryName(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    return AuthValidators.requiredText(
      value,
      requiredMessage: l10n.factoryNameRequired,
      tooLongMessage: l10n.factoryNameTooLong,
      maxLength: AuthValidators.factoryNameMaxLength,
    );
  }

  String? _validateCountry(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    return AuthValidators.requiredText(
      value,
      requiredMessage: l10n.countryRequired,
      tooLongMessage: l10n.countryTooLong,
      maxLength: AuthValidators.countryMaxLength,
    );
  }

  String? _validateCity(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    return AuthValidators.requiredText(
      value,
      requiredMessage: l10n.cityRequired,
      tooLongMessage: l10n.cityTooLong,
      maxLength: AuthValidators.cityMaxLength,
    );
  }

  String? _validateAddress(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    return AuthValidators.optionalText(
      value,
      tooLongMessage: l10n.addressTooLong,
      maxLength: AuthValidators.addressMaxLength,
    );
  }

  String? _validateProductionCapacity(String? value, AppLocalizations l10n) {
    if (!_submitted) return null;
    return AuthValidators.wholeNumber(
      value,
      requiredMessage: l10n.productionCapacityRequired,
      invalidMessage: l10n.productionCapacityInvalid,
    );
  }

  void _submit() {
    setState(() => _submitted = true);
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    final next = _draft.copyWith(
      email: _emailController.text.trim(),
      mobileNumber: _mobileController.text.trim(),
      specialization: _specializationController.text.trim(),
      bio: _bioController.text.trim(),
      experienceYears: _experienceYearsController.text.trim(),
      factoryName: _factoryNameController.text.trim(),
      country: _countryController.text.trim(),
      city: _cityController.text.trim(),
      address: _addressController.text.trim(),
      productionCapacityPerMonth: _productionCapacityController.text.trim(),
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
    final roleLabel = _roleLabel(l10n, _draft.role);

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

    Widget sectionTitle(String text) => Text(
      text,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 16 * s,
        fontWeight: FontWeight.w600,
        height: 22 / 16,
        color: _green,
      ),
    );

    Widget roleTextField({
      required Key key,
      required TextEditingController controller,
      required String label,
      required String hint,
      required String? Function(String?) validator,
      TextInputType? keyboardType,
      List<TextInputFormatter>? inputFormatters,
      int maxLines = 1,
      TextInputAction textInputAction = TextInputAction.next,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldLabel(label),
          SizedBox(height: 8 * s),
          SizedBox(
            width: 342 * s,
            child: TextFormField(
              key: key,
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              maxLines: maxLines,
              textInputAction: textInputAction,
              cursorColor: RegistrationFieldStyle.labelGreen,
              style: RegistrationFieldStyle.textStyle(s: s, fill: _bg),
              decoration: decoration(hint),
              validator: validator,
            ),
          ),
          SizedBox(height: 24 * s),
        ],
      );
    }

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
                    key: RegistrationContactScreen.backKey,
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
          pos(140, 124, 110, 4, _progress(true, s, animateOnFirstFrame: true)),
          pos(256, 124, 110, 4, _progress(false, s)),
          pos(
            24,
            144,
            342,
            20,
            Text(
              l10n.registrationStep2Of3,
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
            key: RegistrationContactScreen.rolePillKey,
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
              key: RegistrationContactScreen.changeRoleKey,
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
            68,
            Text(
              '${l10n.addYourContactDetailsTitleLine1}\n${l10n.addYourContactDetailsTitleLine2}',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 28 * s,
                fontWeight: FontWeight.w600,
                height: 34 / 28,
                color: _title,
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
                            fieldLabel(l10n.emailAddress),
                            SizedBox(height: 8 * s),
                            SizedBox(
                              width: 342 * s,
                              child: TextFormField(
                                key: RegistrationContactScreen.emailKey,
                                controller: _emailController,
                                focusNode: _emailFocus,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                textInputAction: TextInputAction.next,
                                cursorColor: RegistrationFieldStyle.labelGreen,
                                style: RegistrationFieldStyle.textStyle(
                                  s: s,
                                  fill: _bg,
                                ),
                                decoration: decoration(l10n.enterEmailAddress),
                                onFieldSubmitted: (_) =>
                                    _mobileFocus.requestFocus(),
                                validator: (v) => _validateEmail(v, l10n),
                              ),
                            ),
                            SizedBox(height: 24 * s),
                            fieldLabel(l10n.mobileNumber),
                            SizedBox(height: 8 * s),
                            SizedBox(
                              width: 342 * s,
                              child: TextFormField(
                                key: RegistrationContactScreen.mobileKey,
                                controller: _mobileController,
                                focusNode: _mobileFocus,
                                keyboardType: TextInputType.phone,
                                autofillHints: const [
                                  AutofillHints.telephoneNumberNational,
                                ],
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _submit(),
                                cursorColor: RegistrationFieldStyle.labelGreen,
                                style: RegistrationFieldStyle.textStyle(
                                  s: s,
                                  fill: _bg,
                                ),
                                validator: (v) => _validateMobile(v, l10n),
                                decoration: decoration(l10n.enterMobileNumber).copyWith(
                                  prefixIcon: SizedBox(
                                    width: 96 * s,
                                    child: InkWell(
                                      key: RegistrationContactScreen
                                          .callingCodeKey,
                                      onTap: _selectCallingCode,
                                      borderRadius: BorderRadius.horizontal(
                                        left: Radius.circular(12 * s),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            _draft.callingCode,
                                            style: TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 16 * s,
                                              fontWeight: FontWeight.w500,
                                              color:
                                                  RegistrationFieldStyle.foregroundFor(
                                                    _bg,
                                                  ),
                                            ),
                                          ),
                                          SizedBox(width: 4 * s),
                                          Icon(
                                            Icons.keyboard_arrow_down,
                                            size: 20 * s,
                                            color:
                                                RegistrationFieldStyle.foregroundFor(
                                                  _bg,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  prefixIconConstraints: BoxConstraints(
                                    minWidth: 96 * s,
                                    minHeight: 56 * s,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 16 * s),
                            Text(
                              '${l10n.verificationCodeSentByEmailLine1}\n${l10n.verificationCodeSentByEmailLine2}',
                              key: RegistrationContactScreen.helperTextKey,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14 * s,
                                fontWeight: FontWeight.w400,
                                height: 20 / 14,
                                color: _desc,
                              ),
                            ),
                            SizedBox(height: 24 * s),
                            if (_draft.isDesigner) ...[
                              sectionTitle(l10n.designerDetailsSection),
                              SizedBox(height: 12 * s),
                              roleTextField(
                                key:
                                    RegistrationContactScreen.specializationKey,
                                controller: _specializationController,
                                label: l10n.specializationLabel,
                                hint: l10n.enterSpecialization,
                                validator: (v) =>
                                    _validateSpecialization(v, l10n),
                              ),
                              roleTextField(
                                key: RegistrationContactScreen
                                    .experienceYearsKey,
                                controller: _experienceYearsController,
                                label: l10n.experienceYearsLabel,
                                hint: l10n.enterExperienceYears,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                validator: (v) => _validateExperience(v, l10n),
                              ),
                              roleTextField(
                                key: RegistrationContactScreen.bioKey,
                                controller: _bioController,
                                label: l10n.bioLabel,
                                hint: l10n.enterBio,
                                maxLines: 3,
                                textInputAction: TextInputAction.newline,
                                validator: (v) => _validateBio(v, l10n),
                              ),
                            ],
                            if (_draft.isFactoryTailor) ...[
                              sectionTitle(l10n.factoryDetailsSection),
                              SizedBox(height: 12 * s),
                              roleTextField(
                                key: RegistrationContactScreen.factoryNameKey,
                                controller: _factoryNameController,
                                label: l10n.factoryNameLabel,
                                hint: l10n.enterFactoryName,
                                validator: (v) => _validateFactoryName(v, l10n),
                              ),
                              roleTextField(
                                key: RegistrationContactScreen.countryKey,
                                controller: _countryController,
                                label: l10n.countryLabel,
                                hint: l10n.enterCountry,
                                validator: (v) => _validateCountry(v, l10n),
                              ),
                              roleTextField(
                                key: RegistrationContactScreen.cityKey,
                                controller: _cityController,
                                label: l10n.cityLabel,
                                hint: l10n.enterCity,
                                validator: (v) => _validateCity(v, l10n),
                              ),
                              roleTextField(
                                key: RegistrationContactScreen
                                    .productionCapacityKey,
                                controller: _productionCapacityController,
                                label: l10n.productionCapacityLabel,
                                hint: l10n.enterProductionCapacity,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                validator: (v) =>
                                    _validateProductionCapacity(v, l10n),
                              ),
                              roleTextField(
                                key: RegistrationContactScreen.addressKey,
                                controller: _addressController,
                                label: l10n.addressLabel,
                                hint: l10n.enterAddress,
                                maxLines: 3,
                                textInputAction: TextInputAction.newline,
                                validator: (v) => _validateAddress(v, l10n),
                              ),
                            ],
                            const Spacer(),
                            SizedBox(
                              width: 342 * s,
                              height: 56 * s,
                              child: NasijPressScale(
                                child: FilledButton(
                                  key: RegistrationContactScreen.continueKey,
                                  onPressed: _submit,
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
                                  child: Text(l10n.continueAction),
                                ),
                              ),
                            ),
                            SizedBox(height: 8 * s),
                            SizedBox(
                              width: 342 * s,
                              height: 48 * s,
                              child: TextButton(
                                key: RegistrationContactScreen.signInKey,
                                onPressed: widget.onSignIn == null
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

class _CallingCodeOption {
  const _CallingCodeOption({
    required this.code,
    required this.country,
    required this.min,
    required this.max,
  });
  final String code;
  final String country;
  final int min;
  final int max;
}
