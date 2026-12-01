import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/theme/app_theme.dart';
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
import 'package:nasij/l10n/app_localizations.dart';

class _FakeFrameInfo implements ui.FrameInfo {
  _FakeFrameInfo(this.image);

  @override
  final ui.Image image;

  @override
  final Duration duration = const Duration(milliseconds: 40);
}

class _FakeCodec implements ui.Codec {
  _FakeCodec(this.frame);

  final _FakeFrameInfo frame;

  @override
  int get frameCount => 1;

  @override
  int get repetitionCount => 0;

  @override
  Future<ui.FrameInfo> getNextFrame() async => frame;

  @override
  void dispose() {}
}

Future<ui.Image> _image() async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(const Rect.fromLTWH(0, 0, 1, 1), Paint());
  return recorder.endRecording().toImage(1, 1);
}

Future<ui.Codec> _testLoader(Uint8List _) async {
  return _FakeCodec(_FakeFrameInfo(await _image()));
}

class _ScreenSpec {
  _ScreenSpec(this.name, this.build, {this.reduceMotion = false});

  final String name;
  final Widget Function() build;
  final bool reduceMotion;
}

const _draft = RegistrationDraft(
  role: ChooseRoleOption.customer,
  firstName: 'Alex',
  lastName: 'Carter',
  email: 'alex@example.com',
  mobileNumber: '01012345678',
  password: 'password123',
  acceptedTerms: true,
);

final _screens = <_ScreenSpec>[
  _ScreenSpec(
    'Splash',
    () => SplashScreen(codecLoader: _testLoader),
    reduceMotion: true,
  ),
  _ScreenSpec('Create', () => const CreateScreen()),
  _ScreenSpec('Preview', () => const PreviewScreen()),
  _ScreenSpec('Together', () => const TogetherScreen()),
  _ScreenSpec('Welcome', () => const WelcomeScreen()),
  _ScreenSpec('Choose role', () => const ChooseRoleScreen()),
  _ScreenSpec(
    'Registration name',
    () => const RegistrationNameScreen(initialDraft: _draft),
  ),
  _ScreenSpec(
    'Registration contact',
    () => const RegistrationContactScreen(initialDraft: _draft),
  ),
  _ScreenSpec(
    'Registration password',
    () => const RegistrationPasswordScreen(initialDraft: _draft),
  ),
  _ScreenSpec(
    'Verify email',
    () => const VerifyEmailScreen(initialDraft: _draft),
  ),
  _ScreenSpec('Account ready', () => const AccountReadyScreen()),
  _ScreenSpec('Sign in', () => const SignInScreen()),
  _ScreenSpec('Forgot password', () => const ForgotPasswordScreen()),
  _ScreenSpec(
    'Recovery verify',
    () => const RecoveryVerifyCodeScreen(initialEmail: 'alex@example.com'),
  ),
  _ScreenSpec('New password', () => const NewPasswordScreen()),
  _ScreenSpec('Password updated', () => const PasswordUpdatedScreen()),
];

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget child, {
  required Size size,
  required Locale locale,
  required bool reduceMotion,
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
          padding: EdgeInsets.only(top: size.width < 390 ? 24 : 44),
          disableAnimations: reduceMotion,
        ),
        child: child,
      ),
    ),
  );
}

void _expectInterText(WidgetTester tester, String label) {
  for (final richText in tester.widgetList<RichText>(find.byType(RichText))) {
    if (richText.text.style?.fontFamily == 'MaterialIcons') continue;
    expect(
      richText.text.style?.fontFamily,
      'Inter',
      reason: '$label: "${richText.text.toPlainText()}"',
    );
  }

  for (final field in tester.widgetList<TextField>(find.byType(TextField))) {
    expect(field.style?.fontFamily, 'Inter', reason: '$label: input text');
    if (field.decoration?.hintStyle != null) {
      expect(
        field.decoration!.hintStyle!.fontFamily,
        'Inter',
        reason: '$label: input hint',
      );
    }
    if (field.decoration?.errorStyle != null) {
      expect(
        field.decoration!.errorStyle!.fontFamily,
        'Inter',
        reason: '$label: input error',
      );
    }
  }
}

Future<void> _disposeScreen(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Inter')
      ..addFont(
        rootBundle.load('assets/fonts/Inter-VariableFont_opsz,wght.ttf'),
      );
    await loader.load();
  });

  testWidgets('all screens use Inter without overflow at 390 and 320', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    for (final size in const <Size>[Size(390, 844), Size(320, 568)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;

      for (final locale in const <Locale>[Locale('en'), Locale('ar')]) {
        for (final screen in _screens) {
          final label =
              '${screen.name} ${locale.languageCode} ${size.width.toInt()}';

          await _pumpScreen(
            tester,
            screen.build(),
            size: size,
            locale: locale,
            reduceMotion: screen.reduceMotion,
          );
          await tester.pump();
          if (screen.reduceMotion) {
            await tester.pump(const Duration(milliseconds: 100));
          }

          expect(tester.takeException(), isNull, reason: label);
          _expectInterText(tester, label);
          await _disposeScreen(tester);
        }
      }
    }
  });

  testWidgets('calling-code sheet uses Inter without overflow at 390 and 320', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    for (final size in const <Size>[Size(390, 844), Size(320, 568)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;

      final label = 'Calling code ${size.width.toInt()}';
      await _pumpScreen(
        tester,
        const RegistrationContactScreen(initialDraft: _draft),
        size: size,
        locale: const Locale('ar'),
        reduceMotion: false,
      );
      await tester.pump();

      final selector = find.byKey(RegistrationContactScreen.callingCodeKey);
      await tester.ensureVisible(selector);
      await tester.pumpAndSettle();
      await tester.tap(selector);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: label);
      _expectInterText(tester, label);
      await _disposeScreen(tester);
    }
  });
}
