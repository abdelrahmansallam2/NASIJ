import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/customer_home/customer_home_screen.dart';
import 'package:nasij/features/customer_home/screens/atelier_destinations.dart';
import 'package:nasij/features/design_request/models/design_request_draft.dart';
import 'package:nasij/features/design_request/screens/journey_screen.dart';
import 'package:nasij/main_demo.dart';

Future<void> launch(WidgetTester t) async {
  t.view.physicalSize = const Size(375, 780);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(const DemoApp());
  await settle(t);
}

Future<void> tap(WidgetTester t, String keys) async {
  for (final key in keys.split(' ')) {
    final f = find.byKey(ValueKey(key == '+' ? 'continue' : key));
    await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
    await settle(t);
    await t.tap(f);
    await settle(t);
    expect(t.takeException(), isNull);
  }
}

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
  testWidgets('Floating garment, swipe, favourite, tab switching and restart', (
    t,
  ) async {
    await launch(t);
    await tap(t, 'designer-detail-portfolio');
    final art = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName.endsWith('garments_blazer.png'),
    );
    final before = t.getCenter(art.last);
    await t.pump(const Duration(milliseconds: 420));
    expect(t.getCenter(art.last).dy, lessThan(before.dy));
    await tap(t, '+ direct');
    await t.flingFrom(const Offset(175, 340), const Offset(-130, 0), 700);
    await settle(t);
    final c = t.widget<JourneyScreen>(find.byType(JourneyScreen)).controller;
    expect(
      (c.draft!.garment as Selected<GarmentType>).value,
      GarmentType.dress,
    );
    await tap(
      t,
      '+ nextLook like + + color fabric material silk + regular + later + + + + +',
    );
    expect(find.byKey(const ValueKey('screen-welcome')), findsOneWidget);
    expect(c.draft!.lifecycle, DraftLifecycle.inProgress);
    await tap(t, 'back');
  });

  testWidgets('Home and auxiliary routes are connected', (t) async {
    await launch(t);
    for (final key in [
      'designer-detail-menu',
      'designer-detail-notifications',
      'designer-detail-settings',
      'designer-detail-preview',
      'designer-detail-read-reviews',
      'designer-detail-see-all',
      'designer-detail-portfolio-0',
      'customer-home-tab-projects',
      'customer-home-tab-inbox',
    ]) {
      await tap(t, key);
      expect(find.byType(AtelierDestination), findsOneWidget);
      await t.binding.handlePopRoute();
      await settle(t);
    }
    await tap(t, 'customer-home-tab-home');
    expect(find.byType(CustomerHomeScreen), findsOneWidget);
    await tap(t, 'customer-home-tab-create');
    expect(find.byType(JourneyScreen), findsOneWidget);
  });
  testWidgets('cancel color, save, exit, reopen, resume and back', (t) async {
    await launch(t);
    await tap(
      t,
      'designer-detail-portfolio + direct dress + bold + + color rose + color olive back brief save close designer-detail-portfolio resume',
    );
    final c = t.widget<JourneyScreen>(find.byType(JourneyScreen)).controller;
    expect(
      ((c.draft!.color as Selected<DesignColor>).value as NamedDesignColor)
          .value,
      PaletteColor.rose,
    );
    expect(
      (c.draft!.garment as Selected<GarmentType>).value,
      GarmentType.dress,
    );
    await tap(t, 'back');
    expect(find.byKey(const ValueKey('screen-studio')), findsOneWidget);
    await tap(t, 'back');
    expect(find.byKey(const ValueKey('screen-preview')), findsOneWidget);
  });
  testWidgets('deadline calendar, cancel date, invalid budget and back', (
    t,
  ) async {
    await launch(t);
    await tap(
      t,
      'designer-detail-portfolio + direct + + + + + later + deadline date',
    );
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await t.tap(find.text('OK'));
    await settle(t);
    expect(
      t
          .widget<JourneyScreen>(find.byType(JourneyScreen))
          .controller
          .draft!
          .deadlineDate,
      isNotNull,
    );
    await tap(t, 'deadline date');
    await t.binding.handlePopRoute();
    await settle(t);
    await tap(t, 'back budget amount');
    await t.enterText(find.byType(TextFormField), '-10');
    await settle(t);
    expect(find.byKey(const ValueKey('continue')), findsNothing);
    await tap(t, 'back back');
    expect(find.byKey(const ValueKey('screen-preferences')), findsOneWidget);
  });
}
