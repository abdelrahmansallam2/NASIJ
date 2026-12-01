import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/app.dart';
import 'package:nasij/features/auth/password_recovery/screens/forgot_password_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/new_password_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/password_updated_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/recovery_verify_code_screen.dart';
import 'package:nasij/features/auth/registration/screens/account_ready_screen.dart';
import 'package:nasij/features/auth/registration/screens/choose_role_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_contact_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_name_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_password_screen.dart';
import 'package:nasij/features/auth/registration/screens/verify_email_screen.dart';
import 'package:nasij/features/auth/sign_in/screens/sign_in_screen.dart';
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

Future<void> _pumpToCreate(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
  await tester.pump(const Duration(milliseconds: 1000));
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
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
  await tester.pumpAndSettle();
}

Future<void> _openCreate(
  WidgetTester tester, {
  Future<bool> Function(String)? passwordUpdateRequest,
}) async {
  await tester.pumpWidget(
    NasijApp(
      splashCodecLoader: _fakeLoader,
      passwordUpdateRequest: passwordUpdateRequest,
    ),
  );
  await tester.pump();
  await _pumpToCreate(tester);
  expect(find.byType(CreateScreen), findsOneWidget);
}

Future<void> _openWelcome(
  WidgetTester tester, {
  Future<bool> Function(String)? passwordUpdateRequest,
}) async {
  await _openCreate(tester, passwordUpdateRequest: passwordUpdateRequest);
  await _tapVisible(tester, find.byKey(CreateScreen.skipKey));
}

Future<void> _openRecoveryNewPassword(
  WidgetTester tester, {
  Future<bool> Function(String)? passwordUpdateRequest,
}) async {
  await _openWelcome(tester, passwordUpdateRequest: passwordUpdateRequest);
  await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
  await tester.enterText(
    find.byKey(SignInScreen.emailKey),
    'alex@example.com',
  );
  await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
  await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
  await tester.enterText(
    find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
    '123456',
  );
  await tester.pump();
  await _tapVisible(tester, find.byKey(RecoveryVerifyCodeScreen.verifyKey));
  expect(find.byType(NewPasswordScreen), findsOneWidget);
}

Future<void> _openRegistrationName(WidgetTester tester) async {
  await _openWelcome(tester);
  await _tapVisible(tester, find.byKey(WelcomeScreen.createAccountKey));
  await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));
  expect(find.byType(RegistrationNameScreen), findsOneWidget);
}

