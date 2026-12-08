import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/registration/screens/account_ready_screen.dart';
import 'package:nasij/features/onboarding/widgets/nasij_background_glows.dart';
import 'package:nasij/l10n/app_localizations.dart';

Future<void> _pumpScreen(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  VoidCallback? onContinue,
  Size size = const Size(390, 844),
  double topInset = 44,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          padding: EdgeInsets.only(top: topInset),
        ),
        child: AccountReadyScreen(onContinue: onContinue),
      ),
    ),
  );
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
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
    _setViewport(tester, const Size(390, 844));
    await _pumpScreen(tester);
    await tester.pump();

    Rect rect(Key key) => tester.getRect(find.byKey(key));

    final header = rect(AccountReadyScreen.headerKey);
    _expectClose(header.left, 0, 'header x');
    _expectClose(header.top, 44, 'header y');
    _expectClose(header.width, 390, 'header width');
    _expectClose(header.height, 56, 'header height');

    final badge = rect(AccountReadyScreen.badgeKey);
    _expectClose(badge.left, 72, 'badge x');
    _expectClose(badge.top, 144, 'badge y');
    _expectClose(badge.width, 246, 'badge width');
    _expectClose(badge.height, 246, 'badge height');

    final title = rect(AccountReadyScreen.titleKey);
    _expectClose(title.left, 24, 'title x');
    _expectClose(title.top, 392, 'title y');
    _expectClose(title.width, 342, 'title width');
    _expectClose(title.height, 68, 'title height');

    final subtitle = rect(AccountReadyScreen.subtitleKey);
    _expectClose(subtitle.left, 24, 'subtitle x');
    _expectClose(subtitle.top, 482, 'subtitle y');
    _expectClose(subtitle.width, 342, 'subtitle width');
    _expectClose(subtitle.height, 24, 'subtitle height');

    final button = rect(AccountReadyScreen.continueKey);
    _expectClose(button.left, 24, 'button x');
    _expectClose(button.top, 700, 'button y');
    _expectClose(button.width, 342, 'button width');
    _expectClose(button.height, 56, 'button height');
    _expectClose(button.bottom, 756, 'button bottom');
    _expectClose(844 - button.bottom, 88, 'bottom spacing');
  });

  testWidgets('Frame 11 uses the approval badge asset and fixed glow', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    await _pumpScreen(tester);
    await tester.pump();

    final image = tester.widget<Image>(find.byKey(AccountReadyScreen.badgeKey));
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

  testWidgets('Frame 11 uses exact Inter weights and Arabic fallback', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    await _pumpScreen(tester);
    await tester.pump();

    TextStyle textStyle(Key key) => tester.widget<Text>(find.byKey(key)).style!;

    final title = textStyle(AccountReadyScreen.titleKey);
    expect(title.fontFamily, 'Inter');
    expect(title.fontWeight!.value, 650);
    expect(title.fontVariations, isNull);
    expect(title.fontFamilyFallback, contains('Noto Sans Arabic'));
    expect(title.fontSize, closeTo(28, 0.01));
    expect(title.height, closeTo(34 / 28, 0.000001));
    expect(title.color, const Color(0xFF202020));

    final subtitle = textStyle(AccountReadyScreen.subtitleKey);
    expect(subtitle.fontWeight!.value, 400);
    expect(subtitle.fontVariations, isNull);
    expect(subtitle.fontFamilyFallback, contains('Noto Sans Arabic'));
    expect(subtitle.fontSize, closeTo(16, 0.01));
    expect(subtitle.height, closeTo(24 / 16, 0.000001));
    expect(subtitle.color, const Color(0xFF555555));

    final button = tester.widget<FilledButton>(
      find.byKey(AccountReadyScreen.continueKey),
    );
    final buttonStyle = button.style!.textStyle!.resolve(const {})!;
    expect(buttonStyle.fontWeight!.value, 600);
    expect(buttonStyle.fontVariations, isNull);
    expect(buttonStyle.fontFamilyFallback, contains('Noto Sans Arabic'));
    expect(buttonStyle.fontSize, closeTo(16, 0.01));
    expect(buttonStyle.height, closeTo(24 / 16, 0.000001));
  });

  testWidgets('Frame 11 glows keep their native size and target centers', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    await _pumpScreen(tester);
    await tester.pump();

    Rect glowRect(Key key) => tester.getRect(
      find.descendant(of: find.byKey(key), matching: find.byType(Image)),
    );

    final upper = glowRect(NasijBackgroundGlows.upperKey);
    _expectClose(upper.left, 226.52, 'upper glow x');
    _expectClose(upper.top, 0.34, 'upper glow y');
    _expectClose(upper.width, 204, 'upper glow width');
    _expectClose(upper.height, 452, 'upper glow height');
    final upperCenter = upper.topLeft + const Offset(148.48, 213.66);
    _expectClose(upperCenter.dx, 375, 'upper glow visual center x');
    _expectClose(upperCenter.dy, 214, 'upper glow visual center y');

    final lower = glowRect(NasijBackgroundGlows.lowerKey);
    _expectClose(lower.left, -31.83, 'lower glow x');
    _expectClose(lower.top, 320.34, 'lower glow y');
    _expectClose(lower.width, 222, 'lower glow width');
    _expectClose(lower.height, 476, 'lower glow height');
    final lowerCenter = lower.topLeft + const Offset(62.83, 237.66);
    _expectClose(lowerCenter.dx, 31, 'lower glow visual center x');
    _expectClose(lowerCenter.dy, 558, 'lower glow visual center y');

    expect(find.byType(ImageFiltered), findsNothing);
  });

  testWidgets('Frame 11 stays usable at 320x568', (tester) async {
    const size = Size(320, 568);
    _setViewport(tester, size);
    var tapped = false;
    await _pumpScreen(
      tester,
      size: size,
      topInset: 24,
      onContinue: () => tapped = true,
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    _expectClose(
      tester.getRect(find.byKey(AccountReadyScreen.badgeKey)).width,
      246 * size.width / 390,
      'small badge width',
    );

    final button = find.byKey(AccountReadyScreen.continueKey);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(button);
    expect(tapped, isTrue);
  });

  testWidgets('Frame 11 copy is localized and readable in Arabic', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    await _pumpScreen(tester, locale: const Locale('ar'));
    await tester.pump();

    expect(find.text('حسابك\nجاهز.'), findsOneWidget);
    expect(find.text('لتبدأ إبداعك القادم.'), findsOneWidget);
    expect(find.text('اذهب إلى الرئيسية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Frame 11 action invokes the injected callback', (tester) async {
    _setViewport(tester, const Size(390, 844));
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

  testWidgets('Frame 11 lays out with loaded Inter at common sizes', (
    tester,
  ) async {
    final loader = FontLoader('Inter')
      ..addFont(
        rootBundle.load('assets/fonts/Inter-VariableFont_opsz,wght.ttf'),
      );
    await loader.load();

    final weightWidths = <double>{};
    for (final weight in const <int>[400, 500, 600, 650]) {
      final painter = TextPainter(
        text: TextSpan(
          text: 'NASIJ',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 28,
            fontWeight: FontWeight(weight),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      weightWidths.add(painter.width);
    }
    expect(weightWidths, hasLength(4));

    for (final size in const <Size>[Size(390, 844), Size(320, 568)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;

      await _pumpScreen(
        tester,
        size: size,
        topInset: size.width < 390 ? 24 : 44,
        locale: const Locale('ar'),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byKey(AccountReadyScreen.titleKey), findsOneWidget);
      expect(find.byKey(AccountReadyScreen.subtitleKey), findsOneWidget);
      expect(find.byKey(AccountReadyScreen.continueKey), findsOneWidget);
      _expectClose(
        tester.getRect(find.byKey(AccountReadyScreen.titleKey)).height,
        68 * size.width / 390,
        'loaded font title height',
      );
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
