import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/app/app.dart';
import 'package:nasij/features/auth/password_recovery/screens/forgot_password_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/new_password_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/password_updated_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/recovery_verify_code_screen.dart';
import 'package:nasij/features/auth/password_recovery/services/reset_password_api_client.dart';
import 'package:nasij/features/auth/profile/current_user_api_client.dart';
import 'package:nasij/features/auth/profile/current_user_store.dart';
import 'package:nasij/features/auth/registration/screens/account_ready_screen.dart';
import 'package:nasij/features/auth/registration/screens/choose_role_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_contact_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_name_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_password_screen.dart';
import 'package:nasij/features/auth/registration/screens/verify_email_screen.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/auth/sign_in/screens/sign_in_screen.dart';
import 'package:nasij/features/customer_home/customer_home_screen.dart';
import 'package:nasij/features/dashboard/dashboard_screen.dart';
import 'package:nasij/features/onboarding/screens/create_screen.dart';
import 'package:nasij/features/onboarding/screens/preview_screen.dart';
import 'package:nasij/features/onboarding/screens/together_screen.dart';
import 'package:nasij/features/onboarding/screens/welcome_screen.dart';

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

const _sessionJsonForWidgetTest = <String, Object?>{
  'accessToken': 'opaque-token-value',
  'expiresAtUtc': '2099-06-01T12:30:00+03:00',
  'userId': '45bd63bb-9811-4f27-bd48-86749548ad99',
  'name': 'Ada Lovelace',
  'email': 'ada@example.com',
  'role': 2,
};

Map<String, Object?> _currentUserJsonForWidgetTest({
  String id = '45bd63bb-9811-4f27-bd48-86749548ad99',
}) => {
  'id': id,
  'name': 'Ada Lovelace',
  'email': 'ada@example.com',
  'accountStatus': 7,
  'role': 3,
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

Future<void> _noopRecovery(String _) async {}

http.Client _successfulRegistrationClient() => MockClient((request) async {
  final payload = jsonDecode(request.body) as Map<String, dynamic>;
  return http.Response(
    jsonEncode({
      'id': '45bd63bb-9811-4f27-bd48-86749548ad01',
      'name': payload['name'],
      'email': payload['email'],
      'role': payload['role'],
      'accountStatus': 0,
    }),
    201,
    headers: const {'content-type': 'application/json'},
  );
});

http.Client _registrationClientWithReturnedEmail(String email) =>
    MockClient((request) async {
      final payload = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        jsonEncode({
          'id': '45bd63bb-9811-4f27-bd48-86749548ad01',
          'name': payload['name'],
          'email': email,
          'role': payload['role'],
          'accountStatus': 0,
        }),
        201,
        headers: const {'content-type': 'application/json'},
      );
    });

http.Client _successfulVerifyEmailClient() => MockClient((_) async {
  return http.Response(
    jsonEncode({
      'accessToken': 'test-opaque-token',
      'expiresAtUtc': '2099-06-01T12:30:00Z',
      'userId': '45bd63bb-9811-4f27-bd48-86749548ad01',
      'name': 'Ada Lovelace',
      'email': 'ada@example.com',
      'role': 1,
    }),
    200,
    headers: const {'content-type': 'application/json'},
  );
});

http.Client _successfulCurrentUserClient() => MockClient((_) async {
  return http.Response(
    jsonEncode(_currentUserJsonForWidgetTest()),
    200,
    headers: const {'content-type': 'text/plain'},
  );
});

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
  final center = rect.center;
  final tapPoint = Offset(
    center.dx.clamp(1.0, size.width - 1),
    center.dy.clamp(1.0, size.height - 1),
  );
  await tester.tapAt(tapPoint);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  if (settle) await tester.pumpAndSettle();
}

Future<void> _openCreate(
  WidgetTester tester, {
  http.Client? registrationHttpClient,
  http.Client? loginHttpClient,
  AuthSessionStore? authSessionStore,
  http.Client? verifyEmailHttpClient,
  http.Client? resetPasswordHttpClient,
  ResetPasswordApiClient? resetPasswordApiClient,
  Future<void> Function(String)? requestRecoveryCode = _noopRecovery,
  http.Client? currentUserHttpClient,
  CurrentUserApiClient? currentUserApiClient,
  CurrentUserStore? currentUserStore,
}) async {
  final client = registrationHttpClient ?? _successfulRegistrationClient();
  if (registrationHttpClient == null) addTearDown(client.close);
  final verifyClient = verifyEmailHttpClient ?? _successfulVerifyEmailClient();
  if (verifyEmailHttpClient == null) addTearDown(verifyClient.close);
  final currentUserClient =
      currentUserHttpClient ?? _successfulCurrentUserClient();
  if (currentUserHttpClient == null) addTearDown(currentUserClient.close);
  await tester.pumpWidget(
    NasijApp(
      splashCodecLoader: _fakeLoader,
      registrationHttpClient: client,
      requestRecoveryCode: requestRecoveryCode,
      loginHttpClient: loginHttpClient,
      authSessionStore: authSessionStore,
      verifyEmailHttpClient: verifyClient,
      resetPasswordHttpClient: resetPasswordHttpClient,
      resetPasswordApiClient: resetPasswordApiClient,
      currentUserHttpClient: currentUserClient,
      currentUserApiClient: currentUserApiClient,
      currentUserStore: currentUserStore,
    ),
  );
  await tester.pump();
  await _pumpToCreate(tester);
  expect(find.byType(CreateScreen), findsOneWidget);
}

Future<void> _openWelcome(
  WidgetTester tester, {
  http.Client? registrationHttpClient,
  http.Client? loginHttpClient,
  AuthSessionStore? authSessionStore,
  http.Client? verifyEmailHttpClient,
  http.Client? resetPasswordHttpClient,
  ResetPasswordApiClient? resetPasswordApiClient,
  Future<void> Function(String)? requestRecoveryCode = _noopRecovery,
  http.Client? currentUserHttpClient,
  CurrentUserApiClient? currentUserApiClient,
  CurrentUserStore? currentUserStore,
}) async {
  await _openCreate(
    tester,
    registrationHttpClient: registrationHttpClient,
    loginHttpClient: loginHttpClient,
    authSessionStore: authSessionStore,
    verifyEmailHttpClient: verifyEmailHttpClient,
    resetPasswordHttpClient: resetPasswordHttpClient,
    resetPasswordApiClient: resetPasswordApiClient,
    requestRecoveryCode: requestRecoveryCode,
    currentUserHttpClient: currentUserHttpClient,
    currentUserApiClient: currentUserApiClient,
    currentUserStore: currentUserStore,
  );
  await _tapVisible(tester, find.byKey(CreateScreen.skipKey));
}

Future<void> _openSignInFromWelcome(
  WidgetTester tester, {
  required http.Client loginHttpClient,
  required AuthSessionStore authSessionStore,
  http.Client? currentUserHttpClient,
  CurrentUserApiClient? currentUserApiClient,
  CurrentUserStore? currentUserStore,
}) async {
  await _openWelcome(
    tester,
    loginHttpClient: loginHttpClient,
    authSessionStore: authSessionStore,
    currentUserHttpClient: currentUserHttpClient,
    currentUserApiClient: currentUserApiClient,
    currentUserStore: currentUserStore,
  );
  await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
  expect(find.byType(SignInScreen), findsOneWidget);
}

Future<void> _openRegistrationName(
  WidgetTester tester, {
  http.Client? registrationHttpClient,
  http.Client? loginHttpClient,
  http.Client? verifyEmailHttpClient,
  AuthSessionStore? authSessionStore,
  http.Client? currentUserHttpClient,
}) async {
  await _openWelcome(
    tester,
    registrationHttpClient: registrationHttpClient,
    loginHttpClient: loginHttpClient,
    verifyEmailHttpClient: verifyEmailHttpClient,
    authSessionStore: authSessionStore,
    currentUserHttpClient: currentUserHttpClient,
  );
  await _tapVisible(tester, find.byKey(WelcomeScreen.createAccountKey));
  await _tapVisible(
    tester,
    find.byKey(ChooseRoleScreen.individualCustomerTypeKey),
  );
  await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));
  expect(find.byType(RegistrationNameScreen), findsOneWidget);
}

Future<void> _openContact(
  WidgetTester tester, {
  http.Client? registrationHttpClient,
  http.Client? loginHttpClient,
  http.Client? verifyEmailHttpClient,
  AuthSessionStore? authSessionStore,
  http.Client? currentUserHttpClient,
}) async {
  await _openRegistrationName(
    tester,
    registrationHttpClient: registrationHttpClient,
    loginHttpClient: loginHttpClient,
    verifyEmailHttpClient: verifyEmailHttpClient,
    authSessionStore: authSessionStore,
    currentUserHttpClient: currentUserHttpClient,
  );
  await tester.enterText(
    find.byKey(RegistrationNameScreen.firstNameKey),
    'Abdel',
  );
  await tester.enterText(
    find.byKey(RegistrationNameScreen.lastNameKey),
    'Sallam',
  );
  await _tapVisible(tester, find.byKey(RegistrationNameScreen.continueKey));
  expect(find.byType(RegistrationContactScreen), findsOneWidget);
}

Future<void> _openPassword(
  WidgetTester tester, {
  http.Client? registrationHttpClient,
  http.Client? loginHttpClient,
  http.Client? verifyEmailHttpClient,
  AuthSessionStore? authSessionStore,
  http.Client? currentUserHttpClient,
}) async {
  await _openContact(
    tester,
    registrationHttpClient: registrationHttpClient,
    loginHttpClient: loginHttpClient,
    verifyEmailHttpClient: verifyEmailHttpClient,
    authSessionStore: authSessionStore,
    currentUserHttpClient: currentUserHttpClient,
  );
  await tester.enterText(
    find.byKey(RegistrationContactScreen.emailKey),
    'abdel@example.com',
  );
  await tester.enterText(
    find.byKey(RegistrationContactScreen.mobileKey),
    '1012345678',
  );
  await _tapVisible(tester, find.byKey(RegistrationContactScreen.continueKey));
  expect(find.byType(RegistrationPasswordScreen), findsOneWidget);
}

Future<void> _openAccountReady(
  WidgetTester tester, {
  http.Client? registrationHttpClient,
  http.Client? verifyEmailHttpClient,
  AuthSessionStore? authSessionStore,
  http.Client? currentUserHttpClient,
}) async {
  await _openPassword(
    tester,
    registrationHttpClient: registrationHttpClient,
    verifyEmailHttpClient: verifyEmailHttpClient,
    authSessionStore: authSessionStore,
    currentUserHttpClient: currentUserHttpClient,
  );
  await tester.enterText(
    find.byKey(RegistrationPasswordScreen.passwordKey),
    'Secret123!',
  );
  await tester.enterText(
    find.byKey(RegistrationPasswordScreen.confirmPasswordKey),
    'Secret123!',
  );
  await _tapVisible(
    tester,
    find.byKey(RegistrationPasswordScreen.termsCheckboxKey),
  );
  await _tapVisible(tester, find.byKey(RegistrationPasswordScreen.continueKey));

  expect(find.byType(VerifyEmailScreen), findsOneWidget);
  await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '123456');
  await tester.pump();
  await _tapVisible(tester, find.byKey(VerifyEmailScreen.verifyKey));
  expect(find.byType(AccountReadyScreen), findsOneWidget);
}

