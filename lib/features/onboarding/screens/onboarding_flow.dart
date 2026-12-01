import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:nasij/features/auth/password_recovery/screens/forgot_password_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/new_password_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/password_updated_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/recovery_verify_code_screen.dart';
import 'package:nasij/features/auth/registration/models/choose_role_option.dart';
import 'package:nasij/features/auth/registration/models/registration_draft.dart';
import 'package:nasij/features/auth/registration/screens/account_ready_screen.dart';
import 'package:nasij/features/auth/registration/screens/choose_role_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_contact_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_name_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_password_screen.dart';
import 'package:nasij/features/auth/registration/screens/verify_email_screen.dart';
import 'package:nasij/features/auth/sign_in/screens/sign_in_screen.dart';
import 'package:nasij/features/onboarding/screens/create_screen.dart';
import 'package:nasij/features/onboarding/screens/preview_screen.dart';
import 'package:nasij/features/onboarding/screens/splash_screen.dart';
import 'package:nasij/features/onboarding/screens/together_screen.dart';
import 'package:nasij/features/onboarding/screens/welcome_screen.dart';

typedef PasswordUpdateRequest = Future<bool> Function(String password);

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    this.splashCodecLoader,
    this.passwordUpdateRequest,
  });

  final Future<ui.Codec> Function(Uint8List bytes)? splashCodecLoader;
  final PasswordUpdateRequest? passwordUpdateRequest;

  @visibleForTesting
  static const Key createKey = Key('onboarding-create');
  @visibleForTesting
  static const Key previewKey = Key('onboarding-preview');
  @visibleForTesting
  static const Key togetherKey = Key('onboarding-together');
  @visibleForTesting
  static const Key welcomeKey = Key('onboarding-welcome');
  @visibleForTesting
  static const Key chooseRoleKey = Key('onboarding-choose-role');
  @visibleForTesting
  static const Key registrationNameKey = Key('onboarding-registration-name');
  @visibleForTesting
  static const Key registrationContactKey = Key(
    'onboarding-registration-contact',
  );
  @visibleForTesting
  static const Key registrationPasswordKey = Key(
    'onboarding-registration-password',
  );
  @visibleForTesting
  static const Key registrationVerifyEmailKey = Key(
    'onboarding-registration-verify-email',
  );
  @visibleForTesting
  static const Key registrationAccountReadyKey = Key(
    'onboarding-registration-account-ready',
  );
  @visibleForTesting
  static const Key signInKey = Key('onboarding-sign-in');

  static const String welcomeRouteName = 'onboarding/welcome';
  static const String signInRouteName = 'auth/sign-in';
  static const String forgotPasswordRouteName = 'auth/forgot-password';
  static const String recoveryVerifyCodeRouteName = 'auth/recovery-verify-code';
  static const String newPasswordRouteName = 'auth/new-password';
  static const String passwordUpdatedRouteName = 'auth/password-updated';

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  bool _showCreate = false;
  bool _navigating = false;
  bool _openingNewPassword = false;
  bool _openingPasswordUpdated = false;
  RegistrationDraft _registrationDraft = const RegistrationDraft(
    role: ChooseRoleOption.customer,
  );
  bool _signInOpenedFromRegistration = false;

  void _handleSplashFinished() {
    if (!mounted || _showCreate) return;
    setState(() => _showCreate = true);
  }

  void _pushOnce(Widget page, {String? routeName}) {
    if (_navigating) return;
    _navigating = true;
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        settings: RouteSettings(name: routeName),
        builder: (_) => page,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _navigating = false;
    });
  }

  void _openSignIn({RegistrationDraft? draft}) {
    if (draft != null) _registrationDraft = draft;
    _signInOpenedFromRegistration = draft != null;
    _pushOnce(
      SignInScreen(
        key: OnboardingFlow.signInKey,
        onSignIn: null, // TODO(api): Connect the real sign-in request.
        onForgotPassword: _openForgotPassword,
        onCreateAccount: _openChooseRoleFromSignIn,
      ),
      routeName: OnboardingFlow.signInRouteName,
    );
  }

  void _openForgotPassword(String email) {
    _pushOnce(
      ForgotPasswordScreen(
        initialEmail: email,
        onBack: () => Navigator.of(context).pop(),
        onSendCode: _openRecoveryVerifyCode,
      ),
      routeName: OnboardingFlow.forgotPasswordRouteName,
    );
  }

  Future<void> _openRecoveryVerifyCode(String email) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        settings: const RouteSettings(
          name: OnboardingFlow.recoveryVerifyCodeRouteName,
        ),
        builder: (_) => RecoveryVerifyCodeScreen(
          initialEmail: email,
          onBack: () => Navigator.of(context).pop(),
          onEditEmail: () => Navigator.of(context).pop(),
          onBackToSignIn: _backToSignInFromRecovery,
          onVerified: _openNewPassword,
        ),
      ),
    );
  }

  Future<void> _openNewPassword(String _) async {
    if (_openingNewPassword) return;
    _openingNewPassword = true;
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          settings: const RouteSettings(
            name: OnboardingFlow.newPasswordRouteName,
          ),
          builder: (_) => NewPasswordScreen(
            onBack: () => Navigator.of(context).pop(),
            onUpdatePassword: _openPasswordUpdated,
          ),
        ),
      );
    } finally {
      _openingNewPassword = false;
    }
  }

  Future<void> _openPasswordUpdated(String password) async {
    if (_openingPasswordUpdated) return;
    _openingPasswordUpdated = true;
    try {
      final request = widget.passwordUpdateRequest;
      if (request != null) {
        final success = await request(password);
        if (!success) throw StateError('Password update rejected');
      }
      if (!mounted) return;
      await Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute(
          settings: const RouteSettings(
            name: OnboardingFlow.passwordUpdatedRouteName,
          ),
          builder: (_) =>
              PasswordUpdatedScreen(onBackToSignIn: _backToSignInFromRecovery),
        ),
        _keepsSignInRoute,
      );
    } finally {
      _openingPasswordUpdated = false;
    }
  }

  bool _keepsSignInRoute(Route<dynamic> route) {
    return route.settings.name == OnboardingFlow.signInRouteName ||
        route.isFirst;
  }

  void _backToSignInFromRecovery() {
    Navigator.of(context).popUntil(_keepsSignInRoute);
  }

  void _openChooseRoleFromSignIn() {
    final navigator = Navigator.of(context);
    if (_signInOpenedFromRegistration) {
      navigator.popUntil(
        (route) =>
            route.isFirst ||
            route.settings.name == OnboardingFlow.welcomeRouteName,
      );
    } else {
      navigator.pop();
    }
    _openChooseRole();
  }

  void _openChooseRole() {
    _signInOpenedFromRegistration = false;
    _pushOnce(
      ChooseRoleScreen(
        key: OnboardingFlow.chooseRoleKey,
        initialSelection: _registrationDraft.role,
        onContinue: (role) {
          _registrationDraft = _registrationDraft.copyWith(role: role);
          Navigator.of(context).pushReplacement<void, void>(
            MaterialPageRoute(
              builder: (_) => RegistrationNameScreen(
                key: OnboardingFlow.registrationNameKey,
                initialDraft: _registrationDraft,
                onBack: () => Navigator.of(context).pop(),
                onContinue: _openContact,
                onSignIn: (draft) => _openSignIn(draft: draft),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openContact(RegistrationDraft draft) {
    _registrationDraft = _registrationDraft.copyWith(
      role: draft.role,
      firstName: draft.firstName,
      lastName: draft.lastName,
    );
    _pushOnce(
      RegistrationContactScreen(
        key: OnboardingFlow.registrationContactKey,
        initialDraft: _registrationDraft,
        onBack: (contactDraft) {
          _registrationDraft = contactDraft;
          Navigator.of(context).pop();
        },
        onContinue: _openPassword,
        onSignIn: (draft) => _openSignIn(draft: draft),
      ),
    );
  }

  void _openPassword(RegistrationDraft draft) {
    _registrationDraft = draft;
    _pushOnce(
      RegistrationPasswordScreen(
        key: OnboardingFlow.registrationPasswordKey,
        initialDraft: _registrationDraft,
        onBack: (passwordDraft) {
          _registrationDraft = passwordDraft;
          Navigator.of(context).pop();
        },
        onContinue: _openVerifyEmail,
        onSignIn: (draft) => _openSignIn(draft: draft),
      ),
    );
  }

  void _openVerifyEmail(RegistrationDraft draft) {
    _registrationDraft = draft;
    _pushOnce(
      VerifyEmailScreen(
        key: OnboardingFlow.registrationVerifyEmailKey,
        initialDraft: _registrationDraft,
        onBack: (verifyDraft) {
          _registrationDraft = verifyDraft;
          Navigator.of(context).pop();
        },
        onEditEmail: (verifyDraft) {
          _registrationDraft = verifyDraft;
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        },
        onVerified: (_) => _openAccountReady(_registrationDraft),
      ),
    );
  }

  void _openAccountReady(RegistrationDraft draft) {
    _registrationDraft = draft;
    _pushOnce(
      AccountReadyScreen(
        key: OnboardingFlow.registrationAccountReadyKey,
        onContinue: _openSignInAfterRegistration,
      ),
    );
  }

  void _openSignInAfterRegistration() {
    if (_navigating) return;
    _navigating = true;
    _registrationDraft = const RegistrationDraft(
      role: ChooseRoleOption.customer,
    );
    _signInOpenedFromRegistration = false;
    // TODO(home-auth): Revisit this temporary Sign in destination once Home
    // and real authentication are available.
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute(
        settings: const RouteSettings(name: OnboardingFlow.signInRouteName),
        builder: (_) => SignInScreen(
          key: OnboardingFlow.signInKey,
          onSignIn: null, // TODO(api): Connect the real sign-in request.
          onForgotPassword: _openForgotPassword,
          onCreateAccount: _openFreshRegistrationFromSignIn,
        ),
      ),
      (route) => route.isFirst,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _navigating = false;
    });
  }

  void _openFreshRegistrationFromSignIn() {
    if (_navigating) return;
    _registrationDraft = const RegistrationDraft(
      role: ChooseRoleOption.customer,
    );
    _openChooseRole();
  }

  void _openWelcome() {
    _pushOnce(
      WelcomeScreen(
        key: OnboardingFlow.welcomeKey,
        onCreateAccount: _openChooseRole,
        onSignIn: () => _openSignIn(),
      ),
      routeName: OnboardingFlow.welcomeRouteName,
    );
  }

  void _openPreview() {
    _pushOnce(
      PreviewScreen(
        key: OnboardingFlow.previewKey,
        onContinue: _openTogether,
        onSkip: _openWelcome,
        onSignIn: () => _openSignIn(),
      ),
    );
  }

  void _openTogether() {
    _pushOnce(
      TogetherScreen(
        key: OnboardingFlow.togetherKey,
        onContinue: _openWelcome,
        onSkip: _openWelcome,
        onSignIn: () => _openSignIn(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showCreate) {
      return CreateScreen(
        key: OnboardingFlow.createKey,
        onContinue: _openPreview,
        onSkip: _openWelcome,
        onSignIn: () => _openSignIn(),
      );
    }
    return SplashScreen(
      onFinished: _handleSplashFinished,
      codecLoader: widget.splashCodecLoader,
    );
  }
}
