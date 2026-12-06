import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/sign_in/services/login_api_client.dart';
import 'package:nasij/features/auth/sign_in/screens/sign_in_screen.dart';
import 'package:nasij/features/onboarding/widgets/nasij_background_glows.dart';
import 'package:nasij/features/onboarding/widgets/nasij_header_logo.dart';
import 'package:nasij/l10n/app_localizations.dart';

Widget _app({
  Locale locale = const Locale('en'),
  Future<void> Function(
    String email,
    String password,
    bool Function() isRequestCurrent,
  )?
  onSignIn,
  ValueChanged<String>? onForgotPassword,
  VoidCallback? onCreateAccount,
  Size size = const Size(390, 844),
  double topInset = 44,
  double bottomInset = 0,
  double keyboardInset = 0,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: MediaQuery(
      data: MediaQueryData(
        size: size,
        padding: EdgeInsets.only(top: topInset, bottom: bottomInset),
        viewInsets: EdgeInsets.only(bottom: keyboardInset),
      ),
      child: SignInScreen(
        onSignIn: onSignIn,
        onForgotPassword: onForgotPassword,
        onCreateAccount: onCreateAccount,
      ),
    ),
  );
}

void _setViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _expectRect(
  WidgetTester tester,
  Key key,
  Rect expected, {
  double tolerance = 2,
}) {
  final rect = tester.getRect(find.byKey(key));
  expect(rect.left, closeTo(expected.left, tolerance), reason: '$key left');
  expect(rect.top, closeTo(expected.top, tolerance), reason: '$key top');
  expect(rect.width, closeTo(expected.width, tolerance), reason: '$key width');
  expect(
    rect.height,
    closeTo(expected.height, tolerance),
    reason: '$key height',
  );
}

