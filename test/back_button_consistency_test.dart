import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/registration/models/choose_role_option.dart';
import 'package:nasij/features/auth/registration/models/registration_draft.dart';
import 'package:nasij/features/auth/registration/screens/choose_role_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_contact_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_name_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_password_screen.dart';
import 'package:nasij/features/auth/registration/screens/verify_email_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';
import 'package:nasij/shared/widgets/nasij_back_button.dart';

const _draft = RegistrationDraft(
  role: ChooseRoleOption.customer,
  email: 'alex@example.com',
);

Widget _screen(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(390, 844),
        padding: EdgeInsets.only(top: 44),
      ),
      child: child,
    ),
  );
}

void _expectClose(double actual, double expected, String label) {
  expect(
    actual,
    closeTo(expected, 1),
    reason: '$label: expected $expected, got $actual',
  );
}

void main() {
  testWidgets(
    'all registration back arrows use the shared Figma-style button',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final screens = <(String, Widget Function(VoidCallback), Key)>[
        (
          'choose role',
          (onBack) => ChooseRoleScreen(onBack: onBack),
          ChooseRoleScreen.backKey,
        ),
        (
          'name',
          (onBack) =>
              RegistrationNameScreen(initialDraft: _draft, onBack: onBack),
          RegistrationNameScreen.backKey,
        ),
        (
          'contact',
          (onBack) => RegistrationContactScreen(
            initialDraft: _draft,
            onBack: (_) => onBack(),
          ),
          RegistrationContactScreen.backKey,
        ),
        (
          'password',
          (onBack) => RegistrationPasswordScreen(
            initialDraft: _draft,
            onBack: (_) => onBack(),
          ),
          RegistrationPasswordScreen.backKey,
        ),
        (
          'verify email',
          (onBack) =>
              VerifyEmailScreen(initialDraft: _draft, onBack: (_) => onBack()),
          VerifyEmailScreen.backKey,
        ),
      ];

      for (final entry in screens) {
        final label = entry.$1;
        final key = entry.$3;
        var taps = 0;
        await tester.pumpWidget(_screen(entry.$2(() => taps++)));
        await tester.pump();

        final button = find.byKey(key);
        expect(button, findsOneWidget, reason: '$label back button missing');
        expect(
          tester.widget<NasijBackButton>(button),
          isA<NasijBackButton>(),
          reason: '$label does not use NasijBackButton',
        );

        final rect = tester.getRect(button);
        _expectClose(rect.left, 16, '$label back x');
        _expectClose(rect.top, 52, '$label back y');
        _expectClose(rect.width, 48, '$label back width');
        _expectClose(rect.height, 48, '$label back height');

        final icon = tester.widget<Icon>(
          find.descendant(of: button, matching: find.byType(Icon)),
        );
        expect(
          icon.color,
          NasijBackButton.defaultColor,
          reason: '$label color',
        );
        expect(icon.size, 24, reason: '$label icon size');

        await tester.tap(button);
        await tester.pump();
        expect(taps, 1, reason: '$label back callback');
      }
    },
  );
}
