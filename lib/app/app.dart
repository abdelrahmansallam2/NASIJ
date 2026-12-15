import 'package:nasij/features/design_request/screens/journey_screen.dart';
import 'package:nasij/features/design_request/controllers/design_journey_controller.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:nasij/app/settings/app_settings_controller.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/auth/profile/current_user_api_client.dart';
import 'package:nasij/features/auth/profile/current_user_store.dart';
import 'package:nasij/features/auth/registration/services/registration_api_client.dart';
import 'package:nasij/features/auth/registration/services/verify_email_api_client.dart';
import 'package:nasij/features/auth/password_recovery/services/reset_password_api_client.dart';
import 'package:nasij/features/auth/sign_in/services/login_api_client.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/onboarding/screens/onboarding_flow.dart';
import 'package:nasij/l10n/app_localizations.dart';

class NasijApp extends StatefulWidget {
  const NasijApp({
    super.key,
    this.settingsController,
    this.splashCodecLoader,
    this.registrationApiClient,
    this.registrationHttpClient,
    this.loginApiClient,
    this.loginHttpClient,
    this.authSessionStore,
    this.verifyEmailApiClient,
    this.verifyEmailHttpClient,
    this.resetPasswordApiClient,
    this.resetPasswordHttpClient,
    this.requestRecoveryCode,
    this.currentUserApiClient,
    this.currentUserHttpClient,
    this.currentUserStore,
  });

  final AppSettingsController? settingsController;
  final Future<ui.Codec> Function(Uint8List bytes)? splashCodecLoader;
  @visibleForTesting
  static const String settingsStorageKeyPrefix = 'settings.';
  final RegistrationApiClient? registrationApiClient;
  final http.Client? registrationHttpClient;
  final LoginApiClient? loginApiClient;
  final http.Client? loginHttpClient;
  final AuthSessionStore? authSessionStore;
  final VerifyEmailApiClient? verifyEmailApiClient;
  final http.Client? verifyEmailHttpClient;
  final ResetPasswordApiClient? resetPasswordApiClient;
  final http.Client? resetPasswordHttpClient;
  final Future<void> Function(String)? requestRecoveryCode;
  final CurrentUserApiClient? currentUserApiClient;
  final http.Client? currentUserHttpClient;
  final CurrentUserStore? currentUserStore;

  @override
  State<NasijApp> createState() => _NasijAppState();
}

class _NasijAppState extends State<NasijApp> {
  late final AppSettingsController _settingsController;
  late final bool _ownsController;
  late final RegistrationApiClient _registrationApiClient;
  late final bool _ownsRegistrationApiClient;
  late final LoginApiClient _loginApiClient;
  late final bool _ownsLoginApiClient;
  late final AuthSessionStore _authSessionStore;
  late final _journey = DesignJourneyController(
    authSessionStore: _authSessionStore,
  );
  late final bool _ownsAuthSessionStore;
  late final VerifyEmailApiClient _verifyEmailApiClient;
  late final bool _ownsVerifyEmailApiClient;
  late final ResetPasswordApiClient _resetPasswordApiClient;
  late final bool _ownsResetPasswordApiClient;
  late final CurrentUserApiClient? _currentUserApiClient;
  late final bool _ownsCurrentUserApiClient;
  late final CurrentUserStore _currentUserStore;
  late final bool _ownsCurrentUserStore;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.settingsController == null;
    _settingsController = widget.settingsController ?? AppSettingsController();
    _ownsRegistrationApiClient = widget.registrationApiClient == null;
    _registrationApiClient =
        widget.registrationApiClient ??
        RegistrationApiClient(httpClient: widget.registrationHttpClient);
    _ownsLoginApiClient = widget.loginApiClient == null;
    _loginApiClient =
        widget.loginApiClient ??
        LoginApiClient(httpClient: widget.loginHttpClient);
    _ownsAuthSessionStore = widget.authSessionStore == null;
    _authSessionStore = widget.authSessionStore ?? AuthSessionStore();
    _ownsVerifyEmailApiClient = widget.verifyEmailApiClient == null;
    _verifyEmailApiClient =
        widget.verifyEmailApiClient ??
        VerifyEmailApiClient(httpClient: widget.verifyEmailHttpClient);
    _ownsResetPasswordApiClient = widget.resetPasswordApiClient == null;
    _resetPasswordApiClient =
        widget.resetPasswordApiClient ??
        ResetPasswordApiClient(httpClient: widget.resetPasswordHttpClient);
    _ownsCurrentUserStore = widget.currentUserStore == null;
    if (widget.currentUserStore != null) {
      _currentUserStore = widget.currentUserStore!;
      _currentUserApiClient = widget.currentUserApiClient;
      _ownsCurrentUserApiClient = false;
    } else {
      _ownsCurrentUserApiClient = widget.currentUserApiClient == null;
      _currentUserApiClient =
          widget.currentUserApiClient ??
          CurrentUserApiClient(httpClient: widget.currentUserHttpClient);
      _currentUserStore = CurrentUserStore(
        authSessionStore: _authSessionStore,
        apiClient: _currentUserApiClient!,
      );
    }
    if (!_settingsController.isLoaded) {
      _settingsController.load();
    }
  }

  @override
  void dispose() {
    _journey.dispose();
    if (_ownsController) {
      _settingsController.dispose();
    }
    if (_ownsRegistrationApiClient) {
      _registrationApiClient.close();
    }
    if (_ownsLoginApiClient) _loginApiClient.close();
    if (_ownsVerifyEmailApiClient) _verifyEmailApiClient.close();
    if (_ownsResetPasswordApiClient) _resetPasswordApiClient.close();
    if (_ownsCurrentUserStore) _currentUserStore.dispose();
    if (_ownsCurrentUserApiClient) _currentUserApiClient?.close();
    if (_ownsAuthSessionStore) {
      _authSessionStore.clear();
      _authSessionStore.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _settingsController,
      builder: (context, _) {
        return MaterialApp(
          builder: (context, child) =>
              JourneyScope(controller: _journey, child: child!),
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _settingsController.themeMode,
          locale: _settingsController.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: OnboardingFlow(
            splashCodecLoader: widget.splashCodecLoader,
            registrationApiClient: _registrationApiClient,
            loginApiClient: _loginApiClient,
            authSessionStore: _authSessionStore,
            verifyEmailApiClient: _verifyEmailApiClient,
            resetPasswordApiClient: _resetPasswordApiClient,
            requestRecoveryCode:
                widget.requestRecoveryCode ??
                _resetPasswordApiClient.requestRecoveryCode,
            currentUserStore: _currentUserStore,
          ),
        );
      },
    );
  }
}
