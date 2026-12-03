import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/app.dart';
import 'package:nasij/features/auth/registration/screens/choose_role_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_name_screen.dart';
import 'package:nasij/features/onboarding/screens/create_screen.dart';
import 'package:nasij/features/onboarding/screens/welcome_screen.dart';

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

Future<void> _pumpToCreate(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
  await tester.pump(const Duration(milliseconds: 1000));
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  final target = finder.first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  final rect = tester.getRect(target);
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  final center = rect.center;
  final tapPoint = Offset(
    center.dx.clamp(1.0, size.width - 1),
    center.dy.clamp(1.0, size.height - 1),
  );
  await tester.tapAt(tapPoint);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

Future<void> _openName(WidgetTester tester) async {
  await tester.pumpWidget(NasijApp(splashCodecLoader: _fakeLoader));
  await tester.pump();
  await _pumpToCreate(tester);
  await _tapVisible(tester, find.byKey(CreateScreen.skipKey));
  await _tapVisible(tester, find.byKey(WelcomeScreen.createAccountKey));
  await _tapVisible(tester, find.byKey(ChooseRoleScreen.customerKey));
  await _tapVisible(
    tester,
    find.byKey(ChooseRoleScreen.individualCustomerTypeKey),
  );
  await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));
  expect(find.byType(RegistrationNameScreen), findsOneWidget);
}

void main() {
  testWidgets('Welcome->ChooseRole->Name opens with selected role', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await _openName(tester);
    expect(find.text('Customer'), findsWidgets);
  });

  testWidgets('Change role preserves fields and updates pill on confirm', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await _openName(tester);

    await tester.enterText(
      find.byKey(RegistrationNameScreen.firstNameKey),
      'Abdel',
    );
    await _tapVisible(tester, find.byKey(RegistrationNameScreen.changeRoleKey));
    expect(find.byType(ChooseRoleScreen), findsOneWidget);
    await _tapVisible(tester, find.byKey(ChooseRoleScreen.factoryKey));
    await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));

    expect(find.byType(RegistrationNameScreen), findsOneWidget);
    expect(find.byType(ChooseRoleScreen), findsNothing);
    expect(find.text('Factory / Tailor'), findsWidgets);
    expect(find.widgetWithText(TextFormField, 'Abdel'), findsOneWidget);
  });

  testWidgets(
    'Back during role edit cancels and preserves confirmed role and names',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await _openName(tester);

      await tester.enterText(
        find.byKey(RegistrationNameScreen.firstNameKey),
        'First',
      );
      await tester.enterText(
        find.byKey(RegistrationNameScreen.lastNameKey),
        'Last',
      );
      await _tapVisible(
        tester,
        find.byKey(RegistrationNameScreen.changeRoleKey),
      );
      await _tapVisible(tester, find.byKey(ChooseRoleScreen.designerKey));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(RegistrationNameScreen), findsOneWidget);
      expect(find.text('Customer'), findsWidgets);
      expect(find.text('Designer'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'First'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Last'), findsOneWidget);
    },
  );
}
