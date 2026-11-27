import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/onboarding/screens/splash_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

void main() {
  testWidgets('splash shows GIF logo and completes once', (tester) async {
    var calls = 0;
    await tester.pumpWidget(_app(SplashScreen(onFinished: () => calls++)));
    await tester.pump();
    expect(find.byKey(SplashScreen.logoKey), findsOneWidget);
    await tester.pump(SplashScreen.totalDuration);
    await tester.pump(const Duration(milliseconds: 200));
    expect(calls, 1);
  });

  testWidgets('reduced motion shows logo immediately and completes once', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _app(SplashScreen(onFinished: () => calls++)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(calls, 1);
    expect(find.byKey(SplashScreen.logoKey), findsOneWidget);
  });

  testWidgets('rebuild does not restart animation', (tester) async {
    var calls = 0;
    final locale = ValueNotifier(const Locale('en'));
    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: locale,
        builder: (context, loc, _) => MaterialApp(
          locale: loc,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SplashScreen(onFinished: () => calls++),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    locale.value = const Locale('ar');
    await tester.pump();
    await tester.pump(SplashScreen.totalDuration);
    expect(calls, 1);
  });
}
