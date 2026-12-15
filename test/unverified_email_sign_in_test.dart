import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/app/app.dart';
import 'package:nasij/features/auth/registration/screens/account_ready_screen.dart';
import 'package:nasij/features/auth/registration/screens/verify_email_screen.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/auth/sign_in/screens/sign_in_screen.dart';
import 'package:nasij/features/auth/sign_in/services/login_api_client.dart';
import 'package:nasij/features/dashboard/dashboard_screen.dart';
import 'package:nasij/features/onboarding/screens/create_screen.dart';
import 'package:nasij/features/onboarding/screens/welcome_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

const _userId = '45bd63bb-9811-4f27-bd48-86749548ad01';

const _sessionJson = <String, Object?>{
  'accessToken': 'opaque-token-value',
  'expiresAtUtc': '2099-06-01T12:30:00+03:00',
  'userId': _userId,
  'name': 'Ada Lovelace',
  'email': 'pending@example.com',
  'role': 2,
};

Map<String, Object?> _currentUserJson() => {
  'id': _userId,
  'name': 'Ada Lovelace',
  'email': 'pending@example.com',
  'accountStatus': 0,
  'role': 2,
  'createdAtUtc': '2024-03-01T12:30:00+03:00',
  'lastLoginAtUtc': null,
  'customerType': null,
  'phoneNumber': null,
  'preferences': null,
  'specialization': null,
  'bio': null,
  'experienceYears': null,
  'factoryName': null,
  'country': null,
  'city': null,
  'address': null,
  'productionCapacityPerMonth': null,
};

class _FakeFrameInfo implements ui.FrameInfo {
  _FakeFrameInfo(this.image, this.duration);
  @override
  final ui.Image image;
  @override
  final Duration duration;
}

class _FakeCodec implements ui.Codec {
  _FakeCodec(this.frames);
  final List<_FakeFrameInfo> frames;
  int i = 0;
  @override
  int get frameCount => frames.length;
  @override
  int get repetitionCount => 0;
  @override
  Future<ui.FrameInfo> getNextFrame() async {
    final f = frames[i.clamp(0, frames.length - 1)];
    i++;
    return f;
  }

  @override
  void dispose() {}
}

Future<ui.Image> _img() async {
  final r = ui.PictureRecorder();
  Canvas(r).drawRect(const Rect.fromLTWH(0, 0, 1, 1), Paint());
  return r.endRecording().toImage(1, 1);
}

Future<ui.Codec> _fakeLoader(Uint8List _) async => _FakeCodec([
  _FakeFrameInfo(await _img(), const Duration(milliseconds: 40)),
  _FakeFrameInfo(await _img(), const Duration(milliseconds: 40)),
  _FakeFrameInfo(await _img(), const Duration(milliseconds: 40)),
]);

void _setViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _pumpToCreate(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
  await tester.pump(const Duration(milliseconds: 1000));
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(
  WidgetTester tester,
  Finder finder, {
  bool settle = true,
}) async {
  final target = finder.first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  final rect = tester.getRect(target);
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  final tapPoint = Offset(
    rect.center.dx.clamp(1.0, size.width - 1),
    rect.center.dy.clamp(1.0, size.height - 1),
  );
  await tester.tapAt(tapPoint);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  if (settle) await tester.pumpAndSettle();
}

Future<void> _pumpToSignIn(
  WidgetTester tester, {
  required http.Client httpClient,
  required AuthSessionStore sessionStore,
}) async {
  await tester.pumpWidget(
    NasijApp(
      splashCodecLoader: _fakeLoader,
      loginHttpClient: httpClient,
      verifyEmailHttpClient: httpClient,
      currentUserHttpClient: httpClient,
      authSessionStore: sessionStore,
    ),
  );
  await tester.pump();
  await _pumpToCreate(tester);
  await _tapVisible(tester, find.byKey(CreateScreen.skipKey));
  await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
  expect(find.byType(SignInScreen), findsOneWidget);
}

Future<void> _submitSignIn(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(SignInScreen.emailKey),
    '  pending@example.com ',
  );
  await tester.enterText(find.byKey(SignInScreen.passwordKey), 'Secret123!');
  await _tapVisible(tester, find.byKey(SignInScreen.signInKey));
}

