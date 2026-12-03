import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/registration/controllers/verify_email_controller.dart';
import 'package:nasij/features/auth/registration/models/choose_role_option.dart';
import 'package:nasij/features/auth/registration/models/registration_draft.dart';
import 'package:nasij/features/auth/registration/screens/verify_email_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

Future<void> _pumpScreen(
  WidgetTester tester, {
  VerifyEmailController? controller,
  RegistrationDraft draft = const RegistrationDraft(
    role: ChooseRoleOption.customer,
    email: 'alex@example.com',
  ),
  Locale locale = const Locale('en'),
  Size size = const Size(390, 844),
  double bottomInset = 0,
  ValueChanged<String>? onVerified,
  Future<bool> Function(String)? onVerifyRequest,
  Future<bool> Function()? onResendRequest,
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
          padding: const EdgeInsets.only(top: 44),
          viewInsets: EdgeInsets.only(bottom: bottomInset),
        ),
        child: VerifyEmailScreen(
          initialDraft: draft,
          controller: controller,
          onVerified: onVerified,
          onVerifyRequest: onVerifyRequest,
          onResendRequest: onResendRequest,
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

TextField _field(WidgetTester tester, int index) =>
    tester.widget<TextField>(find.byKey(VerifyEmailScreen.otpKey(index)));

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
  testWidgets('Frame 10 geometry matches the 390x844 target', (tester) async {
    _setViewport(tester, const Size(390, 844));
    final controller = VerifyEmailController();
    addTearDown(controller.dispose);
    await _pumpScreen(tester, controller: controller);
    await tester.pump();

    Rect rect(Key key) => tester.getRect(find.byKey(key));

    final header = rect(VerifyEmailScreen.headerKey);
    _expectClose(header.left, 0, 'header x');
    _expectClose(header.top, 44, 'header y');
    _expectClose(header.width, 390, 'header width');
    _expectClose(header.height, 56, 'header height');

    final envelope = rect(VerifyEmailScreen.envelopeKey);
    _expectClose(envelope.left, 100, 'envelope box x');
    _expectClose(envelope.top, 102, 'envelope box y');
    _expectClose(envelope.width, 190, 'envelope box width');
    _expectClose(envelope.height, 190, 'envelope box height');

    final title = rect(VerifyEmailScreen.titleKey);
    _expectClose(title.left, 24, 'title x');
    _expectClose(title.top, 304, 'title y');
    _expectClose(title.width, 342, 'title width');
    _expectClose(title.height, 34, 'title height');

    final subtitle = rect(VerifyEmailScreen.subtitleKey);
    _expectClose(subtitle.left, 24, 'subtitle x');
    _expectClose(subtitle.top, 354, 'subtitle y');
    _expectClose(subtitle.width, 342, 'subtitle width');
    _expectClose(subtitle.height, 48, 'subtitle height');

    final email = rect(VerifyEmailScreen.emailRowKey);
    _expectClose(email.left, 24, 'email row x');
    _expectClose(email.top, 426, 'email row y');
    _expectClose(email.width, 342, 'email row width');
    _expectClose(email.height, 48, 'email row height');

    final otpRow = rect(VerifyEmailScreen.otpRowKey);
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

    final resendArea = rect(VerifyEmailScreen.resendAreaKey);
    _expectClose(resendArea.left, 24, 'resend area x');
    _expectClose(resendArea.top, 590, 'resend area y');
    _expectClose(resendArea.width, 342, 'resend area width');
    _expectClose(resendArea.height, 20, 'resend area height');

    final resendText = rect(VerifyEmailScreen.resendTextKey);
    _expectClose(resendText.top, 590, 'resend text y');
    _expectClose(resendText.height, 20, 'resend text height');
    _expectClose(
      resendText.center.dx,
      resendArea.center.dx,
      'resend text center x',
    );

    final button = rect(VerifyEmailScreen.verifyKey);
    _expectClose(button.left, 24, 'button x');
    _expectClose(button.top, 700, 'button y');
    _expectClose(button.width, 342, 'button width');
    _expectClose(button.height, 56, 'button height');
    _expectClose(844 - button.bottom, 88, 'button bottom gap');

    controller.dispose();
  });

  testWidgets('otp boxes keep 56px height when empty, partial and full', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    final controller = VerifyEmailController();
    addTearDown(controller.dispose);
    await _pumpScreen(tester, controller: controller);
    await tester.pump();

    final empty = _otpBoxRects(tester);
    for (final box in empty) {
      _expectClose(box.height, 56, 'empty box height');
    }

    await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '12');
    await tester.pump();
    final partial = _otpBoxRects(tester);
    for (var i = 0; i < partial.length; i++) {
      _expectClose(partial[i].left, empty[i].left, 'partial box $i x');
      _expectClose(partial[i].top, empty[i].top, 'partial box $i y');
      _expectClose(partial[i].width, empty[i].width, 'partial box $i width');
      _expectClose(partial[i].height, 56, 'partial box $i height');
    }

    await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '123456');
    await tester.pump();
    final full = _otpBoxRects(tester);
    for (var i = 0; i < full.length; i++) {
      _expectClose(full[i].left, empty[i].left, 'full box $i x');
      _expectClose(full[i].top, empty[i].top, 'full box $i y');
      _expectClose(full[i].width, empty[i].width, 'full box $i width');
      _expectClose(full[i].height, 56, 'full box $i height');
    }

    controller.dispose();
  });

  testWidgets('typing advances focus and paste fills every box', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    final controller = VerifyEmailController();
    addTearDown(controller.dispose);
    await _pumpScreen(tester, controller: controller);
    await tester.pump();

    await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '1');
    await tester.pump();
    expect(_field(tester, 0).controller!.text, '1');
    expect(_field(tester, 1).focusNode!.hasFocus, isTrue);

    await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '123456');
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      expect(_field(tester, i).controller!.text, '${i + 1}');
    }
    controller.dispose();
  });

  testWidgets('solid verify button blocks taps until six digits are entered', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    final verified = <String>[];
    final controller = VerifyEmailController(
      verifyRequest: (_) async => true,
      onVerified: verified.add,
    );
    addTearDown(controller.dispose);
    await _pumpScreen(tester, controller: controller, onVerified: verified.add);
    await tester.pump();

    FilledButton button = tester.widget<FilledButton>(
      find.byKey(VerifyEmailScreen.verifyKey),
    );
    expect(button.onPressed, isNull);
    expect(
      button.style!.backgroundColor!.resolve(const {WidgetState.disabled}),
      const Color(0xFF164B3F),
    );
    expect(
      button.style!.foregroundColor!.resolve(const {WidgetState.disabled}),
      const Color(0xFFF7F5F0),
    );

    await tester.ensureVisible(find.byKey(VerifyEmailScreen.verifyKey));
    await tester.pump();
    await tester.tap(find.byKey(VerifyEmailScreen.verifyKey));
    await tester.pump();
    expect(verified, isEmpty);

    await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '123456');
    await tester.pump();
    button = tester.widget<FilledButton>(
      find.byKey(VerifyEmailScreen.verifyKey),
    );
    expect(button.onPressed, isNotNull);

    await tester.tap(find.byKey(VerifyEmailScreen.verifyKey));
    await tester.pump();
    expect(verified, ['123456']);
    controller.dispose();
  });

  testWidgets('resend appears at zero, clears the code and restarts timer', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    final controller = VerifyEmailController(
      resendSeconds: 1,
      resendRequest: () async => true,
    );
    addTearDown(controller.dispose);
    await _pumpScreen(tester, controller: controller);
    await tester.pump();

    expect(find.text('Resend code in 00:01'), findsOneWidget);
    await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '123456');
    await tester.pump();

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    final action = tester.getRect(find.byKey(VerifyEmailScreen.resendKey));
    _expectClose(action.top, 590, 'resend action y');
    _expectClose(action.height, 20, 'resend action height');

    await tester.tap(find.byKey(VerifyEmailScreen.resendKey));
    await tester.pump();
    expect(find.text('Resend code in 00:01'), findsOneWidget);
    final countdown = tester.getRect(
      find.byKey(VerifyEmailScreen.resendTextKey),
    );
    _expectClose(countdown.top, 590, 'countdown y');
    _expectClose(countdown.height, 20, 'countdown height');
    expect(_field(tester, 0).controller!.text, '');
    controller.dispose();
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
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('تحقق من بريدك الإلكتروني.'), findsOneWidget);
    expect(find.byKey(VerifyEmailScreen.envelopeKey), findsOneWidget);
    final firstBox = tester.getRect(find.byKey(VerifyEmailScreen.otpKey(0)));
    expect(firstBox.width, lessThan(50));
    _expectClose(firstBox.height, 56, 'narrow otp height');

    await tester.ensureVisible(find.byKey(VerifyEmailScreen.verifyKey));
    await tester.pump();
    final button = tester.getRect(find.byKey(VerifyEmailScreen.verifyKey));
    expect(button.top, greaterThanOrEqualTo(-2));
    expect(button.bottom, lessThanOrEqualTo(size.height + 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic RTL keeps OTP wire order and leading zeros', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    String? submittedCode;
    await _pumpScreen(
      tester,
      locale: const Locale('ar'),
      onVerified: (code) => submittedCode = code,
      onVerifyRequest: (_) async => true,
    );
    await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '000042');
    await tester.pump();

    expect(
      Directionality.of(
        tester.element(find.byKey(VerifyEmailScreen.otpKey(0))),
      ),
      TextDirection.ltr,
    );
    await tester.tap(find.byKey(VerifyEmailScreen.verifyKey));
    await tester.pumpAndSettle();

    expect(submittedCode, '000042');
  });
}
