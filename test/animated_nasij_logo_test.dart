import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

Future<ui.Codec> _testLoader(Uint8List _) async {
  return _FakeCodec([
    _FakeFrameInfo(await _img(), const Duration(milliseconds: 40)),
    _FakeFrameInfo(await _img(), const Duration(milliseconds: 40)),
    _FakeFrameInfo(await _img(), const Duration(milliseconds: 40)),
  ]);
}

Widget _app(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
  await tester.pump(const Duration(milliseconds: 1000));
}

void main() {
  testWidgets('splash shows GIF logo and completes once', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      _app(SplashScreen(onFinished: () => calls++, codecLoader: _testLoader)),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byKey(SplashScreen.logoKey), findsOneWidget);
    await _pumpFrames(tester);
    expect(calls, 1);
  });

  testWidgets('reduced motion shows logo immediately and completes once', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _app(
          SplashScreen(onFinished: () => calls++, codecLoader: _testLoader),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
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
          home: SplashScreen(
            onFinished: () => calls++,
            codecLoader: _testLoader,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    locale.value = const Locale('ar');
    await tester.pump();
    await _pumpFrames(tester);
    expect(calls, 1);
  });
}
