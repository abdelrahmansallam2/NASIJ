import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/onboarding/screens/create_screen.dart';
import 'package:nasij/features/onboarding/screens/preview_screen.dart';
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

class _TestFlow extends StatefulWidget {
  const _TestFlow();
  @override
  State<_TestFlow> createState() => _TestFlowState();
}

class _TestFlowState extends State<_TestFlow> {
  bool showCreate = false;
  bool navigating = false;
  @override
  Widget build(BuildContext context) {
    if (showCreate) {
      return CreateScreen(
        onContinue: () {
          if (navigating) return;
          navigating = true;
          Navigator.of(context)
              .push<void>(
                MaterialPageRoute(builder: (_) => const PreviewScreen()),
              )
              .whenComplete(() {
                navigating = false;
              });
        },
      );
    }
    return SplashScreen(
      onFinished: () {
        if (mounted) setState(() => showCreate = true);
      },
      codecLoader: _fakeLoader,
    );
  }
}

Future<void> _toCreate(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    const MaterialApp(
      locale: Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: _TestFlow(),
    ),
  );
  await tester.pump();
  await tester.pump();
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
  await tester.pump(const Duration(milliseconds: 1000));
  expect(find.byType(CreateScreen), findsOneWidget);
}

void main() {
  testWidgets('Continue on Create opens Preview once', (tester) async {
    await _toCreate(tester);
    final button = tester.widget<FilledButton>(
      find.byKey(CreateScreen.continueKey),
    );
    button.onPressed!();
    await tester.pumpAndSettle();
    expect(find.byType(PreviewScreen), findsOneWidget);
  });

  testWidgets('Back from Preview returns to Create', (tester) async {
    await _toCreate(tester);
    tester
        .widget<FilledButton>(find.byKey(CreateScreen.continueKey))
        .onPressed!();
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.byType(PreviewScreen), findsNothing);
    expect(find.byType(CreateScreen), findsOneWidget);
  });

  testWidgets('Rapid Continue taps push Preview only once', (tester) async {
    await _toCreate(tester);
    final onPressed = tester
        .widget<FilledButton>(find.byKey(CreateScreen.continueKey))
        .onPressed!;
    onPressed();
    onPressed();
    onPressed();
    await tester.pumpAndSettle();
    expect(find.byType(PreviewScreen), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.byType(CreateScreen), findsOneWidget);
  });
}
