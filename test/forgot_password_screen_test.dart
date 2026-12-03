import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/password_recovery/screens/forgot_password_screen.dart';
import 'package:nasij/features/onboarding/widgets/nasij_background_glows.dart';
import 'package:nasij/features/onboarding/widgets/nasij_header_logo.dart';
import 'package:nasij/l10n/app_localizations.dart';

Widget _app({
  Locale locale = const Locale('en'),
  String initialEmail = '',
  VoidCallback? onBack,
  Future<void> Function(String email, bool Function() isRequestCurrent)?
  onSendCode,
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
      child: ForgotPasswordScreen(
        initialEmail: initialEmail,
        onBack: onBack,
        onSendCode: onSendCode,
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
  testWidgets('forgot password matches the 390 reference layout', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    _expectRect(
      tester,
      ForgotPasswordScreen.backKey,
      const Rect.fromLTWH(16, 52, 48, 48),
    );
    _expectRect(
      tester,
      ForgotPasswordScreen.illustrationKey,
      const Rect.fromLTWH(115.5, 126.5, 159, 159),
    );
    _expectRect(
      tester,
      ForgotPasswordScreen.titleKey,
      const Rect.fromLTWH(24, 312, 342, 34),
    );
    _expectRect(
      tester,
      ForgotPasswordScreen.subtitleKey,
      const Rect.fromLTWH(24, 362, 342, 48),
    );
    _expectRect(
      tester,
      ForgotPasswordScreen.emailLabelKey,
      const Rect.fromLTWH(24, 450, 342, 20),
    );
    _expectRect(
      tester,
      ForgotPasswordScreen.emailKey,
      const Rect.fromLTWH(24, 478, 342, 56),
    );
    _expectRect(
      tester,
      ForgotPasswordScreen.sendCodeKey,
      const Rect.fromLTWH(24, 700, 342, 56),
    );
    _expectRect(
      tester,
      ForgotPasswordScreen.backToSignInKey,
      const Rect.fromLTWH(24, 764, 342, 48),
    );

    final logo = tester.getRect(find.byType(NasijHeaderLogo));
    expect(logo.left, closeTo(151.88, 2));
    expect(logo.bottom, closeTo(83.13, 2));

    final illustration = tester.widget<Image>(
      find.byKey(ForgotPasswordScreen.illustrationKey),
    );
    expect(illustration.fit, BoxFit.cover);
    expect(
      illustration.image,
      isA<AssetImage>().having(
        (image) => image.assetName,
        'assetName',
        'assets/icons/forgot_password_padlock.png',
      ),
    );

    expect(find.byType(NasijBackgroundGlows), findsOneWidget);
    expect(find.byKey(NasijBackgroundGlows.upperKey), findsOneWidget);
    expect(find.byKey(NasijBackgroundGlows.lowerKey), findsOneWidget);
    expect(find.text('Reset your password.'), findsOneWidget);
    expect(
      find.text('Enter the email linked\nto your account.'),
      findsOneWidget,
    );
    expect(find.text('Send code'), findsOneWidget);
    expect(find.text('Back to sign in'), findsOneWidget);
  });

  testWidgets('forgot password prefills and configures the email field', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(_app(initialEmail: 'alex@example.com'));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(ForgotPasswordScreen.emailKey),
        matching: find.byType(TextField),
      ),
    );
    expect(field.controller!.text, 'alex@example.com');
    expect(field.keyboardType, TextInputType.emailAddress);
    expect(field.autofillHints, contains(AutofillHints.email));
    expect(field.textInputAction, TextInputAction.done);
    expect(field.textDirection, TextDirection.ltr);
  });

  testWidgets('forgot password validates email and submits once', (
    tester,
  ) async {
    _setViewport(tester);
    var calls = 0;
    String? submittedEmail;
    await tester.pumpWidget(
      _app(
        onSendCode: (email, _) async {
          calls++;
          submittedEmail = email;
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ForgotPasswordScreen.sendCodeKey));
    await tester.pump();
    expect(find.text('Email is required'), findsOneWidget);
    expect(calls, 0);

    await tester.enterText(
      find.byKey(ForgotPasswordScreen.emailKey),
      'not-an-email',
    );
    await tester.tap(find.byKey(ForgotPasswordScreen.sendCodeKey));
    await tester.pump();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(calls, 0);

    await tester.enterText(
      find.byKey(ForgotPasswordScreen.emailKey),
      ' alex@example.com ',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(submittedEmail, 'alex@example.com');
  });

  testWidgets('forgot password prevents double submission while pending', (
    tester,
  ) async {
    _setViewport(tester);
    final completer = Completer<void>();
    var calls = 0;
    await tester.pumpWidget(
      _app(
        initialEmail: 'alex@example.com',
        onSendCode: (_, _) {
          calls++;
          return completer.future;
        },
      ),
    );
    await tester.pumpAndSettle();

    final sendCode = find.byKey(ForgotPasswordScreen.sendCodeKey);
    await tester.tap(sendCode);
    await tester.pump();
    await tester.tap(sendCode);
    await tester.pump();
    expect(calls, 1);

    final button = tester.widget<FilledButton>(sendCode);
    final background = button.style!.backgroundColor!.resolve({
      WidgetState.disabled,
    });
    expect(background, const Color(0xFF164B3F));

    completer.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('forgot password back controls invoke the back action', (
    tester,
  ) async {
    _setViewport(tester);
    var backCalls = 0;
    await tester.pumpWidget(_app(onBack: () => backCalls++));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ForgotPasswordScreen.backKey));
    await tester.pump();
    await tester.tap(find.byKey(ForgotPasswordScreen.backToSignInKey));
    await tester.pump();
    expect(backCalls, 2);
  });

  testWidgets('forgot password renders Arabic RTL copy', (tester) async {
    _setViewport(tester);
    await tester.pumpWidget(_app(locale: const Locale('ar')));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(ForgotPasswordScreen)),
    )!;
    expect(find.text(l10n.forgotPasswordTitle), findsOneWidget);
    expect(
      find.text(
        '${l10n.forgotPasswordSubtitleLine1}\n'
        '${l10n.forgotPasswordSubtitleLine2}',
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.sendCode), findsOneWidget);
    expect(find.text(l10n.backToSignIn), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(ForgotPasswordScreen))),
      TextDirection.rtl,
    );
  });
}
