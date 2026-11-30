import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/registration/screens/account_ready_screen.dart';
import 'package:nasij/features/onboarding/widgets/nasij_background_glows.dart';
import 'package:nasij/l10n/app_localizations.dart';

Future<void> _pumpScreen(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  VoidCallback? onContinue,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 844),
          padding: EdgeInsets.only(top: 44),
        ),
        child: AccountReadyScreen(onContinue: onContinue),
      ),
    ),
  );
}

void _setViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void _expectClose(double actual, double expected, String label) {
  expect(
    actual,
    closeTo(expected, 2),
    reason: '$label: expected $expected, got $actual',
  );
}

void main() {
  testWidgets('Frame 11 geometry matches the 390x844 target', (tester) async {
    _setViewport(tester);
    await _pumpScreen(tester);
    await tester.pump();

    Rect rect(Key key) => tester.getRect(find.byKey(key));

    final header = rect(AccountReadyScreen.headerKey);
    _expectClose(header.top, 44, 'header y');
    _expectClose(header.height, 56, 'header height');

    final badge = rect(AccountReadyScreen.badgeKey);
    _expectClose(badge.top, 132, 'badge y');
    _expectClose(badge.width, 246, 'badge width');
    _expectClose(badge.height, 246, 'badge height');
    _expectClose(badge.center.dx, 195, 'badge center x');

    final title = rect(AccountReadyScreen.titleKey);
    _expectClose(title.top, 398, 'title y');
    _expectClose(title.height, 68, 'title height');

    final subtitle = rect(AccountReadyScreen.subtitleKey);
    _expectClose(subtitle.top, 488, 'subtitle y');
    _expectClose(subtitle.height, 24, 'subtitle height');

    final button = rect(AccountReadyScreen.continueKey);
    _expectClose(button.left, 24, 'button x');
    _expectClose(button.top, 700, 'button y');
    _expectClose(button.width, 342, 'button width');
    _expectClose(button.height, 56, 'button height');
  });

  testWidgets('Frame 11 uses the approval badge asset and fixed glow', (
    tester,
  ) async {
    _setViewport(tester);
    await _pumpScreen(tester);
    await tester.pump();

    final image = tester.widget<Image>(
      find.byKey(AccountReadyScreen.badgeKey),
    );
    expect(
      image.image,
      isA<AssetImage>().having(
        (asset) => asset.assetName,
        'assetName',
        'assets/icons/account_ready_badge.png',
      ),
    );
    expect(find.byType(NasijBackgroundGlows), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byType(NasijBackgroundGlows),
        matching: find.byType(SingleChildScrollView),
      ),
      findsNothing,
    );
  });

  testWidgets('Frame 11 copy is localized and readable in Arabic', (
    tester,
  ) async {
    _setViewport(tester);
    await _pumpScreen(tester, locale: const Locale('ar'));
    await tester.pump();

    expect(find.text('حسابك\nجاهز.'), findsOneWidget);
    expect(find.text('لتبدأ إبداعك القادم.'), findsOneWidget);
    expect(find.text('اذهب إلى الرئيسية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Frame 11 action invokes the injected callback', (tester) async {
    _setViewport(tester);
    var tapped = false;
    await _pumpScreen(tester, onContinue: () => tapped = true);
    await tester.pump();

    final button = tester.widget<FilledButton>(
      find.byKey(AccountReadyScreen.continueKey),
    );
    expect(button.onPressed, isNotNull);
    expect(
      button.style!.backgroundColor!.resolve(const {}),
      const Color(0xFF164B3F),
    );

    await tester.tap(find.byKey(AccountReadyScreen.continueKey));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
