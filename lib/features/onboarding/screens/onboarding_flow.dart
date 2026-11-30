import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:nasij/features/auth/registration/models/choose_role_option.dart';
import 'package:nasij/features/auth/registration/models/registration_draft.dart';
import 'package:nasij/features/auth/registration/screens/account_ready_screen.dart';
import 'package:nasij/features/auth/registration/screens/choose_role_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_contact_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_name_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_password_screen.dart';
import 'package:nasij/features/auth/registration/screens/verify_email_screen.dart';
import 'package:nasij/features/onboarding/screens/create_screen.dart';
import 'package:nasij/features/onboarding/screens/preview_screen.dart';
import 'package:nasij/features/onboarding/screens/splash_screen.dart';
import 'package:nasij/features/onboarding/screens/together_screen.dart';
import 'package:nasij/features/onboarding/screens/welcome_screen.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key, this.splashCodecLoader});

  final Future<ui.Codec> Function(Uint8List bytes)? splashCodecLoader;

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

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  bool _showCreate = false;
  bool _navigating = false;
  RegistrationDraft _registrationDraft = const RegistrationDraft(
    role: ChooseRoleOption.customer,
  );

  void _handleSplashFinished() {
    if (!mounted || _showCreate) return;
    setState(() => _showCreate = true);
  }

  void _pushOnce(Widget page) {
    if (_navigating) return;
    _navigating = true;
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => page));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _navigating = false;
    });
  }

  void _openChooseRole() {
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
                onSignIn:
                    null, // Missing exact route: sign-in screen/route not present.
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
        onSignIn:
            null, // Missing exact route: sign-in screen/route not present.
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
        onSignIn: null,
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
      AccountReadyScreen(key: OnboardingFlow.registrationAccountReadyKey),
    );
  }

  void _openWelcome() {
    _pushOnce(
      WelcomeScreen(
        key: OnboardingFlow.welcomeKey,
        onCreateAccount: _openChooseRole,
        // onSignIn: no approved sign-in route/screen in lib
      ),
    );
  }

  void _openPreview() {
    _pushOnce(
      PreviewScreen(
        key: OnboardingFlow.previewKey,
        onContinue: _openTogether,
        onSkip: _openWelcome,
        onSignIn: null, // no approved sign-in destination
      ),
    );
  }

  void _openTogether() {
    _pushOnce(
      TogetherScreen(
        key: OnboardingFlow.togetherKey,
        onContinue: _openWelcome,
        onSkip: _openWelcome,
        onSignIn: null, // no approved sign-in destination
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
        onSignIn: null, // no approved sign-in destination
      );
    }
    return SplashScreen(
      onFinished: _handleSplashFinished,
      codecLoader: widget.splashCodecLoader,
    );
  }
}
