import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/controllers/otp_code_controller.dart';
import 'package:nasij/features/auth/password_recovery/screens/recovery_verify_code_screen.dart';
import 'package:nasij/features/onboarding/widgets/nasij_header_logo.dart';
import 'package:nasij/l10n/app_localizations.dart';

Future<void> _pumpScreen(
  WidgetTester tester, {
  OtpCodeController? controller,
  String email = 'alex@example.com',
  Locale locale = const Locale('en'),
  Size size = const Size(390, 844),
  double topInset = 44,
  double bottomInset = 0,
  double textScale = 1,
  Future<void> Function(String)? onCodeSubmitted,
  Future<bool> Function()? onResendRequest,
  VoidCallback? onBack,
  VoidCallback? onEditEmail,
  VoidCallback? onBackToSignIn,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          padding: EdgeInsets.only(top: topInset),
          viewInsets: EdgeInsets.only(bottom: bottomInset),
          textScaler: TextScaler.linear(textScale),
        ),
        child: RecoveryVerifyCodeScreen(
          initialEmail: email,
          controller: controller,
          onCodeSubmitted: onCodeSubmitted,
          onResendRequest: onResendRequest,
          onBack: onBack,
          onEditEmail: onEditEmail,
          onBackToSignIn: onBackToSignIn,
        ),
      ),
    ),
  );
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

TextField _field(WidgetTester tester, int index) => tester.widget<TextField>(
  find.byKey(RecoveryVerifyCodeScreen.otpKey(index)),
);

void _expectClose(double actual, double expected, String label) {
  expect(
    actual,
    closeTo(expected, 2),
    reason: '$label: expected $expected, got $actual',
  );
}

List<Rect> _otpBoxRects(WidgetTester tester) {
  final decorators = find.byType(InputDecorator);
  expect(decorators, findsNWidgets(6));
  return [for (var i = 0; i < 6; i++) tester.getRect(decorators.at(i))];
}

