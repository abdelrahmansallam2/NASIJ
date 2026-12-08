import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nasij/app/app.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/registration/models/choose_role_option.dart';
import 'package:nasij/features/auth/registration/models/registration_draft.dart';
import 'package:nasij/features/auth/registration/screens/account_ready_screen.dart';
import 'package:nasij/features/auth/registration/screens/choose_role_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_contact_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_name_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_password_screen.dart';
import 'package:nasij/features/auth/registration/screens/verify_email_screen.dart';
import 'package:nasij/features/auth/registration/services/registration_api_client.dart';
import 'package:nasij/features/onboarding/screens/create_screen.dart';
import 'package:nasij/features/onboarding/screens/welcome_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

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

Widget _app({
  Locale locale = const Locale('en'),
  ValueChanged<RegistrationDraft>? onContinue,
  ValueChanged<RegistrationDraft>? onSignIn,
  ValueChanged<RegistrationDraft>? onReviewDetails,
}) => MaterialApp(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  themeMode: ThemeMode.light,
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: RegistrationPasswordScreen(
    initialDraft: const RegistrationDraft(role: ChooseRoleOption.customer),
    onContinue: onContinue,
    onSignIn: onSignIn,
    onReviewDetails: onReviewDetails,
  ),
);

void _setViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

EditableText _editable(WidgetTester tester, Key key) =>
    tester.widget<EditableText>(
      find.descendant(of: find.byKey(key), matching: find.byType(EditableText)),
    );

Future<void> _fillPasswordAndAcceptTerms(
  WidgetTester tester, {
  String password = 'Secret123!',
}) async {
  await tester.enterText(
    find.byKey(RegistrationPasswordScreen.passwordKey),
    password,
  );
  await tester.enterText(
    find.byKey(RegistrationPasswordScreen.confirmPasswordKey),
    password,
  );
  await _tapVisible(
    tester,
    find.byKey(RegistrationPasswordScreen.termsCheckboxKey),
  );
}

Future<void> _openPassword(WidgetTester tester) async {
  final registrationClient = MockClient((request) async {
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
  addTearDown(registrationClient.close);
  final verifyEmailClient = MockClient((_) async {
    return http.Response(
      jsonEncode({
        'accessToken': 'test-opaque-token',
        'expiresAtUtc': '2099-06-01T12:30:00Z',
        'userId': '45bd63bb-9811-4f27-bd48-86749548ad01',
        'name': 'Abdel Sallam',
        'email': 'a@b.com',
        'role': 1,
      }),
      200,
      headers: const {'content-type': 'application/json'},
    );
  });
  addTearDown(verifyEmailClient.close);
  await tester.pumpWidget(
    NasijApp(
      splashCodecLoader: _fakeLoader,
      registrationHttpClient: registrationClient,
      verifyEmailHttpClient: verifyEmailClient,
    ),
  );
  await tester.pump();
  await _pumpToCreate(tester);
  await _tapVisible(tester, find.byKey(CreateScreen.skipKey));
  await _tapVisible(tester, find.byKey(WelcomeScreen.createAccountKey));
  await _tapVisible(
    tester,
    find.byKey(ChooseRoleScreen.individualCustomerTypeKey),
  );
  await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));
  await tester.enterText(
    find.byKey(RegistrationNameScreen.firstNameKey),
    'Abdel',
  );
  await tester.enterText(
    find.byKey(RegistrationNameScreen.lastNameKey),
    'Sallam',
  );
  await _tapVisible(tester, find.byKey(RegistrationNameScreen.continueKey));
  await tester.enterText(
    find.byKey(RegistrationContactScreen.emailKey),
    'a@b.com',
  );
  await tester.enterText(
    find.byKey(RegistrationContactScreen.mobileKey),
    '1012345678',
  );
  await _tapVisible(tester, find.byKey(RegistrationContactScreen.continueKey));
  expect(find.byType(RegistrationPasswordScreen), findsOneWidget);
  expect(
    find.ancestor(
      of: find.byKey(RegistrationPasswordScreen.passwordKey),
      matching: find.byType(SingleChildScrollView),
    ),
    findsOneWidget,
  );
}