Future<void> _openVerificationFlow(
  WidgetTester tester, {
  required http.Client verifyEmailHttpClient,
  required AuthSessionStore authSessionStore,
  http.Client? registrationHttpClient,
  http.Client? currentUserHttpClient,
}) async {
  _setRegistrationViewport(tester);
  await _openPassword(
    tester,
    registrationHttpClient: registrationHttpClient,
    verifyEmailHttpClient: verifyEmailHttpClient,
    authSessionStore: authSessionStore,
    currentUserHttpClient: currentUserHttpClient,
  );
  await tester.enterText(
    find.byKey(RegistrationPasswordScreen.passwordKey),
    'Secret123!',
  );
  await tester.enterText(
    find.byKey(RegistrationPasswordScreen.confirmPasswordKey),
    'Secret123!',
  );
  await _tapVisible(
    tester,
    find.byKey(RegistrationPasswordScreen.termsCheckboxKey),
  );
  await _tapVisible(tester, find.byKey(RegistrationPasswordScreen.continueKey));
  expect(find.byType(VerifyEmailScreen), findsOneWidget);
}

void _setRegistrationViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _enterValidRegistrationPasswords(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(RegistrationPasswordScreen.passwordKey),
    '  Pass w0rd!  ',
  );
  await tester.enterText(
    find.byKey(RegistrationPasswordScreen.confirmPasswordKey),
    '  Pass w0rd!  ',
  );
  await _tapVisible(
    tester,
    find.byKey(RegistrationPasswordScreen.termsCheckboxKey),
  );
}

class _EntryPoint {
  const _EntryPoint({
    required this.name,
    required this.open,
    required this.source,
  });

  final String name;
  final Future<void> Function(WidgetTester tester) open;
  final Finder source;
}

final _entryPoints = <_EntryPoint>[
  _EntryPoint(
    name: 'Create',
    open: (tester) async {
      await _openCreate(tester);
      await _tapVisible(tester, find.byKey(CreateScreen.signInKey));
    },
    source: find.byType(CreateScreen),
  ),
  _EntryPoint(
    name: 'Preview',
    open: (tester) async {
      await _openCreate(tester);
      await _tapVisible(tester, find.byKey(CreateScreen.continueKey));
      await _tapVisible(tester, find.byKey(PreviewScreen.signInKey));
    },
    source: find.byType(PreviewScreen),
  ),
  _EntryPoint(
    name: 'Together',
    open: (tester) async {
      await _openCreate(tester);
      await _tapVisible(tester, find.byKey(CreateScreen.continueKey));
      await _tapVisible(tester, find.byKey(PreviewScreen.continueKey));
      await _tapVisible(tester, find.byKey(TogetherScreen.signInKey));
    },
    source: find.byType(TogetherScreen),
  ),
  _EntryPoint(
    name: 'Welcome',
    open: (tester) async {
      await _openWelcome(tester);
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
    },
    source: find.byType(WelcomeScreen),
  ),
  _EntryPoint(
    name: 'Registration name',
    open: (tester) async {
      await _openRegistrationName(tester);
      await _tapVisible(tester, find.byKey(RegistrationNameScreen.signInKey));
    },
    source: find.byType(RegistrationNameScreen),
  ),
  _EntryPoint(
    name: 'Registration contact',
    open: (tester) async {
      await _openContact(tester);
      await _tapVisible(
        tester,
        find.byKey(RegistrationContactScreen.signInKey),
      );
    },
    source: find.byType(RegistrationContactScreen),
  ),
  _EntryPoint(
    name: 'Registration password',
    open: (tester) async {
      await _openPassword(tester);
      await _tapVisible(
        tester,
        find.byKey(RegistrationPasswordScreen.signInKey),
      );
    },
    source: find.byType(RegistrationPasswordScreen),
  ),
];