Future<void> _openContact(WidgetTester tester) async {
  await _openRegistrationName(tester);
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

Future<void> _openPassword(WidgetTester tester) async {
  await _openContact(tester);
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

Future<void> _openAccountReady(WidgetTester tester) async {
  await _openPassword(tester);
  await tester.enterText(
    find.byKey(RegistrationPasswordScreen.passwordKey),
    'secret123',
  );
  await tester.enterText(
    find.byKey(RegistrationPasswordScreen.confirmPasswordKey),
    'secret123',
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
    await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));
    expect(find.byType(RegistrationNameScreen), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Abdel'), findsOneWidget);
  });

  testWidgets(
    'Account Ready Go to home clears registration and opens Sign in',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await _openAccountReady(tester);
      await _tapVisible(tester, find.byKey(AccountReadyScreen.continueKey));

      expect(find.byType(SignInScreen), findsOneWidget);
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

      expect(find.byType(SignInScreen), findsNothing);
      expect(find.byType(AccountReadyScreen), findsNothing);
      expect(find.byType(VerifyEmailScreen), findsNothing);
      expect(find.byType(RegistrationPasswordScreen), findsNothing);
      expect(find.byType(RegistrationContactScreen), findsNothing);
      expect(find.byType(RegistrationNameScreen), findsNothing);
      expect(find.byType(CreateScreen), findsOneWidget);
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

    expect(find.byType(SignInScreen, skipOffstage: false), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsNothing);
    expect(find.byType(CreateScreen), findsOneWidget);
  });

  testWidgets('Account Ready Sign in Create account starts a fresh flow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await _openAccountReady(tester);
    await _tapVisible(tester, find.byKey(AccountReadyScreen.continueKey));
    await _tapVisible(tester, find.byKey(SignInScreen.createAccountKey));

    expect(find.byType(ChooseRoleScreen), findsOneWidget);
    expect(find.byType(SignInScreen, skipOffstage: false), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ChooseRoleScreen), findsNothing);
    expect(find.byType(SignInScreen), findsOneWidget);

    await _tapVisible(tester, find.byKey(SignInScreen.createAccountKey));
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
  });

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
      await _openWelcome(tester);
      await _tapVisible(tester, find.byKey(WelcomeScreen.signInKey));
      await tester.enterText(find.byKey(SignInScreen.emailKey), ' $email ');
      await tester.pump();
      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));

      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));
      expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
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
    'Sign in recovery verify opens New password only for a complete code',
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
        'alex@example.com',
      );
      await _tapVisible(tester, find.byKey(SignInScreen.forgotPasswordKey));
      await _tapVisible(tester, find.byKey(ForgotPasswordScreen.sendCodeKey));

      expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
      await _tapVisible(tester, find.byKey(RecoveryVerifyCodeScreen.verifyKey));
      expect(find.byType(RecoveryVerifyCodeScreen), findsOneWidget);
      expect(find.byType(NewPasswordScreen), findsNothing);

      await tester.enterText(
        find.byKey(RecoveryVerifyCodeScreen.otpKey(0)),
        '123456',
      );
      await tester.pump();

      await _tapVisible(tester, find.byKey(RecoveryVerifyCodeScreen.verifyKey));

      expect(find.byType(NewPasswordScreen), findsOneWidget);
      expect(find.byKey(NewPasswordScreen.updateKey), findsOneWidget);
    },
  );

  testWidgets(
    'Recovery update opens Password updated once and Back to sign in clears flow',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final submissions = <String>[];
      final gate = Completer<bool>();
      await _openRecoveryNewPassword(
        tester,
        passwordUpdateRequest: (password) {
          submissions.add(password);
          return gate.future;
        },
      );

      await tester.enterText(
        find.byKey(NewPasswordScreen.passwordKey),
        'new-pass',
      );
      await tester.enterText(
        find.byKey(NewPasswordScreen.confirmPasswordKey),
        'new-pass',
      );
      await _tapVisible(tester, find.byKey(NewPasswordScreen.updateKey));
      await _tapVisible(tester, find.byKey(NewPasswordScreen.updateKey));
      expect(submissions, ['new-pass']);

      gate.complete(true);
      await tester.pumpAndSettle();

      expect(find.byType(PasswordUpdatedScreen), findsOneWidget);
      expect(
        find.byKey(PasswordUpdatedScreen.backToSignInKey),
        findsOneWidget,
      );
      await _tapVisible(
        tester,
        find.byKey(PasswordUpdatedScreen.backToSignInKey),
      );

      expect(find.byType(SignInScreen, skipOffstage: false), findsOneWidget);
      expect(
        find.byType(PasswordUpdatedScreen, skipOffstage: false),
        findsNothing,
      );
      expect(
        find.byType(NewPasswordScreen, skipOffstage: false),
        findsNothing,
      );
      expect(
        find.byType(RecoveryVerifyCodeScreen, skipOffstage: false),
        findsNothing,
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.byType(NewPasswordScreen, skipOffstage: false),
        findsNothing,
      );
      expect(
        find.byType(RecoveryVerifyCodeScreen, skipOffstage: false),
        findsNothing,
      );
    },
  );

  testWidgets(
    'Mismatched passwords and rejected update stay on Frame 15',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await _openRecoveryNewPassword(tester, passwordUpdateRequest: (_) async {
        return false;
      });

      await tester.enterText(
        find.byKey(NewPasswordScreen.passwordKey),
        'new-pass',
      );
      await tester.enterText(
        find.byKey(NewPasswordScreen.confirmPasswordKey),
        'different',
      );
      await _tapVisible(tester, find.byKey(NewPasswordScreen.updateKey));
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(find.byType(PasswordUpdatedScreen), findsNothing);

      await tester.enterText(
        find.byKey(NewPasswordScreen.confirmPasswordKey),
        'new-pass',
      );
      await _tapVisible(tester, find.byKey(NewPasswordScreen.updateKey));
      expect(find.byKey(NewPasswordScreen.submitErrorKey), findsOneWidget);
      expect(
        find.text('Could not update password. Try again.'),
        findsOneWidget,
      );
      expect(find.byType(PasswordUpdatedScreen), findsNothing);
      expect(find.byType(NewPasswordScreen), findsOneWidget);
    },
  );
}
