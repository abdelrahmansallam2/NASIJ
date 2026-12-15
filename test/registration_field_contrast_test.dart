import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/registration/models/choose_role_option.dart';
import 'package:nasij/features/auth/registration/models/registration_draft.dart';
import 'package:nasij/features/auth/registration/screens/registration_contact_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_name_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

Widget _app(Widget child, ThemeMode mode) => MaterialApp(
  theme: AppTheme.light, darkTheme: AppTheme.dark, themeMode: mode,
  locale: const Locale('en'), supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates, home: child);

void main() {
  testWidgets('registration field contrast and error states', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() { tester.view.resetPhysicalSize(); tester.view.resetDevicePixelRatio(); });

    await tester.pumpWidget(_app(const RegistrationNameScreen(
      initialDraft: RegistrationDraft(role: ChooseRoleOption.customer, firstName: 'A', lastName: 'B'),
    ), ThemeMode.light));
    await tester.pumpAndSettle();
    final first = tester.widget<EditableText>(find.descendant(of: find.byKey(RegistrationNameScreen.firstNameKey), matching: find.byType(EditableText)));
    expect(first.style.color, const Color(0xFF202020));
    final firstDec = tester.widget<TextField>(find.descendant(of: find.byKey(RegistrationNameScreen.firstNameKey), matching: find.byType(TextField))).decoration!;
    expect(firstDec.hintStyle!.color, const Color(0xFF707070));

    await tester.pumpWidget(_app(const RegistrationContactScreen(
      initialDraft: RegistrationDraft(role: ChooseRoleOption.customer, email: 'bad-email', mobileNumber: '1012345678'),
    ), ThemeMode.light));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(RegistrationContactScreen.continueKey));
    await tester.pumpAndSettle();
    final emailEditable = tester.widget<EditableText>(find.descendant(of: find.byKey(RegistrationContactScreen.emailKey), matching: find.byType(EditableText)));
    expect(emailEditable.style.color, const Color(0xFF202020));
    final emailDec = tester.widget<TextField>(find.descendant(of: find.byKey(RegistrationContactScreen.emailKey), matching: find.byType(TextField))).decoration!;
    expect(emailDec.errorStyle!.color, const Color(0xFFB3261E));
    expect((emailDec.errorBorder as OutlineInputBorder).borderSide.color, const Color(0xFFB3261E));
    expect((emailDec.focusedBorder as OutlineInputBorder).borderSide.color, const Color(0xFF164B3F));
    expect(find.text('Enter a valid email address'), findsOneWidget);
  });
}
