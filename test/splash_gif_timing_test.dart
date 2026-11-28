import 'dart:async';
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
  _FakeCodec(this._frames);
  final List<_FakeFrameInfo> _frames;
  int _i = 0;
  final Completer<void> firstFrameGate = Completer<void>();
  @override
  int get frameCount => _frames.length;
  @override
  int get repetitionCount => 0;
  @override
  Future<ui.FrameInfo> getNextFrame() async {
    if (_i == 0) await firstFrameGate.future;
    final f = _frames[_i % _frames.length];
    _i++;
    return f;
  }

  @override
  void dispose() {}
}

Future<ui.Image> _img() async {
  final r = ui.PictureRecorder();
  final c = Canvas(r);
  c.drawRect(
    const Rect.fromLTWH(0, 0, 1, 1),
    Paint()..color = const Color(0xFFFFFFFF),
  );
  return r.endRecording().toImage(1, 1);
}

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  testWidgets('splash waits for actual gif playback, not old timeout', (
    tester,
  ) async {
    var calls = 0;
    final frames = <_FakeFrameInfo>[];
    for (var i = 0; i < 5; i++) {
      frames.add(
        _FakeFrameInfo(await _img(), const Duration(milliseconds: 1000)),
      );
    }
    final codec = _FakeCodec(frames);

    await tester.pumpWidget(
      _app(
        SplashScreen(
          onFinished: () => calls++,
          codecLoader: (_) async => codec,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    // Old timeout passes but first frame still gated
    await tester.pump(const Duration(milliseconds: 4600));
    expect(calls, 0);

    codec.firstFrameGate.complete();
    await tester.pump();
    await tester.pump(); // show frame 1
    expect(calls, 0);

    // 5 frames * 1000ms = 5000ms. After frame 1 shown, 4 more frame timers + last hold.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pump();
    }
    // caption lead is 820ms; ensure caption done
    await tester.pump(const Duration(milliseconds: 1000));
    expect(calls, 1);
  });
}
