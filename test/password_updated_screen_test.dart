import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/theme/app_theme.dart';
import 'package:nasij/features/auth/password_recovery/screens/password_updated_screen.dart';
import 'package:nasij/l10n/app_localizations.dart';

const _referencePath = 'references/figma/mobile-frames/16_Password_Updated.png';
const _comparisonPath =
    'references/comparisons/16_password_updated_side_by_side.png';

final _boundaryKey = UniqueKey();

Future<void> _pumpScreen(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
  double textScale = 1,
  double bottomInset = 0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          padding: EdgeInsets.only(top: size.width < 390 ? 24 : 44, bottom: 34),
          viewInsets: EdgeInsets.only(bottom: bottomInset),
          textScaler: TextScaler.linear(textScale),
        ),
        child: RepaintBoundary(
          key: _boundaryKey,
          child: const PasswordUpdatedScreen(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<ui.Image> _decode(Uint8List bytes) {
  final completer = Completer<ui.Image>();
  ui.decodeImageFromList(bytes, completer.complete);
  return completer.future;
}

Future<double> _meanAbsoluteDifference(
  ui.Image a,
  ui.Image b,
  Rect region,
) async {
  final aBytes = (await a.toByteData(
    format: ui.ImageByteFormat.rawRgba,
  ))!.buffer.asUint8List();
  final bBytes = (await b.toByteData(
    format: ui.ImageByteFormat.rawRgba,
  ))!.buffer.asUint8List();
  var total = 0;
  var count = 0;
  for (var y = region.top.floor(); y < region.bottom.floor(); y++) {
    for (var x = region.left.floor(); x < region.right.floor(); x++) {
      final i = (y * a.width + x) * 4;
      for (var channel = 0; channel < 3; channel++) {
        total += (aBytes[i + channel] - bBytes[i + channel]).abs();
        count++;
      }
    }
  }
  return count == 0 ? 0 : total / count;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Inter')
      ..addFont(
        rootBundle.load('assets/fonts/Inter-VariableFont_opsz,wght.ttf'),
      );
    await loader.load();
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await iconLoader.load();
  });

  testWidgets('Frame 16 artwork and layout match the 390x844 reference', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await _pumpScreen(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump();

    void expectRect(Key key, Rect expected, String label) {
      final actual = tester.getRect(find.byKey(key));
      expect(actual.left, closeTo(expected.left, 0.6), reason: '$label left');
      expect(actual.top, closeTo(expected.top, 0.6), reason: '$label top');
      expect(
        actual.width,
        closeTo(expected.width, 0.6),
        reason: '$label width',
      );
      expect(
        actual.height,
        closeTo(expected.height, 0.6),
        reason: '$label height',
      );
    }

    expectRect(
      PasswordUpdatedScreen.headerKey,
      const Rect.fromLTWH(0, 44, 390, 56),
      'header',
    );
    expectRect(
      PasswordUpdatedScreen.badgeKey,
      const Rect.fromLTWH(26.969, 116, 278, 278),
      'approval badge',
    );
    expectRect(
      PasswordUpdatedScreen.padlockKey,
      const Rect.fromLTWH(165.969, 177.419, 195.031, 195.031),
      'padlock',
    );
    expectRect(
      PasswordUpdatedScreen.artworkKey,
      const Rect.fromLTWH(26.969, 116, 334.031, 278),
      'artwork container',
    );
    final artworkRect = tester.getRect(
      find.byKey(PasswordUpdatedScreen.artworkKey),
    );
    final padlockRect = tester.getRect(
      find.byKey(PasswordUpdatedScreen.padlockKey),
    );
    expect(
      artworkRect.left <= padlockRect.left &&
          artworkRect.top <= padlockRect.top &&
          artworkRect.right >= padlockRect.right &&
          artworkRect.bottom >= padlockRect.bottom,
      isTrue,
      reason:
          'artwork container must enclose the full padlock including shadow',
    );
    expectRect(
      PasswordUpdatedScreen.titleKey,
      const Rect.fromLTWH(24, 400, 342, 34),
      'title',
    );
    expectRect(
      PasswordUpdatedScreen.subtitleKey,
      const Rect.fromLTWH(24, 454, 342, 24),
      'subtitle',
    );
    expectRect(
      PasswordUpdatedScreen.backToSignInKey,
      const Rect.fromLTWH(24, 700, 342, 56),
      'back to sign in button',
    );

    final title = tester.widget<Text>(
      find.byKey(PasswordUpdatedScreen.titleKey),
    );
    expect(title.style!.fontVariations, const [FontVariation.weight(650)]);
    expect(find.byKey(PasswordUpdatedScreen.padlockKey), findsOneWidget);
    expect(tester.takeException(), isNull);

    await expectLater(
      find.byType(PasswordUpdatedScreen),
      matchesGoldenFile(
        Platform.isLinux
            ? 'goldens/linux/frame16_flutter.png'
            : 'goldens/frame16_flutter.png',
      ),
    );
  });

  testWidgets(
    'small Arabic layout with keyboard and larger text stays readable',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await _pumpScreen(
        tester,
        size: const Size(320, 568),
        locale: const Locale('ar'),
        textScale: 1.35,
        bottomInset: 250,
      );

      await tester.ensureVisible(
        find.byKey(PasswordUpdatedScreen.backToSignInKey),
      );
      await tester.pumpAndSettle();
      final button = tester.getRect(
        find.byKey(PasswordUpdatedScreen.backToSignInKey),
      );
      expect(button.top, greaterThanOrEqualTo(-2));
      expect(button.bottom, lessThanOrEqualTo(570));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('writes a headless side-by-side comparison PNG', (tester) async {
    const goldenPath = 'test/goldens/frame16_flutter.png';
    final referenceBytes = (await tester.runAsync(
      () => File(_referencePath).readAsBytes(),
    ))!;
    final capturedBytes = (await tester.runAsync(
      () => File(goldenPath).readAsBytes(),
    ))!;
    final reference = (await tester.runAsync(() => _decode(referenceBytes)))!;
    final captured = (await tester.runAsync(() => _decode(capturedBytes)))!;
    expect(reference.width, 390);
    expect(reference.height, 844);
    expect(captured.width, 390);
    expect(captured.height, 844);

    final gap = 16;
    final composite = (await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(
        Rect.fromLTWH(
          0,
          0,
          (reference.width + captured.width + gap).toDouble(),
          reference.height.toDouble(),
        ),
        Paint()..color = const Color(0xFFFFFFFF),
      );
      canvas.drawImage(reference, Offset.zero, Paint());
      canvas.drawImage(
        captured,
        Offset(reference.width + gap.toDouble(), 0),
        Paint(),
      );
      return recorder.endRecording().toImage(
        reference.width + captured.width + gap,
        reference.height,
      );
    }))!;
    final pngBytes = (await tester.runAsync(
      () => composite.toByteData(format: ui.ImageByteFormat.png),
    ))!;
    final file = File(_comparisonPath);
    await tester.runAsync(
      () => file.writeAsBytes(pngBytes.buffer.asUint8List()),
    );

    final artworkDiff = (await tester.runAsync(
      () => _meanAbsoluteDifference(
        reference,
        captured,
        const Rect.fromLTWH(20, 110, 350, 290),
      ),
    ))!;
    final padlockRightDiff = (await tester.runAsync(
      () => _meanAbsoluteDifference(
        reference,
        captured,
        const Rect.fromLTWH(330, 170, 36, 208),
      ),
    ))!;
    final fullDiff = (await tester.runAsync(
      () => _meanAbsoluteDifference(
        reference,
        captured,
        const Rect.fromLTWH(0, 0, 390, 844),
      ),
    ))!;
    debugPrint(
      'Frame 16 comparison: ${file.path}; artwork MAD=$artworkDiff; padlock right-edge MAD=$padlockRightDiff; full MAD=$fullDiff',
    );
    expect((await tester.runAsync(() => file.exists()))!, isTrue);
  });
}
