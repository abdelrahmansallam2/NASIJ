import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/auth/password_recovery/screens/forgot_password_screen.dart';
import 'package:nasij/features/auth/password_recovery/screens/recovery_verify_code_screen.dart';
import 'package:nasij/features/auth/registration/models/choose_role_option.dart';
import 'package:nasij/features/auth/registration/models/registration_draft.dart';
import 'package:nasij/features/auth/registration/screens/registration_contact_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_name_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_password_screen.dart';
import 'package:nasij/features/auth/registration/screens/verify_email_screen.dart';
import 'package:nasij/features/auth/sign_in/screens/sign_in_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

class _LayoutCase {
  const _LayoutCase(
    this.label,
    this.size, {
    this.keyboard = 0,
    this.textScale = 1,
  });

  final String label;
  final Size size;
  final double keyboard;
  final double textScale;
}

const _layoutCases = [
  _LayoutCase('reproduced-300x670', Size(300, 670)),
  _LayoutCase('standard-390x844', Size(390, 844)),
  _LayoutCase('compact-320x568', Size(320, 568)),
  _LayoutCase('keyboard-320x568', Size(320, 568), keyboard: 280),
  _LayoutCase('large-text-300x670', Size(300, 670), textScale: 1.3),
];

const _locales = [Locale('en'), Locale('ar')];

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pump(
  WidgetTester tester, {
  required Locale locale,
  required Size size,
  required Widget child,
  double keyboard = 0,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          viewInsets: EdgeInsets.only(bottom: keyboard),
          textScaler: TextScaler.linear(textScale),
        ),
        child: KeyedSubtree(key: UniqueKey(), child: child),
      ),
    ),
  );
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

Future<void> _expectReachable(
  WidgetTester tester,
  Finder finder,
  Size viewport,
  double keyboard,
) async {
  expect(finder, findsOneWidget);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  var rect = tester.getRect(finder);
  final visibleBottom = viewport.height - keyboard;
  if (rect.bottom > visibleBottom) {
    final scrollView = find
        .ancestor(of: finder, matching: find.byType(SingleChildScrollView))
        .first;
    final verticalScrollable = find
        .descendant(
          of: scrollView,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                (widget.axisDirection == AxisDirection.down ||
                    widget.axisDirection == AxisDirection.up),
          ),
        )
        .first;
    final position = tester.state<ScrollableState>(verticalScrollable).position;
    position.jumpTo(
      (position.pixels + rect.bottom - visibleBottom + 16).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    await tester.pumpAndSettle();
    rect = tester.getRect(finder);
  }
  expect(rect.height, greaterThan(0));
  expect(rect.top, greaterThanOrEqualTo(-0.5));
  expect(rect.bottom, lessThanOrEqualTo(visibleBottom + 0.5));
  expect(tester.takeException(), isNull);
}