void main() {
  setUpAll(() async {
    final loader = FontLoader('Inter')
      ..addFont(
        rootBundle.load('assets/fonts/Inter-VariableFont_opsz,wght.ttf'),
      );
    await loader.load();
  });

  testWidgets('Frame 14 geometry matches the 390x844 target', (tester) async {
    _setViewport(tester, const Size(390, 844));
    final controller = OtpCodeController();
    addTearDown(controller.dispose);
    await _pumpScreen(tester, controller: controller);
    await tester.pump();

    Rect rect(Key key) => tester.getRect(find.byKey(key));

    final header = rect(RecoveryVerifyCodeScreen.headerKey);
    _expectClose(header.left, 0, 'header x');
    _expectClose(header.top, 44, 'header y');
    _expectClose(header.width, 390, 'header width');
    _expectClose(header.height, 56, 'header height');

    final back = rect(RecoveryVerifyCodeScreen.backKey);
    _expectClose(back.left, 16, 'back x');
    _expectClose(back.top, 52, 'back y');
    _expectClose(back.width, 48, 'back width');
    _expectClose(back.height, 48, 'back height');

    final logo = tester.getRect(find.byType(NasijHeaderLogo));
    _expectClose(logo.left, 151.88, 'logo x');
    _expectClose(logo.width, 86.24, 'logo width');

    final pill = rect(RecoveryVerifyCodeScreen.pillKey);
    _expectClose(pill.left, 128, 'pill x');
    _expectClose(pill.top, 246, 'pill y');
    _expectClose(pill.width, 134, 'pill width');
    _expectClose(pill.height, 28, 'pill height');

    final envelope = rect(RecoveryVerifyCodeScreen.envelopeKey);
    _expectClose(envelope.left, 100, 'envelope box x');
    _expectClose(envelope.top, 78, 'envelope box y');
    _expectClose(envelope.width, 190, 'envelope box width');
    _expectClose(envelope.height, 190, 'envelope box height');
    expect(
      find.ancestor(
        of: find.byKey(RecoveryVerifyCodeScreen.envelopeKey),
        matching: find.byType(IgnorePointer),
      ),
      findsWidgets,
    );

    final title = rect(RecoveryVerifyCodeScreen.titleKey);
    _expectClose(title.left, 24, 'title x');
    _expectClose(title.top, 304, 'title y');
    _expectClose(title.width, 342, 'title width');
    _expectClose(title.height, 34, 'title height');

    final subtitle = rect(RecoveryVerifyCodeScreen.subtitleKey);
    _expectClose(subtitle.left, 24, 'subtitle x');
    _expectClose(subtitle.top, 354, 'subtitle y');
    _expectClose(subtitle.width, 342, 'subtitle width');
    _expectClose(subtitle.height, 48, 'subtitle height');

    final email = rect(RecoveryVerifyCodeScreen.emailRowKey);
    _expectClose(email.left, 24, 'email row x');
    _expectClose(email.top, 426, 'email row y');
    _expectClose(email.width, 342, 'email row width');
    _expectClose(email.height, 48, 'email row height');

    final otpRow = rect(RecoveryVerifyCodeScreen.otpRowKey);
    _expectClose(otpRow.left, 24, 'otp row x');
    _expectClose(otpRow.top, 506, 'otp row y');
    _expectClose(otpRow.width, 342, 'otp row width');
    _expectClose(otpRow.height, 56, 'otp row height');

    const expectedBoxWidth = (342 - 5 * 8) / 6;
    final boxes = _otpBoxRects(tester);
    for (var i = 0; i < boxes.length; i++) {
      _expectClose(boxes[i].left, 24 + i * (expectedBoxWidth + 8), 'box $i x');
      _expectClose(boxes[i].top, 506, 'box $i y');
      _expectClose(boxes[i].width, expectedBoxWidth, 'box $i width');
      _expectClose(boxes[i].height, 56, 'box $i height');
      if (i > 0) {
        _expectClose(boxes[i].left - boxes[i - 1].right, 8, 'box $i gap');
      }
    }

    final resendArea = rect(RecoveryVerifyCodeScreen.resendAreaKey);
    _expectClose(resendArea.left, 24, 'resend area x');
    _expectClose(resendArea.top, 590, 'resend area y');
    _expectClose(resendArea.width, 342, 'resend area width');
    _expectClose(resendArea.height, 20, 'resend area height');

    final button = rect(RecoveryVerifyCodeScreen.verifyKey);
    _expectClose(button.left, 24, 'button x');
    _expectClose(button.top, 700, 'button y');
    _expectClose(button.width, 342, 'button width');
    _expectClose(button.height, 56, 'button height');

    final backToSignIn = rect(RecoveryVerifyCodeScreen.backToSignInKey);
    _expectClose(backToSignIn.left, 24, 'back to sign in x');
    _expectClose(backToSignIn.top, 764, 'back to sign in y');
    _expectClose(backToSignIn.width, 342, 'back to sign in width');
    _expectClose(backToSignIn.height, 48, 'back to sign in height');

    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('alex@example.com'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('typing advances focus, paste fills boxes and backspace works', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    final controller = OtpCodeController();
    addTearDown(controller.dispose);
    await _pumpScreen(tester, controller: controller);
    await tester.pump();

    await tester.enterText(find.byKey(RecoveryVerifyCodeScreen.otpKey(0)), '1');
    await tester.pump();
    expect(_field(tester, 0).controller!.text, '1');
    expect(_field(tester, 1).focusNode!.hasFocus, isTrue);

    await tester.enterText(
      find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
      '123456',
    );
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      expect(_field(tester, i).controller!.text, '${i + 1}');
    }

    await tester.tap(find.byKey(RecoveryVerifyCodeScreen.otpKey(5)));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(_field(tester, 5).controller!.text, '');
    expect(_field(tester, 5).focusNode!.hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(_field(tester, 4).controller!.text, '');
    expect(_field(tester, 4).focusNode!.hasFocus, isTrue);
    controller.dispose();
  });

  testWidgets('verify button stays solid and blocks incomplete codes', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    final submitted = <String>[];
    final controller = OtpCodeController();
    addTearDown(controller.dispose);
    await _pumpScreen(
      tester,
      controller: controller,
      onCodeSubmitted: (code) async => submitted.add(code),
    );
    await tester.pump();

    FilledButton button = tester.widget<FilledButton>(
      find.byKey(RecoveryVerifyCodeScreen.verifyKey),
    );
    expect(button.onPressed, isNotNull);
    expect(
      button.style!.backgroundColor!.resolve(const {}),
      const Color(0xFF164B3F),
    );
    expect(
      button.style!.foregroundColor!.resolve(const {}),
      const Color(0xFFF7F5F0),
    );

    await tester.ensureVisible(find.byKey(RecoveryVerifyCodeScreen.verifyKey));
    await tester.pump();
    await tester.tap(find.byKey(RecoveryVerifyCodeScreen.verifyKey));
    await tester.pump();
    expect(submitted, isEmpty);

    await tester.enterText(
      find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
      '123456',
    );
    await tester.pump();
    button = tester.widget<FilledButton>(
      find.byKey(RecoveryVerifyCodeScreen.verifyKey),
    );
    expect(button.onPressed, isNotNull);

    await tester.tap(find.byKey(RecoveryVerifyCodeScreen.verifyKey));
    await tester.pump();
    expect(submitted, ['123456']);
    controller.dispose();
  });

  testWidgets('resend countdown clears the code and restarts', (tester) async {
    _setViewport(tester, const Size(390, 844));
    final controller = OtpCodeController(
      resendSeconds: 1,
      resendRequest: () async => true,
    );
    addTearDown(controller.dispose);
    await _pumpScreen(tester, controller: controller);
    await tester.pump();

    expect(find.text('Resend code in 00:01'), findsOneWidget);
    await tester.enterText(
      find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
      '123456',
    );
    await tester.pump();

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.byKey(RecoveryVerifyCodeScreen.resendKey), findsOneWidget);

    await tester.tap(find.byKey(RecoveryVerifyCodeScreen.resendKey));
    await tester.pump();
    expect(find.text('Resend code in 00:01'), findsOneWidget);
    expect(_field(tester, 0).controller!.text, '');
    controller.dispose();
  });

  testWidgets('owned countdown is cancelled when the screen is disposed', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    await _pumpScreen(tester);
    await tester.pump();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('back and edit callbacks are wired independently', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    var backCalls = 0;
    var editCalls = 0;
    var signInCalls = 0;
    await _pumpScreen(
      tester,
      onBack: () => backCalls++,
      onEditEmail: () => editCalls++,
      onBackToSignIn: () => signInCalls++,
    );
    await tester.pump();

    await tester.tap(find.byKey(RecoveryVerifyCodeScreen.backKey));
    await tester.pump();
    await tester.tap(find.byKey(RecoveryVerifyCodeScreen.editEmailKey));
    await tester.pump();
    await tester.tap(find.byKey(RecoveryVerifyCodeScreen.backToSignInKey));
    await tester.pump();

    expect(backCalls, 1);
    expect(editCalls, 1);
    expect(signInCalls, 1);
  });

  testWidgets('small Arabic layout with keyboard keeps controls reachable', (
    tester,
  ) async {
    const size = Size(320, 568);
    _setViewport(tester, size);
    await _pumpScreen(
      tester,
      locale: const Locale('ar'),
      size: size,
      bottomInset: 280,
      textScale: 1.3,
    );
    await tester.pump();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(RecoveryVerifyCodeScreen)),
    )!;
    expect(find.text(l10n.passwordResetPill), findsOneWidget);
    expect(find.text(l10n.recoveryVerifyTitle), findsOneWidget);
    expect(find.text(l10n.verifyCodeAction), findsOneWidget);
    expect(find.text(l10n.backToSignIn), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(RecoveryVerifyCodeScreen))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);

    final firstBox = tester.getRect(
      find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
    );
    expect(firstBox.width, lessThan(50));
    _expectClose(firstBox.height, 56, 'narrow otp height');

    await tester.ensureVisible(find.byKey(RecoveryVerifyCodeScreen.verifyKey));
    await tester.pump();
    final button = tester.getRect(
      find.byKey(RecoveryVerifyCodeScreen.verifyKey),
    );
    expect(button.top, greaterThanOrEqualTo(-2));
    expect(button.bottom, lessThanOrEqualTo(size.height + 2));
    expect(tester.takeException(), isNull);
  });
}