http.Response _unverifiedLoginResponse() => http.Response(
  jsonEncode({
    'code': 'email_not_verified',
    'errorMessage':
        "Your email address isn't verified yet. Check your inbox for the "
        'verification code.',
    'statusCode': 403,
  }),
  403,
  headers: const {'content-type': 'text/plain'},
);

void main() {
  testWidgets(
    '403 unverified login resends the exact email, opens verification, '
    'then verification loads /me and continues to Account Ready',
    (tester) async {
      _setViewport(tester);
      final sessionStore = AuthSessionStore();
      addTearDown(sessionStore.dispose);
      final loginBodies = <Map<String, dynamic>>[];
      final resendBodies = <Map<String, dynamic>>[];
      final verifyBodies = <Map<String, dynamic>>[];
      final requestedPaths = <String>[];
      final httpClient = MockClient((request) async {
        requestedPaths.add(request.url.path);
        switch (request.url.path) {
          case '/api/v1/auth/login':
            loginBodies.add(jsonDecode(request.body) as Map<String, dynamic>);
            return _unverifiedLoginResponse();
          case '/api/v1/auth/resend-verification':
            resendBodies.add(jsonDecode(request.body) as Map<String, dynamic>);
            return http.Response(
              jsonEncode({'message': 'verification email accepted'}),
              202,
              headers: const {'content-type': 'text/plain'},
            );
          case '/api/v1/auth/verify-email':
            verifyBodies.add(jsonDecode(request.body) as Map<String, dynamic>);
            return http.Response(
              jsonEncode(_sessionJson),
              200,
              headers: const {'content-type': 'text/plain'},
            );
          case '/api/v1/auth/me':
            return http.Response(
              jsonEncode(_currentUserJson()),
              200,
              headers: const {'content-type': 'application/json'},
            );
          default:
            return http.Response('not found', 404);
        }
      });
      addTearDown(httpClient.close);

      await _pumpToSignIn(
        tester,
        httpClient: httpClient,
        sessionStore: sessionStore,
      );
      await _submitSignIn(tester);

      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(find.byType(SignInScreen), findsOneWidget);
      expect(find.byKey(SignInScreen.emailNotVerifiedKey), findsOneWidget);
      expect(find.text(l10n.signInEmailNotVerified), findsOneWidget);
      expect(find.byKey(SignInScreen.resendVerificationKey), findsOneWidget);
      expect(sessionStore.currentSession, isNull);
      expect(loginBodies, [
        {'email': 'pending@example.com', 'password': 'Secret123!'},
      ]);
      // No automatic resend and no session before the user acts.
      expect(resendBodies, isEmpty);

      await _tapVisible(
        tester,
        find.byKey(SignInScreen.resendVerificationKey),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      expect(
        tester
            .widget<VerifyEmailScreen>(find.byType(VerifyEmailScreen))
            .initialDraft
            .email,
        'pending@example.com',
      );
      expect(resendBodies, [
        {'email': 'pending@example.com'},
      ]);
      expect(sessionStore.currentSession, isNull);

      await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '123456');
      await tester.pump();
      await _tapVisible(tester, find.byKey(VerifyEmailScreen.verifyKey));

      expect(verifyBodies, [
        {'email': 'pending@example.com', 'code': '123456'},
      ]);
      expect(find.byType(AccountReadyScreen), findsOneWidget);
      expect(sessionStore.currentSession, isNotNull);
      expect(requestedPaths, contains('/api/v1/auth/me'));

      await _tapVisible(tester, find.byKey(AccountReadyScreen.continueKey));
      expect(find.byType(DashboardScreen), findsOneWidget);
    },
  );

  testWidgets('resend failure stays on Sign In and retry succeeds', (
    tester,
  ) async {
    _setViewport(tester);
    final sessionStore = AuthSessionStore();
    addTearDown(sessionStore.dispose);
    final resendBodies = <Map<String, dynamic>>[];
    var resendCount = 0;
    final httpClient = MockClient((request) async {
      switch (request.url.path) {
        case '/api/v1/auth/login':
          return _unverifiedLoginResponse();
        case '/api/v1/auth/resend-verification':
          resendBodies.add(jsonDecode(request.body) as Map<String, dynamic>);
          resendCount++;
          if (resendCount == 1) {
            return http.Response('unavailable', 503);
          }
          return http.Response(
            jsonEncode({'message': 'verification email accepted'}),
            202,
            headers: const {'content-type': 'text/plain'},
          );
        default:
          return http.Response('not found', 404);
      }
    });
    addTearDown(httpClient.close);

    await _pumpToSignIn(
      tester,
      httpClient: httpClient,
      sessionStore: sessionStore,
    );
    await _submitSignIn(tester);
    final l10n = lookupAppLocalizations(const Locale('en'));

    await _tapVisible(tester, find.byKey(SignInScreen.resendVerificationKey));
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(VerifyEmailScreen), findsNothing);
    expect(find.text(l10n.resendVerificationFailed), findsOneWidget);
    expect(find.byKey(SignInScreen.resendVerificationErrorKey), findsOneWidget);
    expect(sessionStore.currentSession, isNull);
    expect(resendCount, 1);

    final button = tester.widget<TextButton>(
      find.byKey(SignInScreen.resendVerificationKey),
    );
    expect(button.onPressed, isNotNull);

    await _tapVisible(
      tester,
      find.byKey(SignInScreen.resendVerificationKey),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    expect(resendCount, 2);
    expect(resendBodies, [
      {'email': 'pending@example.com'},
      {'email': 'pending@example.com'},
    ]);
    expect(sessionStore.currentSession, isNull);
  });

  testWidgets('duplicate resend taps send once and late success is ignored', (
    tester,
  ) async {
    _setViewport(tester);
    final sessionStore = AuthSessionStore();
    addTearDown(sessionStore.dispose);
    final pendingResend = Completer<http.Response>();
    var resendCount = 0;
    final httpClient = MockClient((request) async {
      switch (request.url.path) {
        case '/api/v1/auth/login':
          return _unverifiedLoginResponse();
        case '/api/v1/auth/resend-verification':
          resendCount++;
          return pendingResend.future;
        default:
          return http.Response('not found', 404);
      }
    });
    addTearDown(httpClient.close);

    await _pumpToSignIn(
      tester,
      httpClient: httpClient,
      sessionStore: sessionStore,
    );
    await _submitSignIn(tester);

    await _tapVisible(
      tester,
      find.byKey(SignInScreen.resendVerificationKey),
      settle: false,
    );
    expect(resendCount, 1);
    final loadingButton = tester.widget<TextButton>(
      find.byKey(SignInScreen.resendVerificationKey),
    );
    expect(loadingButton.onPressed, isNull);

    // A second tap while the request is pending is ignored.
    await tester.tap(
      find.byKey(SignInScreen.resendVerificationKey),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(resendCount, 1);

    // Leaving Sign In before the 202 arrives must not open verification.
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsNothing);

    pendingResend.complete(
      http.Response(
        jsonEncode({'message': 'verification email accepted'}),
        202,
        headers: const {'content-type': 'text/plain'},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(VerifyEmailScreen), findsNothing);
    expect(sessionStore.currentSession, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unverified-email copy is localized and RTL in Arabic', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final ar = lookupAppLocalizations(const Locale('ar'));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: SignInScreen(
          onSignIn: (_, _, _) async {
            throw const LoginApiException(
              LoginFailureKind.unverifiedEmail,
              code: LoginApiClient.emailNotVerifiedCode,
            );
          },
          onResendVerification: (_) async {},
          onVerificationRequired: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      'pending@example.com',
    );
    await tester.enterText(find.byKey(SignInScreen.passwordKey), 'Secret123!');
    await _tapVisible(tester, find.byKey(SignInScreen.signInKey));

    expect(find.text(ar.signInEmailNotVerified), findsOneWidget);
    expect(find.text(ar.resendVerificationCode), findsOneWidget);
    expect(
      Directionality.of(
        tester.element(find.byKey(SignInScreen.emailNotVerifiedKey)),
      ),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });
}
