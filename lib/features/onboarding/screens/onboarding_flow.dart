import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:nasij/features/auth/password_recovery/screens/forgot_password_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/new_password_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/password_updated_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/recovery_verify_code_screen.dart';
import 'package:nasij/features/auth/password_recovery/services/reset_password_api_client.dart';
import 'package:nasij/features/auth/profile/current_user_store.dart';
import 'package:nasij/features/auth/registration/models/choose_role_option.dart';
import 'package:nasij/features/auth/registration/models/registration_draft.dart';
import 'package:nasij/features/auth/registration/screens/account_ready_screen.dart';
import 'package:nasij/features/auth/registration/screens/choose_role_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_contact_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_name_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_password_screen.dart';
import 'package:nasij/features/auth/registration/services/registration_api_client.dart';
import 'package:nasij/features/auth/registration/services/verify_email_api_client.dart';
import 'package:nasij/features/auth/registration/screens/verify_email_screen.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/auth/sign_in/screens/sign_in_screen.dart';
import 'package:nasij/features/auth/sign_in/services/login_api_client.dart';
import 'package:nasij/features/customer_home/customer_home_screen.dart';
import 'package:nasij/core/motion/nasij_motion.dart';
import 'package:nasij/core/motion/nasij_page_transitions.dart';
import 'package:nasij/features/dashboard/dashboard_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';
import 'package:nasij/features/onboarding/screens/create_screen.dart';
import 'package:nasij/features/onboarding/screens/preview_screen.dart';
import 'package:nasij/features/onboarding/screens/splash_screen.dart';
import 'package:nasij/features/onboarding/screens/together_screen.dart';
import 'package:nasij/features/onboarding/screens/welcome_screen.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    this.splashCodecLoader,
    required this.registrationApiClient,
    required this.loginApiClient,
    required this.authSessionStore,
    required this.verifyEmailApiClient,
    required this.resetPasswordApiClient,
    required this.requestRecoveryCode,
    required this.currentUserStore,
  });

  final Future<ui.Codec> Function(Uint8List bytes)? splashCodecLoader;
  final RegistrationApiClient registrationApiClient;
  final LoginApiClient loginApiClient;
  final AuthSessionStore authSessionStore;
  final VerifyEmailApiClient verifyEmailApiClient;
  final ResetPasswordApiClient resetPasswordApiClient;
  final Future<void> Function(String) requestRecoveryCode;
  final CurrentUserStore currentUserStore;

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
  @visibleForTesting
  static const Key dashboardKey = Key('onboarding-dashboard');

  static const String welcomeRouteName = 'onboarding/welcome';
  static const String signInRouteName = 'auth/sign-in';
  static const String registrationNameRouteName = 'auth/registration/name';
  static const String registrationContactRouteName =
      'auth/registration/contact';
  static const String registrationPasswordRouteName =
      'auth/registration/password';
  static const String registrationVerifyEmailRouteName =
      'auth/registration/verify-email';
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
  bool _registering = false;
  bool _verifyingRecovery = false;
  String? _recoveryEmail;
  String _recoveryCode = '';
  String? _recoveryTicket;
  String? _recoveryTicketEmail;
  DateTime? _recoveryTicketExpiresAtUtc;
  int _recoveryAttemptGeneration = 0;
  RegistrationDraft _registrationDraft = const RegistrationDraft(
    role: ChooseRoleOption.customer,
  );
  bool _signInOpenedFromRegistration = false;
  late bool _sessionWasActive;

  @override
  void initState() {
    super.initState();
    _sessionWasActive = widget.authSessionStore.currentSession != null;
    widget.authSessionStore.addListener(_handleAuthSessionChanged);
  }

  @override
  void dispose() {
    widget.authSessionStore.removeListener(_handleAuthSessionChanged);
    _clearRecoveryState();
    super.dispose();
  }

  void _handleAuthSessionChanged() {
    if (!mounted) return;
    if (widget.authSessionStore.currentSession != null) {
      _sessionWasActive = true;
      return;
    }
    if (!_sessionWasActive) return;
    _sessionWasActive = false;
    _clearRecoveryState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.authSessionStore.currentSession == null) {
        _navigateToSignInAfterSessionLoss();
      }
    });
  }

  void _handleSplashFinished() {
    if (!mounted || _showCreate) return;
    setState(() => _showCreate = true);
  }

  void _pushOnce(Widget page, {String? routeName}) {
    if (_navigating) return;
    _navigating = true;
    Navigator.of(context).push<void>(
      NasijPageRoute<void>(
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
    _pushSignInRoute();
  }

  Route<void> _createSignInRoute({VoidCallback? onCreateAccount}) {
    late final ModalRoute<void> route;
    route = NasijPageRoute<void>(
      settings: const RouteSettings(name: OnboardingFlow.signInRouteName),
      builder: (_) => SignInScreen(
        key: OnboardingFlow.signInKey,
        onSignIn: (email, password, isRequestCurrent) =>
            _submitLogin(email, password, route, isRequestCurrent),
        onForgotPassword: _openForgotPassword,
        onCreateAccount: onCreateAccount ?? _openChooseRoleFromSignIn,
        onResendVerification: (email) =>
            widget.verifyEmailApiClient.resend(email: email),
        onVerificationRequired: _openVerificationFromSignIn,
      ),
    );
    return route;
  }

  void _pushSignInRoute() {
    if (_navigating) return;
    _navigating = true;
    Navigator.of(context).push<void>(_createSignInRoute());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _navigating = false;
    });
  }

  Future<void> _submitLogin(
    String email,
    String password,
    Route<void> signInRoute,
    bool Function() isRequestCurrent,
  ) async {
    final session = await widget.loginApiClient.login(email, password);
    if (!mounted || !signInRoute.isCurrent || !isRequestCurrent()) return;
    widget.authSessionStore.establish(session);
    _openDashboard();
  }

  void _openForgotPassword(String email) {
    _clearRecoveryState();
    _pushOnce(
      Builder(
        builder: (pageContext) => ForgotPasswordScreen(
          initialEmail: email,
          onBack: _abandonRecoveryFromForgotPassword,
          onSendCode: (address, isRequestCurrent) async {
            _beginRecoveryAttempt(address);
            if (await _requestCodeForRoute(
              address,
              ModalRoute.of(pageContext)!,
              isRequestCurrent,
            )) {
              // Do not keep the Forgot Password submit lock for the lifetime
              // of the Frame 14 route.
              _openRecoveryVerifyCode(address);
            }
          },
        ),
      ),
      routeName: OnboardingFlow.forgotPasswordRouteName,
    );
  }

  Future<bool> _requestCodeForRoute(
    String email,
    ModalRoute<dynamic> route, [
    bool Function()? isRequestCurrent,
  ]) async {
    try {
      await widget.requestRecoveryCode(email);
      return mounted && route.isCurrent && (isRequestCurrent?.call() ?? true);
    } catch (_) {
      if (mounted && route.isCurrent && (isRequestCurrent?.call() ?? true)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.recoveryCodeRequestFailed,
              ),
            ),
          );
      }
      return false;
    }
  }

  Future<void> _openRecoveryVerifyCode(String email) async {
    _recoveryEmail = email;
    _recoveryCode = '';
    late final ModalRoute<void> route;
    route = NasijPageRoute<void>(
      settings: const RouteSettings(
        name: OnboardingFlow.recoveryVerifyCodeRouteName,
      ),
      builder: (_) => RecoveryVerifyCodeScreen(
        onResendRequest: () => _resendRecoveryCode(email, route),
        initialEmail: email,
        onBack: _backFromRecoveryCode,
        onEditEmail: _backFromRecoveryCode,
        onBackToSignIn: _backToSignInFromRecovery,
        onCodeChanged: _handleRecoveryCodeChanged,
        onCodeSubmitted: (code) => _verifyRecoveryCode(email, code, route),
      ),
    );
    await Navigator.of(context).push<void>(route);
  }

  Future<bool> _resendRecoveryCode(
    String email,
    ModalRoute<dynamic> verifyRoute,
  ) async {
    _beginRecoveryAttempt(email);
    final generation = _recoveryAttemptGeneration;
    return _requestCodeForRoute(
      email,
      verifyRoute,
      () =>
          mounted &&
          verifyRoute.isCurrent &&
          _recoveryEmail == email &&
          generation == _recoveryAttemptGeneration,
    );
  }

  void _beginRecoveryAttempt(String email) {
    _recoveryAttemptGeneration++;
    _recoveryEmail = email.trim();
    _recoveryCode = '';
    _clearRecoveryTicket();
  }

  void _handleRecoveryCodeChanged(String code) {
    if (_recoveryCode == code) return;
    _recoveryAttemptGeneration++;
    _recoveryCode = code;
    _clearRecoveryTicket();
  }

  Future<void> _verifyRecoveryCode(
    String email,
    String code,
    Route<dynamic> verifyRoute,
  ) async {
    if (_verifyingRecovery ||
        !mounted ||
        !verifyRoute.isCurrent ||
        _recoveryEmail != email ||
        _recoveryCode != code) {
      return;
    }
    final generation = _recoveryAttemptGeneration;
    _verifyingRecovery = true;
    try {
      final verified = await widget.resetPasswordApiClient.verifyRecoveryCode(
        email: email,
        code: code,
      );
      if (!mounted ||
          !verifyRoute.isCurrent ||
          generation != _recoveryAttemptGeneration ||
          _recoveryEmail != email ||
          _recoveryCode != code) {
        return;
      }
      _recoveryTicket = verified.ticket;
      _recoveryTicketEmail = email;
      _recoveryTicketExpiresAtUtc = verified.expiresAtUtc.toUtc();
      await _openNewPassword(email, verified, verifyRoute, generation);
    } on ResetPasswordApiException catch (error) {
      if (mounted &&
          verifyRoute.isCurrent &&
          generation == _recoveryAttemptGeneration) {
        _showRecoveryVerificationError(error);
      }
    } catch (_) {
      if (mounted &&
          verifyRoute.isCurrent &&
          generation == _recoveryAttemptGeneration) {
        _showRecoveryVerificationError(
          const ResetPasswordApiException(ResetPasswordFailureKind.unexpected),
        );
      }
    } finally {
      _verifyingRecovery = false;
    }
  }

  Future<void> _openNewPassword(
    String email,
    RecoveryResetTicket verified,
    Route<dynamic> verifyRoute,
    int generation,
  ) async {
    if (_openingNewPassword) return;
    if (!verifyRoute.isCurrent ||
        generation != _recoveryAttemptGeneration ||
        _recoveryTicket != verified.ticket ||
        widget.resetPasswordApiClient.isTicketExpired(verified)) {
      _clearRecoveryTicket();
      return;
    }
    _openingNewPassword = true;
    try {
      late final Route<void> route;
      route = NasijPageRoute<void>(
        settings: const RouteSettings(
          name: OnboardingFlow.newPasswordRouteName,
        ),
        builder: (_) => NewPasswordScreen(
          onBack: () => _backFromNewPassword(route, generation),
          onUpdatePassword: (password, confirmation, isRequestCurrent) =>
              _submitPasswordReset(
                email,
                verified,
                password,
                confirmation,
                route,
                generation,
                isRequestCurrent,
              ),
        ),
      );
      await Navigator.of(context).push<void>(route);
    } finally {
      _openingNewPassword = false;
    }
  }

  Future<void> _submitPasswordReset(
    String email,
    RecoveryResetTicket ticket,
    String password,
    String confirmation,
    Route<void> passwordRoute,
    int generation,
    bool Function() isRequestCurrent,
  ) async {
    try {
      if (_recoveryEmail != email ||
          _recoveryTicketEmail != email ||
          _recoveryTicket != ticket.ticket ||
          _recoveryTicketExpiresAtUtc != ticket.expiresAtUtc ||
          generation != _recoveryAttemptGeneration) {
        throw const ResetPasswordApiException(
          ResetPasswordFailureKind.unexpected,
        );
      }
      if (widget.resetPasswordApiClient.isTicketExpired(ticket)) {
        _returnToRecoveryCode(passwordRoute, generation);
        return;
      }
      await widget.resetPasswordApiClient.resetPassword(
        email: email,
        ticket: ticket.ticket,
        newPassword: password,
        confirmPassword: confirmation,
      );
      if (!mounted ||
          !passwordRoute.isCurrent ||
          !isRequestCurrent() ||
          generation != _recoveryAttemptGeneration) {
        return;
      }
      _clearRecoveryState();
      if (!mounted) return;
      await Navigator.of(context).pushAndRemoveUntil<void>(
        NasijPageRoute<void>(
          settings: const RouteSettings(
            name: OnboardingFlow.passwordUpdatedRouteName,
          ),
          builder: (_) =>
              PasswordUpdatedScreen(onBackToSignIn: _backToSignInFromRecovery),
        ),
        _keepsSignInRoute,
      );
    } on ResetPasswordApiException catch (error) {
      if (!mounted ||
          !passwordRoute.isCurrent ||
          !isRequestCurrent() ||
          generation != _recoveryAttemptGeneration) {
        return;
      }
      if (error.kind == ResetPasswordFailureKind.expiredTicket ||
          error.kind == ResetPasswordFailureKind.rejectedTicket) {
        _returnToRecoveryCode(passwordRoute, generation);
        return;
      }
      rethrow;
    }
  }

  void _returnToRecoveryCode(Route<void> passwordRoute, int generation) {
    if (!mounted ||
        !passwordRoute.isCurrent ||
        generation != _recoveryAttemptGeneration) {
      return;
    }
    _recoveryAttemptGeneration++;
    _clearRecoveryTicket();
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.recoveryTicketExpired),
        ),
      );
  }

  void _backFromNewPassword(Route<void> passwordRoute, int generation) {
    if (!passwordRoute.isCurrent || generation != _recoveryAttemptGeneration) {
      return;
    }
    _recoveryAttemptGeneration++;
    _clearRecoveryTicket();
    Navigator.of(context).pop();
  }

  void _backFromRecoveryCode() {
    _recoveryAttemptGeneration++;
    _recoveryCode = '';
    _recoveryEmail = null;
    _clearRecoveryTicket();
    Navigator.of(context).pop();
  }

  void _abandonRecoveryFromForgotPassword() {
    _clearRecoveryState();
    Navigator.of(context).pop();
  }

  void _clearRecoveryState() {
    _recoveryAttemptGeneration++;
    _recoveryEmail = null;
    _recoveryCode = '';
    _clearRecoveryTicket();
  }

  void _clearRecoveryTicket() {
    _recoveryTicket = null;
    _recoveryTicketEmail = null;
    _recoveryTicketExpiresAtUtc = null;
  }

  void _showRecoveryVerificationError(ResetPasswordApiException error) {
    final l10n = AppLocalizations.of(context)!;
    final message = switch (error.kind) {
      ResetPasswordFailureKind.invalidCode => l10n.recoveryCodeInvalid,
      ResetPasswordFailureKind.expiredCode => l10n.recoveryCodeExpired,
      ResetPasswordFailureKind.timeout => l10n.recoveryOtpTimedOut,
      ResetPasswordFailureKind.network => l10n.recoveryOtpNetworkFailed,
      ResetPasswordFailureKind.unreadable => l10n.recoveryOtpResponseInvalid,
      _ => l10n.recoveryOtpFailed,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  bool _keepsSignInRoute(Route<dynamic> route) {
    return route.settings.name == OnboardingFlow.signInRouteName ||
        route.isFirst;
  }

  void _backToSignInFromRecovery() {
    _clearRecoveryState();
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
        initialCustomerType: _registrationDraft.customerType,
        onCustomerTypeChanged: (customerType) {
          _registrationDraft = _registrationDraft.copyWith(
            customerType: customerType,
            clearCustomerType: customerType == null,
          );
        },
        onContinue: (role) {
          _registrationDraft = _registrationDraft.copyWith(role: role);
          Navigator.of(context).pushReplacement<void, void>(
            NasijPageRoute<void>(
              settings: const RouteSettings(
                name: OnboardingFlow.registrationNameRouteName,
              ),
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

  Widget _buildContactScreen() {
    return RegistrationContactScreen(
      key: OnboardingFlow.registrationContactKey,
      initialDraft: _registrationDraft,
      onBack: (contactDraft) {
        _registrationDraft = contactDraft;
        Navigator.of(context).pop();
      },
      onContinue: _openPassword,
      onSignIn: (draft) => _openSignIn(draft: draft),
    );
  }

  void _openContact(RegistrationDraft draft) {
    _registrationDraft = _registrationDraft.copyWith(
      role: draft.role,
      firstName: draft.firstName,
      lastName: draft.lastName,
    );
    _pushOnce(
      _buildContactScreen(),
      routeName: OnboardingFlow.registrationContactRouteName,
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
        onContinue: _registerAndOpenVerifyEmail,
        onSignIn: (draft) => _openSignIn(draft: draft),
        onRoleSelected: _returnToRegistrationDetails,
        onReviewDetails: _returnToRegistrationDetails,
      ),
      routeName: OnboardingFlow.registrationPasswordRouteName,
    );
  }

  /// Rebuilds the contact/details step with the current draft. Used when a
  /// role change introduces required Designer/Factory fields, or when the
  /// backend rejects a field that is edited on that step.
  void _returnToRegistrationDetails(RegistrationDraft draft) {
    if (!mounted) return;
    _registrationDraft = draft;
    Navigator.of(context).pushAndRemoveUntil<void>(
      NasijPageRoute<void>(
        settings: const RouteSettings(
          name: OnboardingFlow.registrationContactRouteName,
        ),
        builder: (_) => _buildContactScreen(),
      ),
      (route) =>
          route.isFirst ||
          route.settings.name == OnboardingFlow.registrationNameRouteName ||
          route.settings.name == OnboardingFlow.welcomeRouteName,
    );
  }

  void _openVerifyEmail(
    RegistrationDraft draft, {
    bool editEmailReturnsToSignIn = false,
  }) {
    _registrationDraft = draft;
    if (_navigating) return;
    _navigating = true;
    late final Route<void> route;
    route = NasijPageRoute<void>(
      settings: const RouteSettings(
        name: OnboardingFlow.registrationVerifyEmailRouteName,
      ),
      builder: (_) => VerifyEmailScreen(
        key: OnboardingFlow.registrationVerifyEmailKey,
        initialDraft: draft,
        onBack: (verifyDraft) {
          _registrationDraft = verifyDraft;
          Navigator.of(context).pop();
        },
        onEditEmail: (verifyDraft) {
          _registrationDraft = verifyDraft;
          Navigator.of(context).pop();
          if (!editEmailReturnsToSignIn) Navigator.of(context).pop();
        },
        onVerifyRequest: (code) =>
            _verifyRegistrationEmail(draft.email, code, route),
        onResendRequest: () => _resendRegistrationEmail(draft.email, route),
        onVerified: (_) => _openAccountReady(draft),
      ),
    );
    Navigator.of(context).push<void>(route);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _navigating = false;
    });
  }

  void _openVerificationFromSignIn(String email) {
    if (!mounted || _navigating) return;
    final draft = RegistrationDraft(
      role: ChooseRoleOption.customer,
      email: email,
    );
    _registrationDraft = draft;
    _openVerifyEmail(draft, editEmailReturnsToSignIn: true);
  }

  Future<bool> _verifyRegistrationEmail(
    String email,
    String code,
    Route<void> verificationRoute,
  ) async {
    try {
      final session = await widget.verifyEmailApiClient.verify(
        email: email,
        code: code,
      );
      if (!mounted || !verificationRoute.isCurrent) return false;
      widget.authSessionStore.establish(session);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      return true;
    } on VerifyEmailApiException catch (error) {
      if (mounted && verificationRoute.isCurrent) {
        _showVerificationError(error);
      }
      return false;
    } catch (_) {
      if (mounted && verificationRoute.isCurrent) {
        _showVerificationError(
          const VerifyEmailApiException(VerifyEmailFailureKind.unexpected),
        );
      }
      return false;
    }
  }

  Future<bool> _resendRegistrationEmail(
    String email,
    Route<void> verificationRoute,
  ) async {
    try {
      await widget.verifyEmailApiClient.resend(email: email);
      if (!mounted || !verificationRoute.isCurrent) return false;
      _showResendVerificationFeedback(accepted: true);
      return true;
    } catch (_) {
      if (mounted && verificationRoute.isCurrent) {
        _showResendVerificationFeedback(accepted: false);
      }
      return false;
    }
  }

  void _showResendVerificationFeedback({required bool accepted}) {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            accepted
                ? l10n.resendVerificationAccepted
                : l10n.resendVerificationFailed,
          ),
        ),
      );
  }

  void _showVerificationError(VerifyEmailApiException error) {
    final l10n = AppLocalizations.of(context)!;
    final message = switch (error.kind) {
      VerifyEmailFailureKind.badRequest ||
      VerifyEmailFailureKind.unexpected => l10n.verifyEmailFailed,
      VerifyEmailFailureKind.timeout => l10n.verifyEmailTimedOut,
      VerifyEmailFailureKind.network => l10n.verifyEmailNetworkFailed,
      VerifyEmailFailureKind.unreadable => l10n.verifyEmailResponseInvalid,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _registerAndOpenVerifyEmail(RegistrationDraft draft) async {
    if (_registering) return;
    _registering = true;
    _registrationDraft = draft;
    try {
      final account = await widget.registrationApiClient.register(draft);
      if (!mounted) return;
      final registeredDraft = draft.copyWith(
        email: account.email,
        accountId: account.id,
        password: '',
        confirmPassword: '',
      );
      _registrationDraft = registeredDraft;
      _openVerifyEmail(registeredDraft);
    } finally {
      _registering = false;
    }
  }

  void _openAccountReady(RegistrationDraft draft) {
    _registrationDraft = draft;
    _pushOnce(
      AccountReadyScreen(
        key: OnboardingFlow.registrationAccountReadyKey,
        onContinue: _continueAfterRegistration,
      ),
    );
  }

  void _continueAfterRegistration() {
    if (widget.authSessionStore.currentSession == null) {
      _navigateToSignInAfterSessionLoss();
      return;
    }
    _registrationDraft = const RegistrationDraft(
      role: ChooseRoleOption.customer,
    );
    _signInOpenedFromRegistration = false;
    _openDashboard();
  }

  void _openDashboard() {
    if (_navigating) return;
    final session = widget.authSessionStore.currentSession;
    if (session == null) {
      _navigateToSignInAfterSessionLoss();
      return;
    }
    _navigating = true;
    final Widget destination = session.role == 1
        ? CustomerHomeScreen(
            key: OnboardingFlow.dashboardKey,
            authSessionStore: widget.authSessionStore,
            currentUserStore: widget.currentUserStore,
            onSignOut: _signOut,
            onSessionUnavailable: _navigateToSignInAfterSessionLoss,
          )
        : DashboardScreen(
            key: OnboardingFlow.dashboardKey,
            authSessionStore: widget.authSessionStore,
            currentUserStore: widget.currentUserStore,
            onSignOut: _signOut,
            onSessionUnavailable: _navigateToSignInAfterSessionLoss,
          );
    final settings = const RouteSettings(name: 'signed-in/dashboard');
    final Route<void> dashboardRoute = session.role == 1
        ? NasijPageRoute<void>(settings: settings, builder: (_) => destination)
        : MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => destination,
          );
    Navigator.of(
      context,
    ).pushAndRemoveUntil<void>(dashboardRoute, (route) => route.isFirst);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _navigating = false;
    });
  }

  void _signOut() {
    widget.authSessionStore.clear();
  }

  void _navigateToSignInAfterSessionLoss() {
    if (!mounted || _navigating) return;
    _navigating = true;
    _registrationDraft = const RegistrationDraft(
      role: ChooseRoleOption.customer,
    );
    _signInOpenedFromRegistration = false;
    Navigator.of(context).pushAndRemoveUntil<void>(
      _createSignInRoute(onCreateAccount: _openFreshRegistrationFromSignIn),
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
    return AnimatedSwitcher(
      duration: NasijMotion.reduced(context)
          ? Duration.zero
          : NasijMotion.element,
      switchInCurve: NasijMotion.enter,
      switchOutCurve: NasijMotion.standard,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: NasijMotion.reduced(context)
            ? child
            : SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.018),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
      ),
      child: _showCreate
          ? CreateScreen(
              key: OnboardingFlow.createKey,
              onContinue: _openPreview,
              onSkip: _openWelcome,
              onSignIn: () => _openSignIn(),
            )
          : SplashScreen(
              onFinished: _handleSplashFinished,
              codecLoader: widget.splashCodecLoader,
            ),
    );
  }
}
