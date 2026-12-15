import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/settings/app_settings_controller.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/onboarding/screens/create_screen.dart';
import 'package:nasij/features/onboarding/screens/splash_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

class _FakeFrameInfo implements ui.FrameInfo {
  _FakeFrameInfo(this.image, this.duration);
  @override
  final ui.Image image;
  @override
  final Duration duration;
}

class _FakeCodec implements ui.Codec {
  _FakeCodec(this.frames);
  final List<_FakeFrameInfo> frames;
  int i = 0;
  @override
  int get frameCount => frames.length;
  @override
  int get repetitionCount => 0;
  @override
  Future<ui.FrameInfo> getNextFrame() async {
    final f = frames[i.clamp(0, frames.length - 1)];
    i++;
    return f;
  }

  @override
  void dispose() {}
}

Future<ui.Image> _img() async {
  final r = ui.PictureRecorder();
  Canvas(r).drawRect(const Rect.fromLTWH(0, 0, 1, 1), Paint());
  return r.endRecording().toImage(1, 1);
}

Future<ui.Codec> _fakeLoader(Uint8List _) async => _FakeCodec([
  _FakeFrameInfo(await _img(), const Duration(milliseconds: 40)),
  _FakeFrameInfo(await _img(), const Duration(milliseconds: 40)),
  _FakeFrameInfo(await _img(), const Duration(milliseconds: 40)),
]);

Widget _appWithCreate({required Locale locale}) {
  final c = AppSettingsController();
  c.setLocale(locale);
  return AnimatedBuilder(
    animation: c,
    builder: (context, _) => MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: c.themeMode,
      locale: c.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const CreateScreen(),
    ),
  );
}

Future<void> _pumpToEnd(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
  await tester.pump(const Duration(milliseconds: 1000));
}

void main() {
  testWidgets('splash transitions to create once after completion', (
    tester,
  ) async {
    var showCreate = false;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: StatefulBuilder(
          builder: (context, setState) {
            if (showCreate) return const CreateScreen();
            return SplashScreen(
              onFinished: () => setState(() => showCreate = true),
              codecLoader: _fakeLoader,
            );
          },
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(CreateScreen), findsNothing);
    await _pumpToEnd(tester);
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(CreateScreen), findsOneWidget);
  });

  testWidgets('create renders English content and actions', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_appWithCreate(locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('Bring your ideas\nto life.'), findsOneWidget);
    expect(
      find.text(
        'Start with a sketch or reference.\nDevelop it with a designer.',
      ),
      findsOneWidget,
    );
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.byKey(CreateScreen.sketchKey), findsOneWidget);
    expect(find.byKey(CreateScreen.shirtKey), findsOneWidget);
  });

  testWidgets('create renders Arabic RTL without flipping artwork', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_appWithCreate(locale: const Locale('ar')));
    await tester.pumpAndSettle();

    expect(find.text('حوّل أفكارك\nإلى واقع.'), findsOneWidget);
    expect(find.text('تخطّي'), findsOneWidget);
    expect(find.text('متابعة'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(CreateScreen))),
      TextDirection.rtl,
    );
    final sketch = tester.getTopLeft(find.byKey(CreateScreen.sketchKey));
    final shirt = tester.getTopLeft(find.byKey(CreateScreen.shirtKey));
    expect(shirt.dx, greaterThan(sketch.dx));
  });

  testWidgets('create remains usable on smaller viewport', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_appWithCreate(locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(CreateScreen.continueKey), findsOneWidget);
    expect(find.byKey(CreateScreen.signInKey), findsOneWidget);
  });
}