void main() {
  testWidgets(
    'production sign in posts credentials once and stores the returned session',
    (tester) async {
      _setRegistrationViewport(tester);
      final response = Completer<http.Response>();
      final requests = <http.Request>[];
      final transport = MockClient((request) {
        requests.add(request);
        return response.future;
      });
      final currentUserRequests = <http.Request>[];
      final currentUserTransport = MockClient((request) async {
        currentUserRequests.add(request);
        return http.Response(
          jsonEncode(
            _currentUserJsonForWidgetTest(
              id: '45bd63bb-9811-4f27-bd48-86749548ad01',
            ),
          ),
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final store = AuthSessionStore();
      addTearDown(transport.close);
      addTearDown(currentUserTransport.close);

      await _openSignInFromWelcome(
        tester,
        loginHttpClient: transport,
        authSessionStore: store,
        currentUserHttpClient: currentUserTransport,
      );
      await tester.enterText(
        find.byKey(SignInScreen.emailKey),
        ' ada@example.com ',
      );
      await tester.enterText(find.byKey(SignInScreen.passwordKey), '  Pa ss  ');

      await tester.tap(find.byKey(SignInScreen.signInKey));
      await tester.pump();
      await tester.tap(find.byKey(SignInScreen.signInKey));
      await tester.pump();

      expect(requests, hasLength(1));
      expect(requests.single.method, 'POST');
      expect(
        requests.single.url.toString(),
        'https://nasij.runasp.net/api/v1/auth/login',
      );
      expect(requests.single.headers['content-type'], 'application/json');
      expect(requests.single.headers['accept'], 'application/json, text/plain');
      expect(jsonDecode(requests.single.body), {
        'email': 'ada@example.com',
        'password': '  Pa ss  ',
      });
      expect((jsonDecode(requests.single.body) as Map).keys, [
        'email',
        'password',
      ]);
      expect(store.currentSession, isNull);
      expect(
        tester
            .widget<FilledButton>(find.byKey(SignInScreen.signInKey))
            .onPressed,
        isNull,
      );

      response.complete(
        http.Response(
          jsonEncode({
            'accessToken': 'opaque-token-value',
            'expiresAtUtc': '2099-06-01T12:30:00+03:00',
            'userId': '45bd63bb-9811-4f27-bd48-86749548ad01',
            'name': 'Ada Lovelace',
            'email': 'ada@example.com',
            // This differs from the draft's default Customer role.
            'role': 3,
          }),
          200,
          headers: const {'content-type': 'text/plain'},
        ),
      );
      await tester.pumpAndSettle();

      final session = store.currentSession!;
      expect(session.accessToken, 'opaque-token-value');
      expect(session.expiresAtUtc, DateTime.utc(2099, 6, 1, 9, 30));
      expect(session.userId, '45bd63bb-9811-4f27-bd48-86749548ad01');
      expect(session.name, 'Ada Lovelace');
      expect(session.email, 'ada@example.com');
      expect(session.role, 3);
      expect(requests, hasLength(1));
      expect(currentUserRequests, hasLength(1));
      expect(currentUserRequests.single.method, 'GET');
      expect(
        currentUserRequests.single.url.toString(),
        'https://nasij.runasp.net/api/v1/auth/me',
      );
      expect(
        currentUserRequests.single.headers['authorization'],
        'Bearer opaque-token-value',
      );
      expect(currentUserRequests.single.body, isEmpty);
      expect(find.byType(SignInScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.text('Welcome, Ada Lovelace'), findsOneWidget);
      expect(find.text('Factory / Tailor'), findsOneWidget);
    },
  );

  testWidgets(
    'Login opens Dashboard before /me finishes and rebuilds do not reload it',
    (tester) async {
      _setRegistrationViewport(tester);
      final currentUserResponse = Completer<http.Response>();
      final currentUserRequests = <http.Request>[];
      final loginClient = MockClient((_) async {
        return http.Response(
          jsonEncode(_sessionJsonForWidgetTest),
          200,
          headers: const {'content-type': 'application/json'},
        );
      });
      final currentUserClient = MockClient((request) {
        currentUserRequests.add(request);
        return currentUserResponse.future;
      });
      final sessionStore = AuthSessionStore();
      addTearDown(loginClient.close);
      addTearDown(currentUserClient.close);

      await _openSignInFromWelcome(
        tester,
        loginHttpClient: loginClient,
        authSessionStore: sessionStore,
        currentUserHttpClient: currentUserClient,
      );
      await tester.enterText(
        find.byKey(SignInScreen.emailKey),
        'ada@example.com',
      );
      await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
      await _tapVisible(
        tester,
        find.byKey(SignInScreen.signInKey),
        settle: false,
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.text('Welcome, Ada Lovelace'), findsOneWidget);
      expect(find.text('ada@example.com'), findsOneWidget);
      expect(find.text('Designer'), findsOneWidget);
      expect(currentUserRequests, hasLength(1));

      // The profile request is still pending; rebuilding the destination is
      // intentionally independent from the session-triggered /me request.
      final dashboardState = tester.state<State<DashboardScreen>>(
        find.byType(DashboardScreen),
      );
      // ignore: invalid_use_of_protected_member
      dashboardState.setState(() {});
      await tester.pump();
      expect(currentUserRequests, hasLength(1));

      final profile = _currentUserJsonForWidgetTest()..['name'] = 'Ada Profile';
      profile['email'] = 'profile@example.com';
      profile['role'] = 2;
      currentUserResponse.complete(
        http.Response(
          jsonEncode(profile),
          200,
          headers: const {'content-type': 'text/plain'},
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Welcome, Ada Profile'), findsOneWidget);
      expect(find.text('profile@example.com'), findsOneWidget);
      expect(find.text('Designer'), findsOneWidget);
      expect(currentUserRequests, hasLength(1));
    },
  );

  testWidgets(
    'sign out clears account A and a later Login shows only account B',
    (tester) async {
      _setRegistrationViewport(tester);
      var loginCount = 0;
      final accountIds = [
        '45bd63bb-9811-4f27-bd48-86749548ad99',
        '45bd63bb-9811-4f27-bd48-86749548ad98',
      ];
      final loginClient = MockClient((_) async {
        final index = loginCount++;
        final userName = index == 0 ? 'Account A' : 'Account B';
        final email = index == 0 ? 'a@example.com' : 'b@example.com';
        return http.Response(
          jsonEncode({
            'accessToken': 'token-$userName',
            'expiresAtUtc': '2099-06-01T12:30:00Z',
            'userId': accountIds[index],
            'name': userName,
            'email': email,
            'role': index + 1,
          }),
          200,
          headers: const {'content-type': 'application/json'},
        );
      });
      final currentUserClient = MockClient((request) async {
        final isAccountA =
            request.headers['authorization'] == 'Bearer token-Account A';
        final index = isAccountA ? 0 : 1;
        final name = isAccountA ? 'Account A profile' : 'Account B profile';
        final email = isAccountA
            ? 'a-profile@example.com'
            : 'b-profile@example.com';
        final profile = _currentUserJsonForWidgetTest(id: accountIds[index])
          ..['name'] = name
          ..['email'] = email
          ..['role'] = index + 1;
        return http.Response(
          jsonEncode(profile),
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final sessionStore = AuthSessionStore();
      addTearDown(loginClient.close);
      addTearDown(currentUserClient.close);

      await _openSignInFromWelcome(
        tester,
        loginHttpClient: loginClient,
        authSessionStore: sessionStore,
        currentUserHttpClient: currentUserClient,
      );
      await tester.enterText(
        find.byKey(SignInScreen.emailKey),
        'a@example.com',
      );
      await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
      await _tapVisible(tester, find.byKey(SignInScreen.signInKey));
      expect(find.byType(CustomerHomeScreen), findsOneWidget);

      await _tapVisible(tester, find.byKey(CustomerHomeScreen.menuKey));
      expect(find.byKey(CustomerHomeScreen.accountSheetKey), findsOneWidget);
      expect(find.text('Account A profile'), findsOneWidget);
      expect(find.text('a-profile@example.com'), findsOneWidget);

      await _tapVisible(tester, find.byKey(CustomerHomeScreen.signOutKey));
      expect(sessionStore.currentSession, isNull);
      expect(find.byType(SignInScreen), findsOneWidget);
      expect(
        find.byType(CustomerHomeScreen, skipOffstage: false),
        findsNothing,
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.byType(CustomerHomeScreen, skipOffstage: false),
        findsNothing,
      );
      expect(find.byType(SignInScreen), findsNothing);

      await _tapVisible(tester, find.byKey(CreateScreen.skipKey));
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
      await tester.enterText(
        find.byKey(SignInScreen.emailKey),
        'b@example.com',
      );
      await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
      await _tapVisible(tester, find.byKey(SignInScreen.signInKey));

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.text('Welcome, Account B profile'), findsOneWidget);
      expect(find.text('b-profile@example.com'), findsOneWidget);
      expect(find.text('Account A profile'), findsNothing);
      expect(find.text('a-profile@example.com'), findsNothing);
      expect(loginCount, 2);
    },
  );

  testWidgets('Dashboard keeps session details when profile loading fails', (
    tester,
  ) async {
    _setRegistrationViewport(tester);
    final loginClient = MockClient((_) async {
      return http.Response(
        jsonEncode(_sessionJsonForWidgetTest),
        200,
        headers: const {'content-type': 'application/json'},
      );
    });
    final currentUserClient = MockClient((_) async {
      return http.Response('server unavailable', 503);
    });
    addTearDown(loginClient.close);
    addTearDown(currentUserClient.close);

    await _openSignInFromWelcome(
      tester,
      loginHttpClient: loginClient,
      authSessionStore: AuthSessionStore(),
      currentUserHttpClient: currentUserClient,
    );
    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      'ada@example.com',
    );
    await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
    await _tapVisible(tester, find.byKey(SignInScreen.signInKey));

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Welcome, Ada Lovelace'), findsOneWidget);
    expect(find.text('ada@example.com'), findsOneWidget);
    expect(find.text('Designer'), findsOneWidget);
  });

  testWidgets('401 stays on sign in with the email and a localized message', (
    tester,
  ) async {
    _setRegistrationViewport(tester);
    final transport = MockClient((_) async {
      return http.Response(
        '{"code":"UNDOCUMENTED","errorMessage":"private","statusCode":401}',
        401,
        headers: const {'content-type': 'text/plain'},
      );
    });
    final store = AuthSessionStore();
    addTearDown(transport.close);
    await _openSignInFromWelcome(
      tester,
      loginHttpClient: transport,
      authSessionStore: store,
    );
    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      'ada@example.com',
    );
    await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
    await tester.tap(find.byKey(SignInScreen.signInKey));
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.text('The email or password is incorrect.'), findsOneWidget);
    expect(find.byKey(SignInScreen.credentialsErrorKey), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byKey(SignInScreen.emailKey),
              matching: find.byType(TextField),
            ),
          )
          .controller!
          .text,
      'ada@example.com',
    );
    expect(store.currentSession, isNull);
  });

  testWidgets('server login failure keeps its separate retry message', (
    tester,
  ) async {
    _setRegistrationViewport(tester);
    final transport = MockClient(
      (_) async => http.Response('unavailable', 503),
    );
    final store = AuthSessionStore();
    addTearDown(transport.close);
    await _openSignInFromWelcome(
      tester,
      loginHttpClient: transport,
      authSessionStore: store,
    );
    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      'ada@example.com',
    );
    await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
    await tester.tap(find.byKey(SignInScreen.signInKey));
    await tester.pumpAndSettle();

    expect(
      find.text("We couldn't sign you in. Please try again."),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byKey(SignInScreen.credentialsErrorKey), findsNothing);
  });

  testWidgets(
    'Current User 401 clears only the signed-in session and returns to sign in',
    (tester) async {
      _setRegistrationViewport(tester);
      final loginClient = MockClient((_) async {
        return http.Response(
          jsonEncode(_sessionJsonForWidgetTest),
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final currentUserRequests = <http.Request>[];
      final currentUserClient = MockClient((request) async {
        currentUserRequests.add(request);
        return http.Response(
          'bad body',
          401,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final store = AuthSessionStore();
      addTearDown(loginClient.close);
      addTearDown(currentUserClient.close);

      await _openSignInFromWelcome(
        tester,
        loginHttpClient: loginClient,
        authSessionStore: store,
        currentUserHttpClient: currentUserClient,
      );
      await tester.enterText(
        find.byKey(SignInScreen.emailKey),
        'ada@example.com',
      );
      await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
      await tester.tap(find.byKey(SignInScreen.signInKey));
      await tester.pumpAndSettle();

      expect(currentUserRequests, hasLength(1));
      expect(currentUserRequests.single.method, 'GET');
      expect(store.currentSession, isNull);
      expect(find.byType(SignInScreen), findsOneWidget);
    },
  );

  testWidgets('malformed and expired 200 responses keep sign in active', (
    tester,
  ) async {
    for (final body in [
      '',
      jsonEncode({
        'accessToken': 'opaque',
        'expiresAtUtc': '2000-01-01T00:00:00Z',
        'userId': '45bd63bb-9811-4f27-bd48-86749548ad01',
        'name': 'Ada',
        'email': 'ada@example.com',
        'role': 1,
      }),
    ]) {
      _setRegistrationViewport(tester);
      final transport = MockClient((_) async {
        return http.Response(
          body,
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final store = AuthSessionStore();
      addTearDown(transport.close);
      await _openSignInFromWelcome(
        tester,
        loginHttpClient: transport,
        authSessionStore: store,
      );
      await tester.enterText(
        find.byKey(SignInScreen.emailKey),
        'ada@example.com',
      );
      await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
      await tester.tap(find.byKey(SignInScreen.signInKey));
      await tester.pumpAndSettle();

      expect(find.byType(SignInScreen), findsOneWidget);
      expect(find.byType(WelcomeScreen), findsNothing);
      expect(
        find.text("We couldn't verify the sign-in response. Please try again."),
        findsOneWidget,
      );
      expect(store.currentSession, isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('network failure stays signed out and enables retry', (
    tester,
  ) async {
    _setRegistrationViewport(tester);
    final transport = MockClient((_) async {
      throw http.ClientException('offline');
    });
    final store = AuthSessionStore();
    addTearDown(transport.close);
    await _openSignInFromWelcome(
      tester,
      loginHttpClient: transport,
      authSessionStore: store,
    );
    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      'ada@example.com',
    );
    await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
    await tester.tap(find.byKey(SignInScreen.signInKey));
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(
      find.text("Couldn't connect. Check your connection and try again."),
      findsOneWidget,
    );
    expect(
      tester.widget<FilledButton>(find.byKey(SignInScreen.signInKey)).onPressed,
      isNotNull,
    );
    expect(store.currentSession, isNull);
  });

  testWidgets('late login response after leaving sign in is ignored', (
    tester,
  ) async {
    _setRegistrationViewport(tester);
    final response = Completer<http.Response>();
    final transport = MockClient((_) => response.future);
    final store = AuthSessionStore();
    addTearDown(transport.close);
    await _openSignInFromWelcome(
      tester,
      loginHttpClient: transport,
      authSessionStore: store,
    );
    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      'ada@example.com',
    );
    await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
    await tester.tap(find.byKey(SignInScreen.signInKey));
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    response.complete(
      http.Response(
        jsonEncode({..._sessionJsonForWidgetTest}),
        200,
        headers: const {'content-type': 'text/plain'},
      ),
    );
    await tester.pumpAndSettle();

    expect(store.currentSession, isNull);
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('late login success after editing credentials is ignored', (
    tester,
  ) async {
    _setRegistrationViewport(tester);
    final response = Completer<http.Response>();
    final transport = MockClient((_) => response.future);
    final store = AuthSessionStore();
    addTearDown(transport.close);
    await _openSignInFromWelcome(
      tester,
      loginHttpClient: transport,
      authSessionStore: store,
    );
    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      'ada@example.com',
    );
    await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
    await tester.tap(find.byKey(SignInScreen.signInKey));
    await tester.pump();

    await tester.enterText(
      find.byKey(SignInScreen.passwordKey),
      'corrected-secret',
    );
    response.complete(
      http.Response(
        jsonEncode(_sessionJsonForWidgetTest),
        200,
        headers: const {'content-type': 'text/plain'},
      ),
    );
    await tester.pumpAndSettle();

    expect(store.currentSession, isNull);
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
  });

  testWidgets(
    'registration verification posts returned email and leading-zero code once',
    (tester) async {
      final requests = <http.Request>[];
      final response = Completer<http.Response>();
      final registrationClient = _registrationClientWithReturnedEmail(
        'server-returned@example.com',
      );
      final verifyClient = MockClient((request) {
        requests.add(request);
        return response.future;
      });
      final currentUserRequests = <http.Request>[];
      final currentUserClient = MockClient((request) async {
        currentUserRequests.add(request);
        return http.Response(
          jsonEncode(
            _currentUserJsonForWidgetTest(
              id: '45bd63bb-9811-4f27-bd48-86749548ad01',
            ),
          ),
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final store = AuthSessionStore();
      addTearDown(registrationClient.close);
      addTearDown(verifyClient.close);
      addTearDown(currentUserClient.close);

      await _openVerificationFlow(
        tester,
        verifyEmailHttpClient: verifyClient,
        authSessionStore: store,
        registrationHttpClient: registrationClient,
        currentUserHttpClient: currentUserClient,
      );
      await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '000042');
      await tester.pump();
      await tester.tap(find.byKey(VerifyEmailScreen.verifyKey));
      await tester.pump();
      await tester.tap(find.byKey(VerifyEmailScreen.verifyKey));
      await tester.pump();

      expect(requests, hasLength(1));
      expect(requests.single.method, 'POST');
      expect(
        requests.single.url.toString(),
        'https://nasij.runasp.net/api/v1/auth/verify-email',
      );
      expect(requests.single.headers['content-type'], 'application/json');
      expect(jsonDecode(requests.single.body), {
        'email': 'server-returned@example.com',
        'code': '000042',
      });
      expect((jsonDecode(requests.single.body) as Map).keys, ['email', 'code']);
      expect(store.currentSession, isNull);

      response.complete(
        http.Response(
          jsonEncode({
            'accessToken': 'verified-token',
            'expiresAtUtc': '2099-06-01T12:30:00Z',
            'userId': '45bd63bb-9811-4f27-bd48-86749548ad01',
            'name': 'Ada Lovelace',
            'email': 'server-returned@example.com',
            'role': 2,
          }),
          200,
          headers: const {'content-type': 'text/plain'},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AccountReadyScreen), findsOneWidget);
      expect(requests, hasLength(1));
      expect(store.currentSession!.accessToken, 'verified-token');
      expect(store.currentSession!.email, 'server-returned@example.com');
      expect(store.currentSession!.role, 2);
      expect(currentUserRequests, hasLength(1));
      expect(currentUserRequests.single.method, 'GET');
      expect(
        currentUserRequests.single.headers['authorization'],
        'Bearer verified-token',
      );
      expect(currentUserRequests.single.body, isEmpty);
    },
  );

  testWidgets(
    'registration verification 400 retains code for corrected retry',
    (tester) async {
      final requests = <http.Request>[];
      var call = 0;
      final registrationClient = _registrationClientWithReturnedEmail(
        'server-returned@example.com',
      );
      final verifyClient = MockClient((request) async {
        requests.add(request);
        call++;
        if (call == 1) {
          return http.Response(
            '{"code":"UNDOCUMENTED","errorMessage":"private","statusCode":400}',
            400,
            headers: const {'content-type': 'text/plain'},
          );
        }
        return http.Response(
          jsonEncode(_sessionJsonForWidgetTest),
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final currentUserRequests = <http.Request>[];
      final currentUserClient = MockClient((request) async {
        currentUserRequests.add(request);
        return http.Response(
          jsonEncode(_currentUserJsonForWidgetTest()),
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final store = AuthSessionStore();
      addTearDown(registrationClient.close);
      addTearDown(verifyClient.close);
      addTearDown(currentUserClient.close);

      await _openVerificationFlow(
        tester,
        verifyEmailHttpClient: verifyClient,
        authSessionStore: store,
        registrationHttpClient: registrationClient,
        currentUserHttpClient: currentUserClient,
      );
      await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '000111');
      await tester.pump();
      await tester.tap(find.byKey(VerifyEmailScreen.verifyKey));
      await tester.pumpAndSettle();

      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      expect(store.currentSession, isNull);
      expect(
        find.text(
          'We couldn\'t verify your email. Check the code and try again.',
        ),
        findsOneWidget,
      );
      expect(find.text('private'), findsNothing);

      await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '000222');
      await tester.pump();
      await tester.tap(find.byKey(VerifyEmailScreen.verifyKey));
      await tester.pumpAndSettle();

      expect(requests, hasLength(2));
      expect(jsonDecode(requests[0].body)['code'], '000111');
      expect(jsonDecode(requests[1].body)['code'], '000222');
      expect(find.byType(AccountReadyScreen), findsOneWidget);
      expect(store.currentSession!.accessToken, 'opaque-token-value');
      expect(currentUserRequests, hasLength(1));
    },
  );

  testWidgets(
    'malformed and expired Verify Email success do not authenticate',
    (tester) async {
      final expired = {
        ..._sessionJsonForWidgetTest,
        'expiresAtUtc': '2000-01-01T00:00:00Z',
      };
      for (final body in ['', jsonEncode(expired)]) {
        final registrationClient = _registrationClientWithReturnedEmail(
          'server-returned@example.com',
        );
        final verifyClient = MockClient((_) async {
          return http.Response(
            body,
            200,
            headers: const {'content-type': 'text/plain'},
          );
        });
        final store = AuthSessionStore();
        addTearDown(registrationClient.close);
        addTearDown(verifyClient.close);

        await _openVerificationFlow(
          tester,
          verifyEmailHttpClient: verifyClient,
          authSessionStore: store,
          registrationHttpClient: registrationClient,
        );
        await tester.enterText(
          find.byKey(VerifyEmailScreen.otpKey(0)),
          '000099',
        );
        await tester.pump();
        await tester.tap(find.byKey(VerifyEmailScreen.verifyKey));
        await tester.pumpAndSettle();

        expect(find.byType(VerifyEmailScreen), findsOneWidget);
        expect(find.byType(AccountReadyScreen), findsNothing);
        expect(
          find.text('We couldn\'t verify the response. Please try again.'),
          findsOneWidget,
        );
        expect(store.currentSession, isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets('Verify Email network failure stays on screen for retry', (
    tester,
  ) async {
    final registrationClient = _registrationClientWithReturnedEmail(
      'server-returned@example.com',
    );
    final verifyClient = MockClient((_) async {
      throw http.ClientException('offline');
    });
    final store = AuthSessionStore();
    addTearDown(registrationClient.close);
    addTearDown(verifyClient.close);

    await _openVerificationFlow(
      tester,
      verifyEmailHttpClient: verifyClient,
      authSessionStore: store,
      registrationHttpClient: registrationClient,
    );
    await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '000777');
    await tester.pump();
    await tester.tap(find.byKey(VerifyEmailScreen.verifyKey));
    await tester.pumpAndSettle();

    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    expect(find.byType(AccountReadyScreen), findsNothing);
    expect(
      find.text('Couldn\'t connect. Check your connection and try again.'),
      findsOneWidget,
    );
    expect(store.currentSession, isNull);
  });

  testWidgets('late Verify Email response after leaving is ignored', (
    tester,
  ) async {
    final registrationClient = _registrationClientWithReturnedEmail(
      'server-returned@example.com',
    );
    final response = Completer<http.Response>();
    final verifyClient = MockClient((_) => response.future);
    final store = AuthSessionStore();
    addTearDown(registrationClient.close);
    addTearDown(verifyClient.close);

    await _openVerificationFlow(
      tester,
      verifyEmailHttpClient: verifyClient,
      authSessionStore: store,
      registrationHttpClient: registrationClient,
    );
    await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '000888');
    await tester.pump();
    await tester.tap(find.byKey(VerifyEmailScreen.verifyKey));
    await tester.pump();
    await tester.tap(find.byKey(VerifyEmailScreen.backKey));
    await tester.pumpAndSettle();
    expect(find.byType(VerifyEmailScreen), findsNothing);

    response.complete(
      http.Response(
        jsonEncode(_sessionJsonForWidgetTest),
        200,
        headers: const {'content-type': 'text/plain'},
      ),
    );
    await tester.pumpAndSettle();

    expect(store.currentSession, isNull);
    expect(find.byType(AccountReadyScreen), findsNothing);
  });

  testWidgets(
    'registration Resend button sends once and restarts countdown after 202',
    (tester) async {
      final registrationClient = _registrationClientWithReturnedEmail(
        'server-returned@example.com',
      );
      final requests = <http.Request>[];
      final response = Completer<http.Response>();
      final verifyClient = MockClient((request) {
        requests.add(request);
        return response.future;
      });
      final store = AuthSessionStore();
      addTearDown(registrationClient.close);
      addTearDown(verifyClient.close);

      await _openVerificationFlow(
        tester,
        verifyEmailHttpClient: verifyClient,
        authSessionStore: store,
        registrationHttpClient: registrationClient,
      );

      expect(requests, isEmpty);
      expect(find.text('Resend code in 00:45'), findsOneWidget);
      await tester.pump(const Duration(seconds: 44));
      expect(find.text('Resend code in 00:01'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(VerifyEmailScreen.resendKey), findsOneWidget);

      final resend = tester
          .widget<TextButton>(find.byKey(VerifyEmailScreen.resendKey))
          .onPressed!;
      resend();
      resend();
      await tester.pump();

      expect(requests, hasLength(1));
      final request = requests.single;
      expect(request.method, 'POST');
      expect(
        request.url.toString(),
        'https://nasij.runasp.net/api/v1/auth/resend-verification',
      );
      expect(request.headers['content-type'], 'application/json');
      expect(request.headers['accept'], 'application/json, text/plain');
      expect(jsonDecode(request.body), {
        'email': 'server-returned@example.com',
      });
      expect((jsonDecode(request.body) as Map).keys, ['email']);
      expect(
        tester
            .widget<TextField>(find.byKey(VerifyEmailScreen.otpKey(0)))
            .enabled,
        isNot(false),
      );
      await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '123456');
      await tester.pump();
      expect(
        tester
            .widget<FilledButton>(find.byKey(VerifyEmailScreen.verifyKey))
            .onPressed,
        isNull,
      );

      response.complete(
        http.Response(
          jsonEncode({'message': 'verification email accepted'}),
          202,
          headers: const {'content-type': 'text/plain'},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Verification email sent.'), findsOneWidget);
      expect(find.text('Resend code in 00:45'), findsOneWidget);
      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      expect(find.byType(AccountReadyScreen), findsNothing);
      expect(store.currentSession, isNull);
      expect(requests, hasLength(1));
    },
  );

  testWidgets('late registration resend response after leaving is ignored', (
    tester,
  ) async {
    final registrationClient = _registrationClientWithReturnedEmail(
      'server-returned@example.com',
    );
    final response = Completer<http.Response>();
    var requestCount = 0;
    final verifyClient = MockClient((_) {
      requestCount++;
      return response.future;
    });
    final store = AuthSessionStore();
    addTearDown(registrationClient.close);
    addTearDown(verifyClient.close);

    await _openVerificationFlow(
      tester,
      verifyEmailHttpClient: verifyClient,
      authSessionStore: store,
      registrationHttpClient: registrationClient,
    );
    await tester.pump(const Duration(seconds: 45));
    await tester.tap(find.byKey(VerifyEmailScreen.resendKey));
    await tester.pump();
    expect(requestCount, 1);

    await tester.tap(find.byKey(VerifyEmailScreen.backKey));
    await tester.pumpAndSettle();
    expect(find.byType(VerifyEmailScreen), findsNothing);

    response.complete(
      http.Response(
        jsonEncode({'message': 'accepted'}),
        202,
        headers: const {'content-type': 'text/plain'},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(VerifyEmailScreen), findsNothing);
    expect(find.text('Verification email sent.'), findsNothing);
    expect(find.byType(AccountReadyScreen), findsNothing);
    expect(store.currentSession, isNull);
    expect(requestCount, 1);
  });

  testWidgets(
    'failed registration resend allows manual retry without restarting countdown',
    (tester) async {
      final registrationClient = _registrationClientWithReturnedEmail(
        'server-returned@example.com',
      );
      final requests = <http.Request>[];
      var resendCount = 0;
      final verifyClient = MockClient((request) async {
        requests.add(request);
        resendCount++;
        if (resendCount == 1) return http.Response('unavailable', 503);
        return http.Response(
          jsonEncode({'message': 'accepted'}),
          202,
          headers: const {'content-type': 'text/plain'},
        );
      });
      final store = AuthSessionStore();
      addTearDown(registrationClient.close);
      addTearDown(verifyClient.close);

      await _openVerificationFlow(
        tester,
        verifyEmailHttpClient: verifyClient,
        authSessionStore: store,
        registrationHttpClient: registrationClient,
      );
      expect(requests, isEmpty);
      await tester.pump(const Duration(seconds: 45));
      expect(find.byKey(VerifyEmailScreen.resendKey), findsOneWidget);

      await tester.tap(find.byKey(VerifyEmailScreen.resendKey));
      await tester.pumpAndSettle();
      expect(requests, hasLength(1));
      expect(
        find.text('Couldn\'t resend the verification code. Please try again.'),
        findsOneWidget,
      );
      expect(find.byKey(VerifyEmailScreen.resendKey), findsOneWidget);
      expect(find.text('Resend code in 00:45'), findsNothing);
      expect(find.byType(AccountReadyScreen), findsNothing);
      expect(store.currentSession, isNull);

      await tester.tap(find.byKey(VerifyEmailScreen.resendKey));
      await tester.pumpAndSettle();
      expect(requests, hasLength(2));
      expect(find.text('Verification email sent.'), findsOneWidget);
      expect(find.text('Resend code in 00:45'), findsOneWidget);
      expect(store.currentSession, isNull);
      expect(find.byType(AccountReadyScreen), findsNothing);
    },
  );

  testWidgets(
    'registration posts the latest draft once and opens verification on text/plain 201',
    (tester) async {
      _setRegistrationViewport(tester);
      final response = Completer<http.Response>();
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        return response.future;
      });
      final currentUserRequests = <http.Request>[];
      final currentUserClient = MockClient((request) async {
        currentUserRequests.add(request);
        return http.Response(jsonEncode(_currentUserJsonForWidgetTest()), 200);
      });
      addTearDown(client.close);
      addTearDown(currentUserClient.close);

      await _openPassword(
        tester,
        registrationHttpClient: client,
        currentUserHttpClient: currentUserClient,
      );
      expect(currentUserRequests, isEmpty);

      // Edit every prior step after returning from Password.
      await _tapVisible(tester, find.byKey(RegistrationPasswordScreen.backKey));
      await tester.enterText(
        find.byKey(RegistrationContactScreen.emailKey),
        ' latest@example.com ',
      );
      await tester.enterText(
        find.byKey(RegistrationContactScreen.mobileKey),
        '512345678',
      );
      await _tapVisible(
        tester,
        find.byKey(RegistrationContactScreen.callingCodeKey),
      );
      await _tapVisible(tester, find.byKey(const Key('calling-code-SA')));
      await _tapVisible(tester, find.byKey(RegistrationContactScreen.backKey));
      await tester.enterText(
        find.byKey(RegistrationNameScreen.firstNameKey),
        '  Ada ',
      );
      await tester.enterText(
        find.byKey(RegistrationNameScreen.lastNameKey),
        ' Lovelace  ',
      );
      await _tapVisible(tester, find.byKey(RegistrationNameScreen.continueKey));
      await _tapVisible(
        tester,
        find.byKey(RegistrationContactScreen.changeRoleKey),
      );
      await _tapVisible(tester, find.byKey(ChooseRoleScreen.designerKey));
      await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));
      await tester.enterText(
        find.byKey(RegistrationContactScreen.specializationKey),
        'Fashion design',
      );
      await tester.enterText(
        find.byKey(RegistrationContactScreen.experienceYearsKey),
        '4',
      );
      await _tapVisible(
        tester,
        find.byKey(RegistrationContactScreen.continueKey),
      );

      expect(find.byType(RegistrationPasswordScreen), findsOneWidget);
      await _enterValidRegistrationPasswords(tester);
      final submit = tester
          .widget<FilledButton>(
            find.byKey(RegistrationPasswordScreen.continueKey),
          )
          .onPressed!;
      submit();
      submit();
      await tester.pump();
      await tester.pump();

      expect(requests, hasLength(1));
      final request = requests.single;
      expect(request.method, 'POST');
      expect(request.url.scheme, 'https');
      expect(request.url.host, 'nasij.runasp.net');
      expect(request.url.path, '/api/v1/auth/register');
      expect(request.headers['content-type'], 'application/json');
      expect(jsonDecode(request.body), {
        'name': 'Ada Lovelace',
        'email': 'latest@example.com',
        'phoneNumber': '+966512345678',
        'password': '  Pass w0rd!  ',
        'confirmPassword': '  Pass w0rd!  ',
        'role': 2,
        'customerType': null,
        'preferences': null,
        'specialization': 'Fashion design',
        'bio': null,
        'experienceYears': 4,
        'factoryName': null,
        'country': null,
        'city': null,
        'address': null,
        'productionCapacityPerMonth': null,
      });
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(RegistrationPasswordScreen.continueKey),
            )
            .onPressed,
        isNull,
      );

      response.complete(
        http.Response(
          jsonEncode({
            'id': '89bd63bb-9811-4f27-bd48-86749548ad99',
            'name': 'Ada Lovelace',
            'email': 'latest@example.com',
            'role': 2,
            'accountStatus': 17,
          }),
          201,
          headers: const {'content-type': 'text/plain'},
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      expect(requests, hasLength(1));
      expect(find.byType(RegistrationPasswordScreen), findsNothing);
      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      final verification = tester.widget<VerifyEmailScreen>(
        find.byType(VerifyEmailScreen),
      );
      expect(verification.initialDraft.email, 'latest@example.com');
      expect(
        verification.initialDraft.accountId,
        '89bd63bb-9811-4f27-bd48-86749548ad99',
      );
      expect(verification.initialDraft.password, isEmpty);
      expect(verification.initialDraft.confirmPassword, isEmpty);
      expect(currentUserRequests, isEmpty);
    },
  );

  testWidgets('registration 409 stays on the form with localized conflict', (
    tester,
  ) async {
    _setRegistrationViewport(tester);
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'code': 'DUPLICATE_EMAIL',
          'errorMessage': 'already exists',
          'statusCode': 409,
        }),
        409,
        headers: const {'content-type': 'application/json'},
      );
    });
    addTearDown(client.close);

    await _openPassword(tester, registrationHttpClient: client);
    await _enterValidRegistrationPasswords(tester);
    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.continueKey),
    );

    expect(find.byType(RegistrationPasswordScreen), findsOneWidget);
    expect(find.byType(VerifyEmailScreen), findsNothing);
    expect(
      find.text(
        'This email is already registered. Sign in or use a different email address.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'Customer validation response returns to role choice and retries as Business',
    (tester) async {
      _setRegistrationViewport(tester);
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        if (requests.length == 1) {
          return http.Response(
            '{"code":"validation_error","errors":[{"field":"CustomerType",'
            '"errors":["\'Customer Type\' must not be empty."]}],'
            '"statusCode":400}',
            400,
            headers: const {'content-type': 'text/plain'},
          );
        }
        final payload = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'id': '89bd63bb-9811-4f27-bd48-86749548ad99',
            'name': payload['name'],
            'email': payload['email'],
            'role': payload['role'],
            'accountStatus': 0,
          }),
          201,
          headers: const {'content-type': 'application/json'},
        );
      });
      addTearDown(client.close);

      await _openPassword(tester, registrationHttpClient: client);
      await _enterValidRegistrationPasswords(tester);
      await _tapVisible(
        tester,
        find.byKey(RegistrationPasswordScreen.continueKey),
      );

      expect(requests, hasLength(1));
      expect(jsonDecode(requests.first.body)['role'], 1);
      expect(jsonDecode(requests.first.body)['customerType'], 0);
      expect(find.byType(RegistrationPasswordScreen), findsOneWidget);
      expect(find.byType(VerifyEmailScreen), findsNothing);
      expect(
        find.text('Choose Individual or Business to continue as a customer.'),
        findsOneWidget,
      );
      expect(
        find.byKey(RegistrationPasswordScreen.customerTypeCorrectionKey),
        findsOneWidget,
      );

      await _tapVisible(
        tester,
        find.byKey(RegistrationPasswordScreen.customerTypeCorrectionKey),
      );
      expect(find.byType(ChooseRoleScreen), findsOneWidget);
      await _tapVisible(
        tester,
        find.byKey(ChooseRoleScreen.businessCustomerTypeKey),
      );
      await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));
      expect(find.byType(RegistrationPasswordScreen), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(RegistrationPasswordScreen.continueKey),
      );
      expect(requests, hasLength(2));
      expect(jsonDecode(requests.last.body)['role'], 1);
      expect(jsonDecode(requests.last.body)['customerType'], 1);
      expect(find.byType(VerifyEmailScreen), findsOneWidget);
    },
  );

  testWidgets('unknown registration conflict uses the generic localized copy', (
    tester,
  ) async {
    _setRegistrationViewport(tester);
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'code': 'ACCOUNT_CONFLICT',
          'errorMessage': 'conflict',
          'statusCode': 409,
        }),
        409,
        headers: const {'content-type': 'application/json'},
      );
    });
    addTearDown(client.close);

    await _openPassword(tester, registrationHttpClient: client);
    await _enterValidRegistrationPasswords(tester);
    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.continueKey),
    );

    expect(find.byType(RegistrationPasswordScreen), findsOneWidget);
    expect(find.byType(VerifyEmailScreen), findsNothing);
    expect(
      find.text(
        'An account with these details already exists. Check your details or sign in.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('registration network failure stays on the form', (tester) async {
    _setRegistrationViewport(tester);
    final client = MockClient((_) async {
      throw http.ClientException('offline');
    });
    addTearDown(client.close);

    await _openPassword(tester, registrationHttpClient: client);
    await _enterValidRegistrationPasswords(tester);
    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.continueKey),
    );

    expect(find.byType(RegistrationPasswordScreen), findsOneWidget);
    expect(find.byType(VerifyEmailScreen), findsNothing);
    expect(
      find.text("Couldn't connect. Check your connection and try again."),
      findsOneWidget,
    );
  });

  testWidgets(
    'unreadable registration 201 opens verification with the submitted email',
    (tester) async {
      _setRegistrationViewport(tester);
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        return http.Response(
          '',
          201,
          headers: const {'content-type': 'text/plain'},
        );
      });
      addTearDown(client.close);

      await _openPassword(
        tester,
        registrationHttpClient: client,
        loginHttpClient: client,
      );
      await _enterValidRegistrationPasswords(tester);
      await _tapVisible(
        tester,
        find.byKey(RegistrationPasswordScreen.continueKey),
      );

      expect(
        requests.where(
          (request) => request.url.path == '/api/v1/auth/register',
        ),
        hasLength(1),
      );
      expect(
        requests.where((request) => request.url.path == '/api/v1/auth/login'),
        isEmpty,
      );
      expect(
        requests.where(
          (request) => request.url.path == '/api/v1/auth/resend-verification',
        ),
        isEmpty,
      );
      expect(find.byType(RegistrationPasswordScreen), findsNothing);
      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      final verification = tester.widget<VerifyEmailScreen>(
        find.byType(VerifyEmailScreen),
      );
      expect(verification.initialDraft.email, 'abdel@example.com');
      expect(verification.initialDraft.accountId, isNull);
    },
  );

  testWidgets(
    'string-role 201 opens verification once and OTP continues the flow',
    (tester) async {
      _setRegistrationViewport(tester);
      final sessionStore = AuthSessionStore();
      addTearDown(sessionStore.dispose);
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        switch (request.url.path) {
          case '/api/v1/auth/register':
            final payload = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({
                'id': '89bd63bb-9811-4f27-bd48-86749548ad99',
                'name': payload['name'],
                'email': payload['email'],
                'role': 'Customer',
                'accountStatus': 'Pending',
              }),
              201,
              headers: const {'content-type': 'application/json'},
            );
          case '/api/v1/auth/verify-email':
            return http.Response(
              jsonEncode(_sessionJsonForWidgetTest),
              200,
              headers: const {'content-type': 'text/plain'},
            );
          case '/api/v1/auth/me':
            return http.Response(
              jsonEncode(_currentUserJsonForWidgetTest()),
              200,
              headers: const {'content-type': 'text/plain'},
            );
          default:
            return http.Response('not found', 404);
        }
      });
      addTearDown(client.close);

      await _openPassword(
        tester,
        registrationHttpClient: client,
        loginHttpClient: client,
        verifyEmailHttpClient: client,
        authSessionStore: sessionStore,
        currentUserHttpClient: client,
      );
      await _enterValidRegistrationPasswords(tester);
      await _tapVisible(
        tester,
        find.byKey(RegistrationPasswordScreen.continueKey),
      );

      Iterable<http.Request> requestsTo(String path) =>
          requests.where((request) => request.url.path == path);

      expect(requestsTo('/api/v1/auth/register'), hasLength(1));
      expect(requestsTo('/api/v1/auth/login'), isEmpty);
      expect(requestsTo('/api/v1/auth/resend-verification'), isEmpty);
      expect(requestsTo('/api/v1/auth/verify-email'), isEmpty);
      expect(find.byType(RegistrationPasswordScreen), findsNothing);
      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      final verification = tester.widget<VerifyEmailScreen>(
        find.byType(VerifyEmailScreen),
      );
      expect(verification.initialDraft.email, 'abdel@example.com');
      expect(
        verification.initialDraft.accountId,
        '89bd63bb-9811-4f27-bd48-86749548ad99',
      );
      expect(sessionStore.currentSession, isNull);

      await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '123456');
      await tester.pump();
      await _tapVisible(tester, find.byKey(VerifyEmailScreen.verifyKey));

      expect(requestsTo('/api/v1/auth/verify-email'), hasLength(1));
      expect(find.byType(AccountReadyScreen), findsOneWidget);
      expect(sessionStore.currentSession, isNotNull);
      expect(requestsTo('/api/v1/auth/me'), isNotEmpty);

      await _tapVisible(tester, find.byKey(AccountReadyScreen.continueKey));
      expect(find.byType(DashboardScreen), findsOneWidget);
    },
  );

  for (final entry in _entryPoints) {
    testWidgets('${entry.name} opens Sign in and system back returns', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await entry.open(tester);
      expect(find.byType(SignInScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SignInScreen), findsNothing);
      expect(entry.source, findsOneWidget);
    });
  }

  testWidgets('Sign in and Create account switch without stacking routes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await _openWelcome(tester);
    await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
    await _tapVisible(tester, find.byKey(SignInScreen.createAccountKey));
    expect(find.byType(ChooseRoleScreen), findsOneWidget);
    expect(find.byType(SignInScreen), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);

    await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
    await _tapVisible(tester, find.byKey(SignInScreen.createAccountKey));
    expect(find.byType(ChooseRoleScreen), findsOneWidget);
    expect(find.byType(SignInScreen), findsNothing);
  });

  testWidgets('registration data survives Sign in and Create account switch', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await _openRegistrationName(tester);
    await tester.enterText(
      find.byKey(RegistrationNameScreen.firstNameKey),
      'Abdel',
    );
    await _tapVisible(tester, find.byKey(RegistrationNameScreen.signInKey));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(RegistrationNameScreen), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Abdel'), findsOneWidget);

    await _tapVisible(tester, find.byKey(RegistrationNameScreen.signInKey));
    await _tapVisible(tester, find.byKey(SignInScreen.createAccountKey));
    expect(find.byType(ChooseRoleScreen), findsOneWidget);
    expect(find.byType(SignInScreen), findsNothing);
    expect(find.byType(RegistrationNameScreen), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    await _tapVisible(tester, find.byKey(WelcomeScreen.createAccountKey));
    await _tapVisible(
      tester,
      find.byKey(ChooseRoleScreen.individualCustomerTypeKey),
    );
    await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));
    expect(find.byType(RegistrationNameScreen), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Abdel'), findsOneWidget);
  });

  testWidgets(
    'Account Ready Continue opens Customer Home with the verified session',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final sessionStore = AuthSessionStore();
      await _openAccountReady(tester, authSessionStore: sessionStore);
      await _tapVisible(tester, find.byKey(AccountReadyScreen.continueKey));

      expect(find.byType(CustomerHomeScreen), findsOneWidget);
      expect(sessionStore.currentSession, isNotNull);
      expect(
        find.byType(AccountReadyScreen, skipOffstage: false),
        findsNothing,
      );
      expect(find.byType(VerifyEmailScreen, skipOffstage: false), findsNothing);
      expect(
        find.byType(RegistrationPasswordScreen, skipOffstage: false),
        findsNothing,
      );
      expect(
        find.byType(RegistrationContactScreen, skipOffstage: false),
        findsNothing,
      );
      expect(
        find.byType(RegistrationNameScreen, skipOffstage: false),
        findsNothing,
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(CustomerHomeScreen), findsOneWidget);
      expect(find.byType(AccountReadyScreen), findsNothing);
      expect(find.byType(VerifyEmailScreen), findsNothing);
      expect(find.byType(RegistrationPasswordScreen), findsNothing);
      expect(find.byType(RegistrationContactScreen), findsNothing);
      expect(find.byType(RegistrationNameScreen), findsNothing);
    },
  );

  testWidgets('Account Ready Go to home ignores a second tap', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await _openAccountReady(tester);
    final goHome = tester.widget<FilledButton>(
      find.byKey(AccountReadyScreen.continueKey),
    );
    goHome.onPressed!();
    goHome.onPressed!();
    await tester.pumpAndSettle();

    expect(find.byType(CustomerHomeScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(CustomerHomeScreen), findsOneWidget);
  });

  testWidgets(
    'Customer Home sign out then Create account starts a fresh flow',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await _openAccountReady(tester);
      await _tapVisible(tester, find.byKey(AccountReadyScreen.continueKey));
      await _tapVisible(tester, find.byKey(CustomerHomeScreen.menuKey));
      await _tapVisible(tester, find.byKey(CustomerHomeScreen.signOutKey));
      await _tapVisible(tester, find.byKey(SignInScreen.createAccountKey));

      expect(find.byType(ChooseRoleScreen), findsOneWidget);
      expect(find.byType(SignInScreen, skipOffstage: false), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ChooseRoleScreen), findsNothing);
      expect(find.byType(SignInScreen), findsOneWidget);

      await _tapVisible(tester, find.byKey(SignInScreen.createAccountKey));
      await _tapVisible(
        tester,
        find.byKey(ChooseRoleScreen.individualCustomerTypeKey),
      );
      await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));
      expect(find.byType(RegistrationNameScreen), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Abdel'), findsNothing);

      final firstName = tester.widget<TextFormField>(
        find.byKey(RegistrationNameScreen.firstNameKey),
      );
      final lastName = tester.widget<TextFormField>(
        find.byKey(RegistrationNameScreen.lastNameKey),
      );
      expect(firstName.controller!.text, isEmpty);
      expect(lastName.controller!.text, isEmpty);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(RegistrationNameScreen), findsNothing);
      expect(find.byType(SignInScreen), findsOneWidget);
    },
  );

  testWidgets(
    'Sign in Forgot password prefills and every back path returns to Sign in',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await _openWelcome(tester);
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
      await tester.enterText(
        find.byKey(SignInScreen.emailKey),
        ' alex@example.com ',
      );
      await tester.pump();

      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      final emailField = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(ForgotPasswordScreen.emailKey),
          matching: find.byType(TextField),
        ),
      );
      expect(emailField.controller!.text, 'alex@example.com');
      expect(find.byType(SignInScreen, skipOffstage: false), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ForgotPasswordScreen), findsNothing);
      expect(find.byType(SignInScreen, skipOffstage: false), findsOneWidget);

      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.backKey));
      expect(find.byType(ForgotPasswordScreen), findsNothing);
      expect(find.byType(SignInScreen, skipOffstage: false), findsOneWidget);

      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      await _tapVisible(
        tester,
        find.byKey(ForgotPasswordScreen.backToSignInKey),
      );
      expect(find.byType(ForgotPasswordScreen), findsNothing);
      expect(find.byType(SignInScreen, skipOffstage: false), findsOneWidget);
    },
  );

  testWidgets(
    'Sign in recovery opens verify code and every back path stays in flow',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const email = 'alex@example.com';
      var recoveryRequests = 0;
      await _openWelcome(
        tester,
        requestRecoveryCode: (_) async {
          recoveryRequests++;
        },
      );
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
      await tester.enterText(find.byKey(SignInScreen.emailKey), ' $email ');
      await tester.pump();
      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      expect(
        tester
            .widget<TextFormField>(find.byKey(ForgotPasswordScreen.emailKey))
            .controller!
            .text,
        email,
      );

      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
      expect(recoveryRequests, 1);
      expect(
        find.byType(RecoveryVerifyCodeScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.text(email), findsOneWidget);
      expect(
        find.byType(ForgotPasswordScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byType(SignInScreen, skipOffstage: false), findsOneWidget);

      await _tapVisible(tester, find.byKey(RecoveryVerifyCodeScreen.backKey));
      expect(find.byType(RecoveryVerifyCodeScreen), findsNothing);
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byKey(ForgotPasswordScreen.emailKey))
            .controller!
            .text,
        email,
      );

      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
      expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(RecoveryVerifyCodeScreen.otpKey(0)))
            .controller!
            .text,
        isEmpty,
      );
      expect(find.textContaining('Resend code in'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(RecoveryVerifyCodeScreen), findsNothing);
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);

      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
      await _tapVisible(
        tester,
        find.byKey(RecoveryVerifyCodeScreen.editEmailKey),
      );
      expect(find.byType(RecoveryVerifyCodeScreen), findsNothing);
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);

      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
      await _tapVisible(
        tester,
        find.byKey(RecoveryVerifyCodeScreen.backToSignInKey),
      );
      expect(find.byType(RecoveryVerifyCodeScreen), findsNothing);
      expect(
        find.byType(ForgotPasswordScreen, skipOffstage: false),
        findsNothing,
      );
      expect(find.byType(SignInScreen, skipOffstage: false), findsOneWidget);
    },
  );

  testWidgets(
    "invalid OTP stays on verification; corrected OTP opens New Password only after 200",
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final requests = <http.Request>[];
      var verifyCount = 0;
      final client = MockClient((request) async {
        requests.add(request);
        verifyCount++;
        if (verifyCount == 1) {
          return http.Response(jsonEncode({'code': 'INVALID_OTP'}), 400);
        }
        return http.Response(
          jsonEncode({
            'ticket': 'verified-ticket',
            'ticketExpiresAtUtc': '2099-06-01T12:30:00Z',
          }),
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });
      addTearDown(client.close);

      await _openWelcome(tester, resetPasswordHttpClient: client);
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
      await tester.enterText(
        find.byKey(SignInScreen.emailKey),
        'alex@example.com',
      );
      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      await tester.enterText(
        find.byKey(ForgotPasswordScreen.emailKey),
        'alex@example.com',
      );
      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
      await tester.enterText(
        find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
        '123456',
      );
      await tester.pump();
      await _tapVisible(tester, find.byKey(RecoveryVerifyCodeScreen.verifyKey));

      expect(requests, hasLength(1));
      expect(jsonDecode(requests.single.body), {
        'email': 'alex@example.com',
        'code': '123456',
      });
      expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
      expect(find.byType(NewPasswordScreen), findsNothing);
      expect(
        find.text('That code is incorrect. Check it and try again.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
        '000042',
      );
      await tester.pump();
      final verify = tester
          .widget<FilledButton>(find.byKey(RecoveryVerifyCodeScreen.verifyKey))
          .onPressed!;
      verify();
      verify();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(requests, hasLength(2));
      expect(jsonDecode(requests.last.body), {
        'email': 'alex@example.com',
        'code': '000042',
      });
      expect(find.byType(NewPasswordScreen), findsOneWidget);
      expect(
        find.byType(RecoveryVerifyCodeScreen, skipOffstage: false),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'verification pending blocks duplicates and late results after back',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final response = Completer<http.Response>();
      var verifyCount = 0;
      final client = MockClient((request) {
        if (request.url == ResetPasswordApiClient.verifyEndpoint) {
          verifyCount++;
          return response.future;
        }
        throw StateError('Unexpected recovery request');
      });
      addTearDown(client.close);

      await _openWelcome(tester, resetPasswordHttpClient: client);
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
      await tester.enterText(
        find.byKey(SignInScreen.emailKey),
        'alex@example.com',
      );
      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      await tester.enterText(
        find.byKey(ForgotPasswordScreen.emailKey),
        'alex@example.com',
      );
      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
      await tester.enterText(
        find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
        '123456',
      );
      await tester.pump();
      final verify = tester
          .widget<FilledButton>(find.byKey(RecoveryVerifyCodeScreen.verifyKey))
          .onPressed!;
      verify();
      verify();
      await tester.pump();
      expect(verifyCount, 1);
      expect(find.byType(NewPasswordScreen), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await _tapVisible(tester, find.byKey(RecoveryVerifyCodeScreen.backKey));
      await tester.pumpAndSettle();
      response.complete(
        http.Response(
          jsonEncode({
            'ticket': 'late-ticket',
            'ticketExpiresAtUtc': '2099-06-01T12:30:00Z',
          }),
          200,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NewPasswordScreen), findsNothing);
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(verifyCount, 1);
    },
  );

  testWidgets(
    'reset uses verified ticket, discards LoginResponse, then returns to sign in',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final requests = <http.Request>[];
      final store = AuthSessionStore();
      final currentUserRequests = <http.Request>[];
      final currentUserClient = MockClient((request) async {
        currentUserRequests.add(request);
        return http.Response(jsonEncode(_currentUserJsonForWidgetTest()), 200);
      });
      final client = MockClient((request) async {
        requests.add(request);
        if (request.url == ResetPasswordApiClient.verifyEndpoint) {
          return http.Response(
            jsonEncode({
              'ticket': 'verified-ticket',
              'ticketExpiresAtUtc': '2099-06-01T12:30:00Z',
            }),
            200,
            headers: const {'content-type': 'text/plain'},
          );
        }
        return http.Response(
          jsonEncode(_sessionJsonForWidgetTest),
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });
      addTearDown(client.close);
      addTearDown(currentUserClient.close);

      await _openWelcome(
        tester,
        resetPasswordHttpClient: client,
        authSessionStore: store,
        currentUserHttpClient: currentUserClient,
      );
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
      await tester.enterText(
        find.byKey(SignInScreen.emailKey),
        'recover@example.com',
      );
      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      await tester.enterText(
        find.byKey(ForgotPasswordScreen.emailKey),
        'recover@example.com',
      );
      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
      await tester.enterText(
        find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
        '000042',
      );
      await tester.pump();
      await _tapVisible(tester, find.byKey(RecoveryVerifyCodeScreen.verifyKey));
      expect(find.byType(NewPasswordScreen), findsOneWidget);
      expect(requests, hasLength(1));

      const password = 'NewPass123!';
      await tester.enterText(
        find.byKey(NewPasswordScreen.passwordKey),
        password,
      );
      await tester.enterText(
        find.byKey(NewPasswordScreen.confirmPasswordKey),
        password,
      );
      await _tapVisible(tester, find.byKey(NewPasswordScreen.updateKey));
      expect(requests, hasLength(2));
      expect(requests.last.url, ResetPasswordApiClient.endpoint);
      expect(jsonDecode(requests.last.body), {
        'email': 'recover@example.com',
        'ticket': 'verified-ticket',
        'newPassword': password,
        'confirmPassword': password,
      });
      expect((jsonDecode(requests.last.body) as Map).keys, [
        'email',
        'ticket',
        'newPassword',
        'confirmPassword',
      ]);
      expect(find.byType(PasswordUpdatedScreen), findsOneWidget);
      expect(store.currentSession, isNull);
      expect(currentUserRequests, isEmpty);

      await _tapVisible(
        tester,
        find.byKey(PasswordUpdatedScreen.backToSignInKey),
      );
      expect(find.byType(SignInScreen), findsOneWidget);
      expect(store.currentSession, isNull);
      expect(currentUserRequests, isEmpty);
    },
  );

  testWidgets('resending invalidates a pending OTP verification result', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final verification = Completer<http.Response>();
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url == ResetPasswordApiClient.verifyEndpoint) {
        return verification.future;
      }
      if (request.url == ResetPasswordApiClient.requestCodeEndpoint) {
        return http.Response(jsonEncode({'message': 'accepted'}), 202);
      }
      throw StateError('Unexpected recovery endpoint');
    });
    addTearDown(client.close);

    await _openWelcome(
      tester,
      resetPasswordHttpClient: client,
      requestRecoveryCode: null,
    );
    await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      'resend@example.com',
    );
    await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
    await tester.enterText(
      find.byKey(ForgotPasswordScreen.emailKey),
      'resend@example.com',
    );
    await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
    expect(requests, hasLength(1));
    expect(requests.single.url, ResetPasswordApiClient.requestCodeEndpoint);
    await tester.enterText(
      find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
      '123456',
    );
    await tester.pump();
    await _tapVisible(tester, find.byKey(RecoveryVerifyCodeScreen.verifyKey));
    expect(requests, hasLength(2));

    await tester.pump(const Duration(seconds: 46));
    await tester.tap(find.byKey(RecoveryVerifyCodeScreen.resendKey));
    await tester.pumpAndSettle();
    expect(requests, hasLength(3));
    expect(requests.last.url, ResetPasswordApiClient.requestCodeEndpoint);
    expect(jsonDecode(requests.last.body), {'email': 'resend@example.com'});
    expect(find.text('resend@example.com'), findsOneWidget);

    verification.complete(
      http.Response(
        jsonEncode({
          'ticket': 'stale-ticket',
          'ticketExpiresAtUtc': '2099-06-01T12:30:00Z',
        }),
        200,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
    expect(find.byType(NewPasswordScreen), findsNothing);
    expect(requests, hasLength(3));
  });

  testWidgets('expired verified ticket returns to OTP before reset is sent', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    var now = DateTime.utc(2026, 12, 3);
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      return http.Response(
        jsonEncode({
          'ticket': 'short-lived-ticket',
          'ticketExpiresAtUtc': now
              .add(const Duration(minutes: 1))
              .toIso8601String(),
        }),
        200,
      );
    });
    final apiClient = ResetPasswordApiClient(
      httpClient: client,
      clock: () => now,
    );
    addTearDown(client.close);

    await _openWelcome(tester, resetPasswordApiClient: apiClient);
    await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      'recover@example.com',
    );
    await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
    await tester.enterText(
      find.byKey(ForgotPasswordScreen.emailKey),
      'recover@example.com',
    );
    await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
    await tester.enterText(
      find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
      '123456',
    );
    await tester.pump();
    await _tapVisible(tester, find.byKey(RecoveryVerifyCodeScreen.verifyKey));
    expect(find.byType(NewPasswordScreen), findsOneWidget);
    expect(requests, hasLength(1));

    now = now.add(const Duration(minutes: 2));
    await tester.enterText(
      find.byKey(NewPasswordScreen.passwordKey),
      'NewPass123!',
    );
    await tester.enterText(
      find.byKey(NewPasswordScreen.confirmPasswordKey),
      'NewPass123!',
    );
    await _tapVisible(tester, find.byKey(NewPasswordScreen.updateKey));
    expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
    expect(find.byType(NewPasswordScreen), findsNothing);
    expect(
      find.text(
        'Your recovery session expired. Request a new code to continue.',
      ),
      findsOneWidget,
    );
    expect(requests, hasLength(1));
    expect(find.text('recover@example.com'), findsOneWidget);
  });

  testWidgets(
    'failed reset stays on New Password and back requires a fresh ticket',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final requests = <http.Request>[];
      var verificationCount = 0;
      var resetCount = 0;
      final client = MockClient((request) async {
        requests.add(request);
        if (request.url == ResetPasswordApiClient.verifyEndpoint) {
          verificationCount++;
          return http.Response(
            jsonEncode({
              'ticket': verificationCount == 1
                  ? 'first-ticket'
                  : 'fresh-ticket',
              'ticketExpiresAtUtc': '2099-06-01T12:30:00Z',
            }),
            200,
          );
        }
        resetCount++;
        if (resetCount == 1) {
          return http.Response(jsonEncode({'code': 'PASSWORD_POLICY'}), 400);
        }
        return http.Response(jsonEncode(_sessionJsonForWidgetTest), 200);
      });
      addTearDown(client.close);

      await _openWelcome(tester, resetPasswordHttpClient: client);
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
      await tester.enterText(
        find.byKey(SignInScreen.emailKey),
        'recover@example.com',
      );
      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      await tester.enterText(
        find.byKey(ForgotPasswordScreen.emailKey),
        'recover@example.com',
      );
      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
      await tester.enterText(
        find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
        '000042',
      );
      await tester.pump();
      await _tapVisible(tester, find.byKey(RecoveryVerifyCodeScreen.verifyKey));

      await tester.enterText(
        find.byKey(NewPasswordScreen.passwordKey),
        'NewPass123!',
      );
      await tester.enterText(
        find.byKey(NewPasswordScreen.confirmPasswordKey),
        'NewPass123!',
      );
      await _tapVisible(tester, find.byKey(NewPasswordScreen.updateKey));
      expect(find.byType(NewPasswordScreen), findsOneWidget);
      expect(find.byType(RecoveryVerifyCodeScreen), findsNothing);
      expect(find.byType(PasswordUpdatedScreen), findsNothing);
      expect(
        find.text(
          "We couldn't complete the password reset. Check the recovery details and try again.",
        ),
        findsOneWidget,
      );
      expect(jsonDecode(requests.last.body)['ticket'], 'first-ticket');

      await _tapVisible(tester, find.byKey(NewPasswordScreen.backKey));
      expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
      await _tapVisible(tester, find.byKey(RecoveryVerifyCodeScreen.verifyKey));
      expect(verificationCount, 2);
      expect(find.byType(NewPasswordScreen), findsOneWidget);
      await tester.enterText(
        find.byKey(NewPasswordScreen.passwordKey),
        'NewPass123!',
      );
      await tester.enterText(
        find.byKey(NewPasswordScreen.confirmPasswordKey),
        'NewPass123!',
      );
      await _tapVisible(tester, find.byKey(NewPasswordScreen.updateKey));
      expect(find.byType(PasswordUpdatedScreen), findsOneWidget);
      expect(jsonDecode(requests.last.body)['ticket'], 'fresh-ticket');
      expect(resetCount, 2);
    },
  );

  testWidgets('expired OTP and malformed verification stay on OTP screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    var verifyCount = 0;
    final client = MockClient((request) async {
      verifyCount++;
      if (verifyCount == 1) {
        return http.Response(jsonEncode({'errorCode': 'OTP_EXPIRED'}), 400);
      }
      return http.Response(
        '{not-json',
        200,
        headers: const {'content-type': 'text/plain'},
      );
    });
    addTearDown(client.close);

    await _openWelcome(tester, resetPasswordHttpClient: client);
    await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      'alex@example.com',
    );
    await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
    await tester.enterText(
      find.byKey(ForgotPasswordScreen.emailKey),
      'alex@example.com',
    );
    await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
    await tester.enterText(
      find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
      '123456',
    );
    await tester.pump();
    await _tapVisible(tester, find.byKey(RecoveryVerifyCodeScreen.verifyKey));
    expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
    expect(find.byType(NewPasswordScreen), findsNothing);
    expect(
      find.text('That code has expired. Request a new code and try again.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(RecoveryVerifyCodeScreen.verifyKey));
    await tester.pumpAndSettle();
    expect(verifyCount, 2);
    expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
    expect(find.byType(NewPasswordScreen), findsNothing);
  });
  testWidgets(
    'production Forgot password posts the trimmed email once and waits for 202 before Frame 14',
    (tester) async {
      _setRegistrationViewport(tester);
      final response = Completer<http.Response>();
      final requests = <http.Request>[];
      final client = MockClient((request) {
        requests.add(request);
        return response.future;
      });
      addTearDown(client.close);

      await _openWelcome(
        tester,
        resetPasswordHttpClient: client,
        requestRecoveryCode: null,
      );
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
      await tester.enterText(
        find.byKey(SignInScreen.emailKey),
        'recovery@example.com',
      );
      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      await tester.enterText(
        find.byKey(ForgotPasswordScreen.emailKey),
        '  recovery@example.com  ',
      );

      final send = tester.widget<FilledButton>(
        find.byKey(ForgotPasswordScreen.sendCodeKey),
      );
      send.onPressed!();
      send.onPressed!();
      await tester.pump();

      expect(requests, hasLength(1));
      final request = requests.single;
      expect(request.method, 'POST');
      expect(
        request.url.toString(),
        'https://nasij.runasp.net/api/v1/auth/forgot-password',
      );
      expect(request.headers['content-type'], 'application/json');
      expect(jsonDecode(request.body), {'email': 'recovery@example.com'});
      expect((jsonDecode(request.body) as Map).keys, ['email']);
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(find.byType(RecoveryVerifyCodeScreen), findsNothing);

      response.complete(
        http.Response(
          jsonEncode({'message': 'recovery email accepted'}),
          202,
          headers: const {'content-type': 'text/plain'},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
      expect(
        find.byType(ForgotPasswordScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.text('recovery@example.com'), findsOneWidget);
      expect(requests, hasLength(1));
    },
  );

  testWidgets(
    'Forgot password failure keeps the email, reports it and retries into Frame 14 once',
    (tester) async {
      _setRegistrationViewport(tester);
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        if (requests.length == 1) {
          return http.Response(
            '{"message":"rejected"}',
            503,
            headers: const {'content-type': 'text/plain'},
          );
        }
        return http.Response(
          jsonEncode({'message': 'accepted'}),
          202,
          headers: const {'content-type': 'text/plain'},
        );
      });
      addTearDown(client.close);

      await _openWelcome(
        tester,
        resetPasswordHttpClient: client,
        requestRecoveryCode: null,
      );
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      await tester.enterText(
        find.byKey(ForgotPasswordScreen.emailKey),
        'retry@example.com',
      );
      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));

      expect(requests, hasLength(1));
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(find.byType(RecoveryVerifyCodeScreen), findsNothing);
      expect(
        find.text('Could not request a recovery code. Please try again.'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextFormField>(find.byKey(ForgotPasswordScreen.emailKey))
            .controller!
            .text,
        'retry@example.com',
      );
      expect(
        tester
            .widget<FilledButton>(find.byKey(ForgotPasswordScreen.sendCodeKey))
            .onPressed,
        isNotNull,
      );

      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));

      expect(requests, hasLength(2));
      expect(jsonDecode(requests.last.body), {'email': 'retry@example.com'});
      expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
      expect(find.text('retry@example.com'), findsOneWidget);
    },
  );

  testWidgets(
    'Frame 14 resend posts the recovery email and restarts the countdown only after 202',
    (tester) async {
      _setRegistrationViewport(tester);
      final requests = <http.Request>[];
      var recoveryCall = 0;
      final client = MockClient((request) async {
        requests.add(request);
        recoveryCall++;
        if (recoveryCall == 1) {
          return http.Response(
            jsonEncode({'message': 'accepted'}),
            202,
            headers: const {'content-type': 'text/plain'},
          );
        }
        if (recoveryCall == 2) {
          return http.Response(
            '{"message":"rejected"}',
            503,
            headers: const {'content-type': 'text/plain'},
          );
        }
        return http.Response(
          jsonEncode({'message': 'accepted again'}),
          202,
          headers: const {'content-type': 'text/plain'},
        );
      });
      addTearDown(client.close);

      await _openWelcome(
        tester,
        resetPasswordHttpClient: client,
        requestRecoveryCode: null,
      );
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      await tester.enterText(
        find.byKey(ForgotPasswordScreen.emailKey),
        'resend@example.com',
      );
      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
      expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
      expect(requests, hasLength(1));

      await tester.enterText(
        find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
        '123456',
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 45));
      expect(find.byKey(RecoveryVerifyCodeScreen.resendKey), findsOneWidget);

      final resend = tester
          .widget<TextButton>(find.byKey(RecoveryVerifyCodeScreen.resendKey))
          .onPressed!;
      resend();
      resend();
      await tester.pump();
      expect(requests, hasLength(2));

      await tester.pumpAndSettle();
      expect(
        find.text('Could not request a recovery code. Please try again.'),
        findsOneWidget,
      );
      expect(find.byKey(RecoveryVerifyCodeScreen.resendKey), findsOneWidget);
      expect(find.text('Resend code in 00:45'), findsNothing);
      expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);

      await tester.tap(find.byKey(RecoveryVerifyCodeScreen.resendKey));
      await tester.pumpAndSettle();

      expect(requests, hasLength(3));
      for (final request in requests) {
        expect(
          request.url.toString(),
          'https://nasij.runasp.net/api/v1/auth/forgot-password',
        );
        expect(jsonDecode(request.body), {'email': 'resend@example.com'});
      }
      expect(find.text('Resend code in 00:45'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(RecoveryVerifyCodeScreen.otpKey(0)))
            .controller!
            .text,
        isEmpty,
      );
      expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
    },
  );

  testWidgets(
    'late Forgot password success after leaving the screen does not open Frame 14',
    (tester) async {
      _setRegistrationViewport(tester);
      final response = Completer<http.Response>();
      final requests = <http.Request>[];
      final client = MockClient((request) {
        requests.add(request);
        return response.future;
      });
      addTearDown(client.close);

      await _openWelcome(
        tester,
        resetPasswordHttpClient: client,
        requestRecoveryCode: null,
      );
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      await tester.enterText(
        find.byKey(ForgotPasswordScreen.emailKey),
        'late@example.com',
      );
      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
      expect(requests, hasLength(1));

      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.backKey));
      expect(find.byType(ForgotPasswordScreen), findsNothing);
      expect(find.byType(SignInScreen), findsOneWidget);

      response.complete(
        http.Response(
          jsonEncode({'message': 'accepted'}),
          202,
          headers: const {'content-type': 'text/plain'},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RecoveryVerifyCodeScreen), findsNothing);
      expect(find.byType(ForgotPasswordScreen), findsNothing);
      expect(find.byType(SignInScreen), findsOneWidget);
      expect(requests, hasLength(1));
    },
  );

  testWidgets('late Forgot password success after editing email is ignored', (
    tester,
  ) async {
    _setRegistrationViewport(tester);
    final response = Completer<http.Response>();
    final requests = <http.Request>[];
    final client = MockClient((request) {
      requests.add(request);
      return response.future;
    });
    addTearDown(client.close);

    await _openWelcome(
      tester,
      resetPasswordHttpClient: client,
      requestRecoveryCode: null,
    );
    await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
    await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
    await tester.enterText(
      find.byKey(ForgotPasswordScreen.emailKey),
      'old@example.com',
    );
    await tester.tap(find.byKey(ForgotPasswordScreen.sendCodeKey));
    await tester.pump();
    expect(requests, hasLength(1));

    await tester.enterText(
      find.byKey(ForgotPasswordScreen.emailKey),
      'edited@example.com',
    );
    response.complete(
      http.Response(
        jsonEncode({'message': 'accepted'}),
        202,
        headers: const {'content-type': 'text/plain'},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    expect(find.byType(RecoveryVerifyCodeScreen), findsNothing);
    expect(requests, hasLength(1));
  });

  testWidgets(
    'late Frame 14 resend success after leaving does not restart the countdown',
    (tester) async {
      _setRegistrationViewport(tester);
      final resendResponse = Completer<http.Response>();
      final requests = <http.Request>[];
      final client = MockClient((request) {
        requests.add(request);
        if (requests.length == 1) {
          return Future.value(
            http.Response(
              jsonEncode({'message': 'accepted'}),
              202,
              headers: const {'content-type': 'text/plain'},
            ),
          );
        }
        return resendResponse.future;
      });
      addTearDown(client.close);

      await _openWelcome(
        tester,
        resetPasswordHttpClient: client,
        requestRecoveryCode: null,
      );
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      await tester.enterText(
        find.byKey(ForgotPasswordScreen.emailKey),
        'late-resend@example.com',
      );
      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
      await tester.pump(const Duration(seconds: 45));
      expect(find.byKey(RecoveryVerifyCodeScreen.resendKey), findsOneWidget);

      await tester.tap(find.byKey(RecoveryVerifyCodeScreen.resendKey));
      await tester.pump();
      expect(requests, hasLength(2));

      await tester.tap(find.byKey(RecoveryVerifyCodeScreen.backKey));
      await tester.pumpAndSettle();
      expect(find.byType(RecoveryVerifyCodeScreen), findsNothing);
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);

      resendResponse.complete(
        http.Response(
          jsonEncode({'message': 'accepted'}),
          202,
          headers: const {'content-type': 'text/plain'},
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(RecoveryVerifyCodeScreen), findsNothing);
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(requests, hasLength(2));
    },
  );
}
