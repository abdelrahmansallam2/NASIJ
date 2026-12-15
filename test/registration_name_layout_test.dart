import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/auth/registration/models/choose_role_option.dart';
import 'package:nasij/features/auth/registration/models/registration_draft.dart';
import 'package:nasij/features/auth/registration/screens/registration_name_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

Widget _app({required Locale locale, required Size size, double bottomInset = 0}) {
  return MaterialApp(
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
        padding: const EdgeInsets.only(top: 47, bottom: 34),
        viewInsets: EdgeInsets.only(bottom: bottomInset),
      ),
      child: const RegistrationNameScreen(
        initialDraft: RegistrationDraft(role: ChooseRoleOption.customer),
      ),
    ),
  );
}

void main() {
  testWidgets('registration name handles small keyboard inset and Arabic layout', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(locale: const Locale('en'), size: const Size(320, 568), bottomInset: 280));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(RegistrationNameScreen.continueKey), findsOneWidget);

    await tester.pumpWidget(_app(locale: const Locale('ar'), size: const Size(390, 844)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(RegistrationNameScreen), findsOneWidget);
  });
}