void main() {
  testWidgets('sign in matches the 390 reference layout with 44 top inset', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    _expectRect(
      tester,
      SignInScreen.illustrationKey,
      const Rect.fromLTWH(88, 93, 214, 214),
    );
    _expectRect(
      tester,
      SignInScreen.titleKey,
      const Rect.fromLTWH(24, 288, 342, 34),
    );
    _expectRect(
      tester,
      SignInScreen.subtitleKey,
      const Rect.fromLTWH(24, 334, 342, 24),
    );
    _expectRect(
      tester,
      SignInScreen.emailKey,
      const Rect.fromLTWH(24, 416, 342, 56),
    );
    _expectRect(
      tester,
      SignInScreen.passwordKey,
      const Rect.fromLTWH(24, 524, 342, 56),
    );
    _expectRect(
      tester,
      SignInScreen.forgotPasswordKey,
      const Rect.fromLTWH(218, 592, 148, 48),
    );
    _expectRect(
      tester,
      SignInScreen.signInKey,
      const Rect.fromLTWH(24, 700, 342, 56),
    );
    _expectRect(
      tester,
      SignInScreen.createAccountKey,
      const Rect.fromLTWH(24, 764, 342, 48),
    );

    final logo = tester.getRect(find.byType(NasijHeaderLogo));
    expect(logo.left, closeTo(151.88, 2));
    expect(logo.bottom, closeTo(83.13, 2));

    final illustration = tester.widget<Image>(
      find.byKey(SignInScreen.illustrationKey),
    );
    expect(illustration.fit, BoxFit.cover);
    expect(
      illustration.image,
      isA<AssetImage>().having(
        (image) => image.assetName,
        'assetName',
        'assets/images/onboarding_sign_in_rack_mannequin.png',
      ),
    );

    expect(find.byType(NasijBackgroundGlows), findsOneWidget);
    expect(find.byKey(NasijBackgroundGlows.upperKey), findsOneWidget);
    expect(find.byKey(NasijBackgroundGlows.lowerKey), findsOneWidget);
    expect(find.text('Welcome back.'), findsOneWidget);
    expect(find.text('Pick up where your ideas left off.'), findsOneWidget);
  });

  testWidgets('sign in validates fields and submits trimmed email once', (
    tester,
  ) async {
    _setViewport(tester);
    var calls = 0;
    String? submittedEmail;
    String? submittedPassword;
    await tester.pumpWidget(
      _app(
        onSignIn: (email, password, _) async {
          calls++;
          submittedEmail = email;
          submittedPassword = password;
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(SignInScreen.signInKey));
    await tester.pump();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(SignInScreen.emailKey),
        matching: find.text('Email is required'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(SignInScreen.passwordKey),
        matching: find.text('Password is required'),
      ),
      findsOneWidget,
    );
    expect(calls, 0);

    await tester.enterText(find.byKey(SignInScreen.emailKey), 'not-an-email');
    await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
    await tester.tap(find.byKey(SignInScreen.signInKey));
    await tester.pump();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(calls, 0);

    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      ' alex@example.com ',
    );
    await tester.tap(find.byKey(SignInScreen.signInKey));
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(submittedEmail, 'alex@example.com');
    expect(submittedPassword, 'secret');
  });

  testWidgets('401 credentials error is localized and clears when corrected', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(
      _app(
        locale: const Locale('ar'),
        onSignIn: (_, _, _) async {
          throw const LoginApiException(LoginFailureKind.unauthorized);
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(SignInScreen.emailKey), 'a@example.com');
    await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
    await tester.tap(find.byKey(SignInScreen.signInKey));
    await tester.pumpAndSettle();

    expect(
      find.text('البريد الإلكتروني أو كلمة المرور غير صحيحة.'),
      findsOneWidget,
    );
    expect(
      Directionality.of(
        tester.element(find.byKey(SignInScreen.credentialsErrorKey)),
      ),
      TextDirection.rtl,
    );

    await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret2');
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byKey(SignInScreen.credentialsErrorKey), findsNothing);
  });

  testWidgets('late sign-in error is ignored after an input changes', (
    tester,
  ) async {
    _setViewport(tester);
    final response = Completer<void>();
    await tester.pumpWidget(_app(onSignIn: (_, _, _) => response.future));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(SignInScreen.emailKey), 'a@example.com');
    await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');
    await tester.tap(find.byKey(SignInScreen.signInKey));
    await tester.pump();

    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      'new@example.com',
    );
    response.completeError(
      const LoginApiException(LoginFailureKind.unauthorized),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(SignInScreen.credentialsErrorKey), findsNothing);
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
      'new@example.com',
    );
  });

  testWidgets('sign in password visibility and links work', (tester) async {
    _setViewport(tester);
    var forgotCalls = 0;
    String? forgotEmail;
    var createCalls = 0;
    await tester.pumpWidget(
      _app(
        onForgotPassword: (email) {
          forgotCalls++;
          forgotEmail = email;
        },
        onCreateAccount: () => createCalls++,
      ),
    );
    await tester.pumpAndSettle();

    TextField passwordField() => tester.widget<TextField>(
      find.descendant(
        of: find.byKey(SignInScreen.passwordKey),
        matching: find.byType(TextField),
      ),
    );

    expect(passwordField().obscureText, isTrue);
    await tester.tap(find.byKey(SignInScreen.showPasswordKey));
    await tester.pump();
    expect(passwordField().obscureText, isFalse);

    final emailField = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(SignInScreen.emailKey),
        matching: find.byType(TextField),
      ),
    );
    expect(emailField.textDirection, TextDirection.ltr);

    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      ' alex@example.com ',
    );
    await tester.tap(find.byKey(SignInScreen.forgotPasswordKey));
    await tester.pump();
    await tester.tap(find.byKey(SignInScreen.createAccountKey));
    await tester.pump();
    expect(forgotCalls, 1);
    expect(forgotEmail, 'alex@example.com');
    expect(createCalls, 1);
  });

  testWidgets('sign in prevents double submission while pending', (
    tester,
  ) async {
    _setViewport(tester);
    final completer = Completer<void>();
    var calls = 0;
    await tester.pumpWidget(
      _app(
        onSignIn: (email, password, _) {
          calls++;
          return completer.future;
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(SignInScreen.emailKey),
      'alex@example.com',
    );
    await tester.enterText(find.byKey(SignInScreen.passwordKey), 'secret');

    await tester.tap(find.byKey(SignInScreen.signInKey));
    await tester.pump();
    await tester.tap(find.byKey(SignInScreen.signInKey));
    await tester.pump();
    expect(calls, 1);

    completer.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('sign in renders Arabic RTL and stays usable at 320x568', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        locale: const Locale('ar'),
        size: const Size(320, 568),
        topInset: 24,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('مرحبًا بعودتك.'), findsOneWidget);
    expect(find.text('تابع من حيث توقفت أفكارك.'), findsOneWidget);
    expect(find.text('هل نسيت كلمة المرور؟'), findsOneWidget);
    expect(find.text('جديد في NASIJ؟ أنشئ حسابًا'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(SignInScreen))),
      TextDirection.rtl,
    );
    expect(find.byKey(SignInScreen.signInKey), findsOneWidget);
    expect(find.byKey(SignInScreen.createAccountKey), findsOneWidget);
  });

  testWidgets('sign in errors remain usable at 320x568 with keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(size: const Size(320, 568), topInset: 24, keyboardInset: 240),
    );
    await tester.pumpAndSettle();

    final signIn = find.byKey(SignInScreen.signInKey);
    await tester.ensureVisible(signIn);
    await tester.pumpAndSettle();
    await tester.tap(signIn);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    await tester.ensureVisible(signIn);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