void main() {
  testWidgets('full flow continues from contact to password', (tester) async {
    _setViewport(tester);
    await _openPassword(tester);
    expect(find.text('Step 3 of 3'), findsOneWidget);
    expect(find.text('Create a password.'), findsOneWidget);
  });

  testWidgets(
    'password continue opens verify email and edit returns to contact',
    (tester) async {
      _setViewport(tester);
      await _openPassword(tester);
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
      await _tapVisible(
        tester,
        find.byKey(RegistrationPasswordScreen.continueKey),
      );

      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      expect(find.text('a@b.com'), findsOneWidget);

      await _tapVisible(tester, find.byKey(VerifyEmailScreen.editEmailKey));
      expect(find.byType(RegistrationContactScreen), findsOneWidget);
      final emailField = tester.widget<TextFormField>(
        find.byKey(RegistrationContactScreen.emailKey),
      );
      expect(emailField.controller!.text, 'a@b.com');
    },
  );

  testWidgets('verified code opens the account ready screen', (tester) async {
    _setViewport(tester);
    await _openPassword(tester);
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
    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.continueKey),
    );

    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    await tester.enterText(find.byKey(VerifyEmailScreen.otpKey(0)), '123456');
    await tester.pump();
    await _tapVisible(tester, find.byKey(VerifyEmailScreen.verifyKey));

    expect(find.byType(AccountReadyScreen), findsOneWidget);
    expect(find.text('Your account\nis ready.'), findsOneWidget);
    expect(find.text('Go to home'), findsOneWidget);
  });

  testWidgets('password validation requires match and terms before callback', (
    tester,
  ) async {
    _setViewport(tester);
    RegistrationDraft? captured;
    await tester.pumpWidget(_app(onContinue: (draft) => captured = draft));
    await tester.pumpAndSettle();

    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.continueKey),
    );
    expect(find.text('Password is required'), findsOneWidget);
    expect(find.text('Confirm password is required'), findsOneWidget);
    expect(
      find.byKey(RegistrationPasswordScreen.termsErrorKey),
      findsOneWidget,
    );
    expect(captured, isNull);

    await tester.enterText(
      find.byKey(RegistrationPasswordScreen.passwordKey),
      'Secret123!',
    );
    await tester.enterText(
      find.byKey(RegistrationPasswordScreen.confirmPasswordKey),
      'different',
    );
    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.continueKey),
    );
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(captured, isNull);

    await tester.enterText(
      find.byKey(RegistrationPasswordScreen.confirmPasswordKey),
      'Secret123!',
    );
    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.termsCheckboxKey),
    );
    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.continueKey),
    );

    expect(captured, isNotNull);
    expect(captured!.password, 'Secret123!');
    expect(captured!.acceptedTerms, isTrue);
  });

  testWidgets('password visibility toggles are independent', (tester) async {
    _setViewport(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(RegistrationPasswordScreen.passwordKey),
      'one',
    );
    await tester.enterText(
      find.byKey(RegistrationPasswordScreen.confirmPasswordKey),
      'two',
    );

    expect(
      _editable(tester, RegistrationPasswordScreen.passwordKey).obscureText,
      isTrue,
    );
    expect(
      _editable(
        tester,
        RegistrationPasswordScreen.confirmPasswordKey,
      ).obscureText,
      isTrue,
    );

    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.showPasswordKey),
    );
    expect(
      _editable(tester, RegistrationPasswordScreen.passwordKey).obscureText,
      isFalse,
    );
    expect(
      _editable(
        tester,
        RegistrationPasswordScreen.confirmPasswordKey,
      ).obscureText,
      isTrue,
    );

    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.showConfirmPasswordKey),
    );
    expect(
      _editable(tester, RegistrationPasswordScreen.passwordKey).obscureText,
      isFalse,
    );
    expect(
      _editable(
        tester,
        RegistrationPasswordScreen.confirmPasswordKey,
      ).obscureText,
      isFalse,
    );
  });

  testWidgets('change role preserves password and accepted terms', (
    tester,
  ) async {
    _setViewport(tester);
    RegistrationDraft? captured;
    await tester.pumpWidget(_app(onContinue: (draft) => captured = draft));
    await tester.pumpAndSettle();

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
    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.changeRoleKey),
    );
    await _tapVisible(tester, find.byKey(ChooseRoleScreen.designerKey));
    await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));
    expect(find.text('Designer'), findsWidgets);

    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.continueKey),
    );
    expect(captured, isNotNull);
    expect(captured!.role, ChooseRoleOption.designer);
    expect(captured!.password, 'Secret123!');
    expect(captured!.acceptedTerms, isTrue);
  });

  testWidgets('Arabic password copy is decoded and localized', (tester) async {
    _setViewport(tester);
    await tester.pumpWidget(_app(locale: const Locale('ar')));
    await tester.pumpAndSettle();

    expect(find.text('الخطوة 3 من 3'), findsOneWidget);
    expect(find.text('أنشئ كلمة مرور.'), findsOneWidget);
    expect(find.text('استخدم كلمة مرور قوية وفريدة.'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.continueKey),
    );
    expect(find.text('كلمة المرور مطلوبة'), findsOneWidget);
    expect(find.text('تأكيد كلمة المرور مطلوب'), findsOneWidget);
    expect(
      find.text('يرجى الموافقة على شروط الخدمة وسياسة الخصوصية'),
      findsOneWidget,
    );
  });

  testWidgets('password layout handles small keyboard inset and Arabic', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    Future<void> pumpAt(Locale locale, Size size, double bottomInset) {
      return tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              padding: const EdgeInsets.only(top: 47, bottom: 34),
              viewInsets: EdgeInsets.only(bottom: bottomInset),
            ),
            child: const RegistrationPasswordScreen(
              initialDraft: RegistrationDraft(role: ChooseRoleOption.customer),
            ),
          ),
        ),
      );
    }

    await pumpAt(const Locale('en'), const Size(320, 568), 280);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(RegistrationPasswordScreen.continueKey), findsOneWidget);
    expect(find.byKey(RegistrationPasswordScreen.signInKey), findsOneWidget);

    await pumpAt(const Locale('ar'), const Size(390, 844), 0);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(RegistrationPasswordScreen), findsOneWidget);
  });

  testWidgets('weak passwords are rejected locally before any callback', (
    tester,
  ) async {
    _setViewport(tester);
    RegistrationDraft? captured;
    await tester.pumpWidget(_app(onContinue: (draft) => captured = draft));
    await tester.pumpAndSettle();

    await _fillPasswordAndAcceptTerms(tester, password: 'secret123');
    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.continueKey),
    );

    expect(
      find.text('Password must include an uppercase letter.'),
      findsOneWidget,
    );
    expect(captured, isNull);
    expect(find.byType(RegistrationPasswordScreen), findsOneWidget);
  });

  testWidgets(
    'field validation errors are localized and offer a details review',
    (tester) async {
      _setViewport(tester);
      RegistrationDraft? reviewed;
      await tester.pumpWidget(
        _app(
          onContinue: (_) async {
            throw const RegistrationApiException(
              RegistrationFailureKind.validationError,
              statusCode: 400,
              fieldErrors: [
                RegistrationFieldError(
                  field: 'FactoryName',
                  messages: ["'Factory Name' must not be empty."],
                ),
                RegistrationFieldError(
                  field: 'ProductionCapacityPerMonth',
                  messages: ['must be greater than or equal to 0'],
                ),
              ],
            );
          },
          onReviewDetails: (draft) => reviewed = draft,
        ),
      );
      await tester.pumpAndSettle();

      await _fillPasswordAndAcceptTerms(tester);
      await _tapVisible(
        tester,
        find.byKey(RegistrationPasswordScreen.continueKey),
      );

      expect(
        find.text("We couldn't create your account. Please try again."),
        findsOneWidget,
      );
      expect(find.text('Factory name is required.'), findsOneWidget);
      expect(
        find.text('Enter monthly capacity as a whole number of 0 or more.'),
        findsOneWidget,
      );
      expect(
        find.byKey(RegistrationPasswordScreen.fieldErrorsKey),
        findsOneWidget,
      );
      expect(
        find.byKey(RegistrationPasswordScreen.reviewDetailsKey),
        findsOneWidget,
      );
      // Backend English validation text is never rendered verbatim.
      expect(find.textContaining('must not be empty'), findsNothing);

      await _tapVisible(
        tester,
        find.byKey(RegistrationPasswordScreen.reviewDetailsKey),
      );
      expect(reviewed, isNotNull);
      expect(reviewed!.password, 'Secret123!');
    },
  );

  testWidgets('duplicate account conflict explains sign in and navigates', (
    tester,
  ) async {
    _setViewport(tester);
    RegistrationDraft? signInDraft;
    await tester.pumpWidget(
      _app(
        onContinue: (_) async {
          throw const RegistrationApiException(
            RegistrationFailureKind.conflict,
            code: 'DUPLICATE_EMAIL',
            statusCode: 409,
          );
        },
        onSignIn: (draft) => signInDraft = draft,
      ),
    );
    await tester.pumpAndSettle();

    await _fillPasswordAndAcceptTerms(tester);
    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.continueKey),
    );

    expect(
      find.text(
        'This email is already registered. Sign in or use a different email address.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(RegistrationPasswordScreen.conflictSignInKey),
      findsOneWidget,
    );
    expect(signInDraft, isNull);

    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.conflictSignInKey),
    );
    expect(signInDraft, isNotNull);
    expect(signInDraft!.password, 'Secret123!');
  });

  testWidgets('server failures never show a success route', (tester) async {
    _setViewport(tester);
    await tester.pumpWidget(
      _app(
        onContinue: (_) async {
          throw const RegistrationApiException(
            RegistrationFailureKind.server,
            statusCode: 503,
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    await _fillPasswordAndAcceptTerms(tester);
    await _tapVisible(
      tester,
      find.byKey(RegistrationPasswordScreen.continueKey),
    );

    expect(find.byType(RegistrationPasswordScreen), findsOneWidget);
    expect(find.byType(VerifyEmailScreen), findsNothing);
    expect(
      find.text("The server couldn't create your account. Please try again."),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(RegistrationPasswordScreen.continueKey),
          )
          .onPressed,
      isNotNull,
    );
  });
}
