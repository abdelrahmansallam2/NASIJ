import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/auth/registration/screens/choose_role_screen.dart';
import 'package:nasij/features/onboarding/screens/create_screen.dart';
import 'package:nasij/features/onboarding/screens/preview_screen.dart';
import 'package:nasij/features/onboarding/screens/together_screen.dart';
import 'package:nasij/features/onboarding/screens/welcome_screen.dart';
import 'package:nasij/features/onboarding/widgets/nasij_background_glows.dart';
import 'package:nasij/l10n/app_localizations.dart';

Widget _app(Widget child, {double topInset = 0}) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        padding: EdgeInsets.only(top: topInset),
      ),
      child: child,
    ),
  );
}

void main() {
  testWidgets('NasijBackgroundGlows places two glows at 390x844 spec bounds', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(size: Size(390, 844)),
          child: SizedBox(width: 390, height: 844, child: NasijBackgroundGlows()),
        ),
      ),
    );

    expect(find.byKey(NasijBackgroundGlows.upperKey), findsOneWidget);
    expect(find.byKey(NasijBackgroundGlows.lowerKey), findsOneWidget);

    final upper = tester.widget<Positioned>(find.byKey(NasijBackgroundGlows.upperKey));
    final lower = tester.widget<Positioned>(find.byKey(NasijBackgroundGlows.lowerKey));
    final sigmaPad = NasijBackgroundGlows.blurSigma * 3;

    expect(upper.left! + sigmaPad, closeTo(NasijBackgroundGlows.upperBounds.left, 0.01));
    expect(upper.top! + sigmaPad, closeTo(NasijBackgroundGlows.upperBounds.top, 0.01));
    expect(lower.left! + sigmaPad, closeTo(NasijBackgroundGlows.lowerBounds.left, 0.01));
    expect(lower.top! + sigmaPad, closeTo(NasijBackgroundGlows.lowerBounds.top, 0.01));
    expect(upper.width! - sigmaPad * 2, closeTo(NasijBackgroundGlows.glowWidth, 0.01));
    expect(lower.height! - sigmaPad * 2, closeTo(NasijBackgroundGlows.glowHeight, 0.01));
  });

  testWidgets('Frames 02-06 use exactly one shared glow pair', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final screens = <Widget>[
      const CreateScreen(),
      const PreviewScreen(),
      const TogetherScreen(),
      const WelcomeScreen(),
      const ChooseRoleScreen(),
    ];

    for (final screen in screens) {
      await tester.pumpWidget(_app(screen, topInset: 48));
      expect(find.byType(NasijBackgroundGlows), findsOneWidget,
          reason: screen.runtimeType.toString());
      expect(find.byKey(NasijBackgroundGlows.upperKey), findsOneWidget);
      expect(find.byKey(NasijBackgroundGlows.lowerKey), findsOneWidget);
    }
  });
}