void _expectFieldHeight(WidgetTester tester, Key key, {required double scale}) {
  expect(tester.getSize(find.byKey(key)).height, closeTo(56 * scale, 0.5));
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

  testWidgets('registration name 390x844 no-error geometry is unchanged', (
    tester,
  ) async {
    const size = Size(390, 844);
    _setViewport(tester, size);

    await _pump(
      tester,
      locale: const Locale('en'),
      size: size,
      child: const RegistrationNameScreen(
        initialDraft: RegistrationDraft(role: ChooseRoleOption.customer),
      ),
    );

    _expectFieldHeight(tester, RegistrationNameScreen.firstNameKey, scale: 1);
    _expectFieldHeight(tester, RegistrationNameScreen.lastNameKey, scale: 1);
    expect(
      tester.getRect(find.byKey(RegistrationNameScreen.firstNameKey)).top,
      closeTo(384, 0.5),
    );
    expect(
      tester.getRect(find.byKey(RegistrationNameScreen.lastNameKey)).top,
      closeTo(492, 0.5),
    );
    expect(
      tester.getRect(find.byKey(RegistrationNameScreen.continueKey)).top,
      closeTo(700, 0.5),
    );
    expect(
      tester.getRect(find.byKey(RegistrationNameScreen.signInKey)).top,
      closeTo(764, 0.5),
    );
    expect(tester.takeException(), isNull);
  });

  for (final locale in _locales) {
    for (final layout in _layoutCases) {
      testWidgets(
        'registration name errors stay reachable ${layout.label} ${locale.languageCode}',
        (tester) async {
          _setViewport(tester, layout.size);
          await _pump(
            tester,
            locale: locale,
            size: layout.size,
            keyboard: layout.keyboard,
            textScale: layout.textScale,
            child: const RegistrationNameScreen(
              initialDraft: RegistrationDraft(role: ChooseRoleOption.customer),
            ),
          );
          final l10n = AppLocalizations.of(
            tester.element(find.byType(RegistrationNameScreen)),
          )!;

          await _tapVisible(
            tester,
            find.byKey(RegistrationNameScreen.continueKey),
          );

          expect(find.text(l10n.firstNameRequired), findsOneWidget);
          expect(find.text(l10n.lastNameRequired), findsOneWidget);
          expect(tester.takeException(), isNull);

          await _expectReachable(
            tester,
            find.text(l10n.firstNameRequired),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.text(l10n.lastNameRequired),
            layout.size,
            layout.keyboard,
          );

          final formViewport = find
              .ancestor(
                of: find.byKey(RegistrationNameScreen.firstNameKey),
                matching: find.byType(SingleChildScrollView),
              )
              .first;
          final formRect = tester.getRect(formViewport);
          final continueRect = tester.getRect(
            find.byKey(RegistrationNameScreen.continueKey),
          );
          expect(formRect.bottom, lessThanOrEqualTo(continueRect.top + 0.5));

          await _expectReachable(
            tester,
            find.byKey(RegistrationNameScreen.continueKey),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.byKey(RegistrationNameScreen.signInKey),
            layout.size,
            layout.keyboard,
          );
        },
      );

      testWidgets(
        'registration contact errors stay reachable ${layout.label} ${locale.languageCode}',
        (tester) async {
          _setViewport(tester, layout.size);
          await _pump(
            tester,
            locale: locale,
            size: layout.size,
            keyboard: layout.keyboard,
            textScale: layout.textScale,
            child: const RegistrationContactScreen(
              initialDraft: RegistrationDraft(
                role: ChooseRoleOption.customer,
                firstName: 'A',
                lastName: 'B',
                callingCode: '+20',
              ),
            ),
          );
          final l10n = AppLocalizations.of(
            tester.element(find.byType(RegistrationContactScreen)),
          )!;

          await tester.enterText(
            find.byKey(RegistrationContactScreen.emailKey),
            'bad-email',
          );
          await tester.enterText(
            find.byKey(RegistrationContactScreen.mobileKey),
            '123',
          );
          await _tapVisible(
            tester,
            find.byKey(RegistrationContactScreen.continueKey),
          );

          expect(find.text(l10n.emailInvalid), findsOneWidget);
          expect(find.text(l10n.mobileInvalid), findsOneWidget);
          expect(tester.takeException(), isNull);

          await _expectReachable(
            tester,
            find.text(l10n.emailInvalid),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.text(l10n.mobileInvalid),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.byKey(RegistrationContactScreen.continueKey),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.byKey(RegistrationContactScreen.signInKey),
            layout.size,
            layout.keyboard,
          );
        },
      );

      testWidgets(
        'registration password errors stay reachable ${layout.label} ${locale.languageCode}',
        (tester) async {
          _setViewport(tester, layout.size);
          await _pump(
            tester,
            locale: locale,
            size: layout.size,
            keyboard: layout.keyboard,
            textScale: layout.textScale,
            child: const RegistrationPasswordScreen(
              initialDraft: RegistrationDraft(role: ChooseRoleOption.customer),
            ),
          );
          final l10n = AppLocalizations.of(
            tester.element(find.byType(RegistrationPasswordScreen)),
          )!;

          await _tapVisible(
            tester,
            find.byKey(RegistrationPasswordScreen.continueKey),
          );

          expect(find.text(l10n.passwordRequired), findsOneWidget);
          expect(find.text(l10n.confirmPasswordRequired), findsOneWidget);
          expect(
            find.byKey(RegistrationPasswordScreen.termsErrorKey),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);

          await _expectReachable(
            tester,
            find.text(l10n.passwordRequired),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.text(l10n.confirmPasswordRequired),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.byKey(RegistrationPasswordScreen.termsErrorKey),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.byKey(RegistrationPasswordScreen.continueKey),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.byKey(RegistrationPasswordScreen.signInKey),
            layout.size,
            layout.keyboard,
          );
        },
      );

      testWidgets(
        'sign in errors stay reachable ${layout.label} ${locale.languageCode}',
        (tester) async {
          _setViewport(tester, layout.size);
          await _pump(
            tester,
            locale: locale,
            size: layout.size,
            keyboard: layout.keyboard,
            textScale: layout.textScale,
            child: const SignInScreen(),
          );
          final l10n = AppLocalizations.of(
            tester.element(find.byType(SignInScreen)),
          )!;

          await _tapVisible(tester, find.byKey(SignInScreen.signInKey));

          expect(find.text(l10n.emailRequired), findsOneWidget);
          expect(find.text(l10n.passwordRequired), findsOneWidget);
          expect(tester.takeException(), isNull);

          await _expectReachable(
            tester,
            find.text(l10n.emailRequired),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.text(l10n.passwordRequired),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.byKey(SignInScreen.signInKey),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.byKey(SignInScreen.createAccountKey),
            layout.size,
            layout.keyboard,
          );
        },
      );

      testWidgets(
        'forgot password errors stay reachable ${layout.label} ${locale.languageCode}',
        (tester) async {
          _setViewport(tester, layout.size);
          await _pump(
            tester,
            locale: locale,
            size: layout.size,
            keyboard: layout.keyboard,
            textScale: layout.textScale,
            child: const ForgotPasswordScreen(),
          );
          final l10n = AppLocalizations.of(
            tester.element(find.byType(ForgotPasswordScreen)),
          )!;

          await _tapVisible(
            tester,
            find.byKey(ForgotPasswordScreen.sendCodeKey),
          );

          expect(find.text(l10n.emailRequired), findsOneWidget);
          expect(tester.takeException(), isNull);

          await _expectReachable(
            tester,
            find.text(l10n.emailRequired),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.byKey(ForgotPasswordScreen.sendCodeKey),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.byKey(ForgotPasswordScreen.backToSignInKey),
            layout.size,
            layout.keyboard,
          );
        },
      );

      testWidgets(
        'verify email stays reachable ${layout.label} ${locale.languageCode}',
        (tester) async {
          _setViewport(tester, layout.size);
          await _pump(
            tester,
            locale: locale,
            size: layout.size,
            keyboard: layout.keyboard,
            textScale: layout.textScale,
            child: const VerifyEmailScreen(
              initialDraft: RegistrationDraft(
                role: ChooseRoleOption.customer,
                email: 'alex@example.com',
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          await _expectReachable(
            tester,
            find.byKey(VerifyEmailScreen.verifyKey),
            layout.size,
            layout.keyboard,
          );
        },
      );

      testWidgets(
        'recovery verify stays reachable ${layout.label} ${locale.languageCode}',
        (tester) async {
          _setViewport(tester, layout.size);
          await _pump(
            tester,
            locale: locale,
            size: layout.size,
            keyboard: layout.keyboard,
            textScale: layout.textScale,
            child: const RecoveryVerifyCodeScreen(
              initialEmail: 'alex@example.com',
            ),
          );

          final l10n = AppLocalizations.of(
            tester.element(find.byType(RecoveryVerifyCodeScreen)),
          )!;
          expect(find.text(l10n.passwordResetPill), findsOneWidget);
          expect(find.text(l10n.recoveryVerifyTitle), findsOneWidget);
          expect(find.text(l10n.verifyCodeAction), findsOneWidget);
          expect(tester.takeException(), isNull);

          await _expectReachable(
            tester,
            find.byKey(RecoveryVerifyCodeScreen.otpRowKey),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.byKey(RecoveryVerifyCodeScreen.verifyKey),
            layout.size,
            layout.keyboard,
          );
          await _expectReachable(
            tester,
            find.byKey(RecoveryVerifyCodeScreen.backToSignInKey),
            layout.size,
            layout.keyboard,
          );
        },
      );
    }
  }
}
