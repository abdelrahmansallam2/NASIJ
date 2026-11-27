import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/onboarding/screens/splash_screen.dart';
import 'package:nasij/features/onboarding/widgets/animated_nasij_logo.dart';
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
  testWidgets('completion callback fires once after animation', (tester) async {
    var calls = 0;
    await tester.pumpWidget(_app(SplashScreen(onFinished: () => calls++)));
    await tester.pump();
    await tester.pump(NasijSplashTiming.totalDuration);
    await tester.pump(const Duration(milliseconds: 200));
    expect(calls, 1);
  });

  testWidgets('reduced motion shows final logo and caption immediately', (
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
    final opacity = tester.widget<Opacity>(
      find
          .ancestor(
            of: find.byKey(SplashScreen.captionKey),
            matching: find.byType(Opacity),
          )
          .first,
    );
    expect(opacity.opacity, 1.0);
  });

  testWidgets(
    'caption is hidden initially, partial during reveal, visible at end',
    (tester) async {
      await tester.pumpWidget(_app(const SplashScreen()));
      await tester.pump();

      Opacity captionOpacity() => tester.widget<Opacity>(
        find
            .ancestor(
              of: find.byKey(SplashScreen.captionKey),
              matching: find.byType(Opacity),
            )
            .first,
      );

      expect(captionOpacity().opacity, 0.0);

      await tester.pump(
        const Duration(milliseconds: 6650),
      ); // mid caption reveal (6300-7000)
      final mid = captionOpacity().opacity;
      expect(mid, greaterThan(0.0));
      expect(mid, lessThan(1.0));

      await tester.pump(const Duration(milliseconds: 400));
      expect(captionOpacity().opacity, 1.0);
    },
  );

  testWidgets('theme/locale rebuild does not restart animation', (
    tester,
  ) async {
    var calls = 0;
    final locale = ValueNotifier(const Locale('en'));
    final themeMode = ValueNotifier(ThemeMode.light);

    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: locale,
        builder: (context, loc, _) {
          return ValueListenableBuilder<ThemeMode>(
            valueListenable: themeMode,
            builder: (context, mode, _) {
              return MaterialApp(
                locale: loc,
                themeMode: mode,
                theme: ThemeData.light(),
                darkTheme: ThemeData.dark(),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: SplashScreen(onFinished: () => calls++),
              );
            },
          );
        },
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    locale.value = const Locale('ar');
    await tester.pump();
    themeMode.value = ThemeMode.dark;
    await tester.pump();
    await tester.pump(NasijSplashTiming.totalDuration);

    expect(calls, 1);
  });
}
