import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/main_demo.dart';
import 'package:nasij/features/design_request/screens/journey_screen.dart';
import 'package:nasij/features/design_request/models/design_request_draft.dart';

const direct = 'direct + + +';
const size = '$direct + +';
const board = '$size later';
const prefs = '$board +';
const capture = 'photo library + all +';
final paths = [
  '$board + +',
  '$size global M + +',
  '$size savedSize + + +',
  '$size guided plus + + + + + + +',
  'direct dress + + + + + guided + + + + + + + + +',
  '$size guided plus finish size guided + + + + + + +',
  '$capture + + + later + +',
  'photo camera + shape + + + + later + +',
  'photo saved + color + + + + later + +',
  '$capture different shirt + + + + + later + +',
  'discover wedding + + + + + later + +',
  'idea write input + + + + + + later + +',
  'idea record + + + + + + + later + +',
  'direct shirt + elegant + + + + later + +',
  '$direct color rose + + + later + +',
  '$direct color more terra + + + later + +',
  '$direct fabric warm + + + later + +',
  '$direct fabric material linen + + later + +',
  for (final p in [
    'pocket flap',
    'sleeve elbow',
    'collar wide',
    'buttons gold',
    'length long',
    'backside vented',
  ])
    '$direct details $p + + later + +',
  for (final p in [
    'logo + left',
    'initials + right',
    'embroidery upper',
    'print hem',
  ])
    '$direct extras $p + + later + +',
  for (final f in ['fitted', 'relaxed', 'oversized'])
    '$direct + $f + later + +',
  '$prefs deadline week +',
  '$prefs budget amount input + +',
  '$prefs notes light +',
  '$board color sand + + +',
  'save + $prefs +',
  'designers omar $prefs +',
  '$direct color sage + fabric material silk details buttons matching extras initials + hem + fitted + global S + deadline month budget amount input + notes layers +',
];
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  if (find.byKey(const ValueKey('screen-welcome')).evaluate().isNotEmpty) {
    await tester.pump(const Duration(milliseconds: 650));
  } else {
    await tester.pumpAndSettle();
  }
}

void main() {
  for (int i = 0; i < paths.length; i++) {
    testWidgets('Journey ${i + 1} • ${paths[i]}', (tester) async {
      tester.view.physicalSize = i == 37
          ? const Size(320, 640)
          : const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(DemoApp(arabic: i == 37, dark: i == 37));
      await settle(tester);
      for (final id in 'designer-detail-portfolio + ${paths[i]} + +'.split(
        ' ',
      )) {
        if (id == 'input') {
          await tester.enterText(find.byType(TextFormField), '1500');
        } else {
          final button = find.byKey(ValueKey(id == '+' ? 'continue' : id));
          expect(button, findsOneWidget, reason: 'step $id');
          await tester.ensureVisible(button);
          await settle(tester);
          await tester.tap(button, warnIfMissed: true);
        }
        await settle(tester);
        expect(tester.takeException(), isNull);
      }
      expect(find.byKey(const ValueKey('screen-track')), findsOneWidget);
      final d = tester
          .widget<JourneyScreen>(find.byType(JourneyScreen))
          .controller
          .draft!;
      expect(d.lifecycle, DraftLifecycle.submitted);
      if (i == 37) {
        expect((d.budget as Selected<BudgetAmount>).value.piasters, 150000);
        expect((d.globalSize as Selected<GlobalSize>).value, GlobalSize.s);
      }
      if (i == 4) expect(d.measurementProgress.values.length, 6);
      if (i == 36) expect(d.selectedDesignerId, 'omar');
      await tester.tap(find.byKey(const ValueKey('close')));
      await settle(tester);
      expect(find.byType(JourneyScreen), findsNothing);
    });
  }
}
