import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/password_recovery/screens/new_password_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

Future<void> _pumpScreen(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
  double textScale = 1,
  double bottomInset = 0,
  VoidCallback? onBack,
  Future<void> Function(
    String password,
    String confirmPassword,
    bool Function() isRequestCurrent,
  )?
  onUpdatePassword,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          padding: EdgeInsets.only(top: size.width < 390 ? 24 : 44, bottom: 34),
          viewInsets: EdgeInsets.only(bottom: bottomInset),
          textScaler: TextScaler.linear(textScale),
        ),
        child: NewPasswordScreen(
          onBack: onBack,
          onUpdatePassword: onUpdatePassword,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Inter')
      ..addFont(
        rootBundle.load('assets/fonts/Inter-VariableFont_opsz,wght.ttf'),
      );
    await loader.load();
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await iconLoader.load();
  });

  testWidgets('Frame 15 default layout matches the 390x844 reference', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await _pumpScreen(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();

    void expectRect(Key key, Rect expected, String label) {
      final actual = tester.getRect(find.byKey(key));
      expect(actual.left, closeTo(expected.left, 0.6), reason: '$label left');
      expect(actual.top, closeTo(expected.top, 0.6), reason: '$label top');
      expect(
        actual.width,
        closeTo(expected.width, 0.6),
        reason: '$label width',
      );
      expect(
        actual.height,
        closeTo(expected.height, 0.6),
        reason: '$label height',
      );
    }

    expectRect(
      NewPasswordScreen.headerKey,
      const Rect.fromLTWH(0, 44, 390, 56),
      'header',
    );
    expectRect(
      NewPasswordScreen.backKey,
      const Rect.fromLTWH(16, 52, 48, 48),
      'back target',
    );
    expectRect(
      NewPasswordScreen.padlockKey,
      const Rect.fromLTWH(134, 112, 122, 122),
      'padlock',
    );
    expectRect(
      NewPasswordScreen.titleKey,
      const Rect.fromLTWH(24, 248, 342, 68),
      'title',
    );
    expectRect(
      NewPasswordScreen.subtitleKey,
      const Rect.fromLTWH(24, 334, 342, 24),
      'subtitle',
    );
    expectRect(
      NewPasswordScreen.passwordLabelKey,
      const Rect.fromLTWH(24, 396, 342, 20),
      'password label',
    );
    expectRect(
      NewPasswordScreen.passwordKey,
      const Rect.fromLTWH(24, 424, 342, 56),
      'password input',
    );
    expectRect(
      NewPasswordScreen.confirmPasswordLabelKey,
      const Rect.fromLTWH(24, 504, 342, 20),
      'confirm label',
    );
    expectRect(
      NewPasswordScreen.confirmPasswordKey,
      const Rect.fromLTWH(24, 532, 342, 56),
      'confirm input',
    );
    expectRect(
      NewPasswordScreen.updateKey,
      const Rect.fromLTWH(24, 700, 342, 56),
      'update button',
    );

    final title = tester.widget<Text>(find.byKey(NewPasswordScreen.titleKey));
    expect(title.style!.fontVariations, const [FontVariation.weight(650)]);
    expect(tester.takeException(), isNull);

    await expectLater(
      find.byType(NewPasswordScreen),
      matchesGoldenFile(
        Platform.isLinux
            ? 'goldens/linux/frame15_flutter.png'
            : 'goldens/frame15_flutter.png',
      ),
    );
  });

  testWidgets(
    'small Arabic layout with keyboard and larger text stays readable',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await _pumpScreen(
        tester,
        size: const Size(320, 568),
        locale: const Locale('ar'),
        textScale: 1.35,
        bottomInset: 250,
      );

      final title = tester.widget<Text>(find.byKey(NewPasswordScreen.titleKey));
      final subtitle = tester.widget<Text>(
        find.byKey(NewPasswordScreen.subtitleKey),
      );
      expect(title.maxLines, isNull);
      expect(title.overflow, isNull);
      expect(subtitle.maxLines, isNull);
      expect(subtitle.overflow, isNull);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.byKey(NewPasswordScreen.updateKey));
      await tester.pumpAndSettle();
      final button = tester.getRect(find.byKey(NewPasswordScreen.updateKey));
      expect(button.top, greaterThanOrEqualTo(-2));
      expect(button.bottom, lessThanOrEqualTo(570));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'both validation messages remain visible and actions are preserved',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      var backCount = 0;
      final submissions = <String>[];
      await _pumpScreen(
        tester,
        onBack: () => backCount++,
        onUpdatePassword: (password, _, _) async => submissions.add(password),
      );

      await tester.tap(find.byKey(NewPasswordScreen.updateKey));
      await tester.pumpAndSettle();
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('Confirm password is required'), findsOneWidget);
      expect(
        tester.getRect(find.text('Confirm password is required')).top,
        greaterThan(tester.getRect(find.text('Password is required')).top),
      );
      expect(submissions, isEmpty);

      await tester.enterText(
        find.byKey(NewPasswordScreen.passwordKey),
        'weakpass',
      );
      await tester.enterText(
        find.byKey(NewPasswordScreen.confirmPasswordKey),
        'weakpass',
      );
      await tester.tap(find.byKey(NewPasswordScreen.updateKey));
      await tester.pumpAndSettle();
      expect(
        find.text('Password must include an uppercase letter.'),
        findsOneWidget,
      );
      expect(submissions, isEmpty);

      await tester.enterText(
        find.byKey(NewPasswordScreen.passwordKey),
        'NewPass123!',
      );
      await tester.enterText(
        find.byKey(NewPasswordScreen.confirmPasswordKey),
        'OtherPass123!',
      );
      await tester.tap(find.byKey(NewPasswordScreen.showPasswordKey));
      await tester.tap(find.byKey(NewPasswordScreen.showConfirmPasswordKey));
      await tester.pumpAndSettle();
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(NewPasswordScreen.confirmPasswordKey),
          matching: find.text('Passwords do not match'),
        ),
        findsOneWidget,
      );
      expect(submissions, isEmpty);

      await tester.enterText(
        find.byKey(NewPasswordScreen.confirmPasswordKey),
        'NewPass123!',
      );
      await tester.pumpAndSettle();
      final fields = tester
          .widgetList<TextField>(find.byType(TextField))
          .toList();
      expect(fields[0].obscureText, isFalse);
      expect(fields[1].obscureText, isFalse);
      await tester.tap(find.byKey(NewPasswordScreen.updateKey));
      await tester.pumpAndSettle();
      expect(submissions, ['NewPass123!']);

      await tester.tap(find.byKey(NewPasswordScreen.backKey));
      expect(backCount, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('failed update keeps the user on Frame 15 with an error', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final submissions = <String>[];
    await _pumpScreen(
      tester,
      onUpdatePassword: (password, _, _) async {
        submissions.add(password);
        throw StateError('rejected');
      },
    );

    await tester.enterText(
      find.byKey(NewPasswordScreen.passwordKey),
      'NewPass123!',
    );
    await tester.enterText(
      find.byKey(NewPasswordScreen.confirmPasswordKey),
      'NewPass123!',
    );
    await tester.tap(find.byKey(NewPasswordScreen.updateKey));
    await tester.pumpAndSettle();

    expect(submissions, ['NewPass123!']);
    expect(find.byKey(NewPasswordScreen.submitErrorKey), findsOneWidget);
    expect(
      find.text(
        "We couldn't complete the password reset. Check the recovery details and try again.",
      ),
      findsOneWidget,
    );
    expect(find.byType(NewPasswordScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
