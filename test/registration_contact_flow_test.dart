import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/app/app.dart';
import 'package:nasij/l10n/app_localizations.dart';
import 'package:nasij/features/auth/registration/models/choose_role_option.dart';
import 'package:nasij/features/auth/registration/models/registration_draft.dart';
import 'package:nasij/features/auth/registration/screens/choose_role_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_contact_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_name_screen.dart';
import 'package:nasij/features/auth/registration/screens/registration_password_screen.dart';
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

Future<void> _openContact(WidgetTester tester) async {
  await tester.pumpWidget(NasijApp(splashCodecLoader: _fakeLoader));
  await tester.pump();
  await _pumpToCreate(tester);
  await _tapVisible(tester, find.byKey(CreateScreen.skipKey));
  await _tapVisible(tester, find.byKey(WelcomeScreen.createAccountKey));
  await _tapVisible(
    tester,
    find.byKey(ChooseRoleScreen.individualCustomerTypeKey),
  );
  await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));
  await tester.enterText(
    find.byKey(RegistrationNameScreen.firstNameKey),
    'Abdel',
  );
  await tester.enterText(
    find.byKey(RegistrationNameScreen.lastNameKey),
    'Sallam',
  );
  await _tapVisible(tester, find.byKey(RegistrationNameScreen.continueKey));
  expect(find.byType(RegistrationContactScreen), findsOneWidget);
}

void main() {
  testWidgets('valid name continues to contact, invalid stays on name', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(NasijApp(splashCodecLoader: _fakeLoader));
    await tester.pump();
    await _pumpToCreate(tester);
    await _tapVisible(tester, find.byKey(CreateScreen.skipKey));
    await _tapVisible(tester, find.byKey(WelcomeScreen.createAccountKey));
    await _tapVisible(
      tester,
      find.byKey(ChooseRoleScreen.individualCustomerTypeKey),
    );
    await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));
    expect(find.byType(RegistrationNameScreen), findsOneWidget);

    await _tapVisible(tester, find.byKey(RegistrationNameScreen.continueKey));
    expect(find.byType(RegistrationNameScreen), findsOneWidget);
    expect(find.text('First name is required'), findsOneWidget);
    expect(find.text('Last name is required'), findsOneWidget);

    await tester.enterText(
      find.byKey(RegistrationNameScreen.firstNameKey),
      'Abdel',
    );
    await tester.enterText(
      find.byKey(RegistrationNameScreen.lastNameKey),
      'Sallam',
    );
    await _tapVisible(tester, find.byKey(RegistrationNameScreen.continueKey));
    expect(find.byType(RegistrationContactScreen), findsOneWidget);
  });

  testWidgets('contact back and re-advance preserves draft fields', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await _openContact(tester);

    await tester.enterText(
      find.byKey(RegistrationContactScreen.emailKey),
      'a@b.com',
    );
    await tester.enterText(
      find.byKey(RegistrationContactScreen.mobileKey),
      '1012345678',
    );
    await _tapVisible(
      tester,
      find.byKey(RegistrationContactScreen.callingCodeKey),
    );
    await _tapVisible(tester, find.byKey(const Key('calling-code-SA')));
    expect(find.text('+966'), findsWidgets);

    await _tapVisible(tester, find.byKey(RegistrationContactScreen.backKey));
    expect(find.byType(RegistrationNameScreen), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Abdel'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Sallam'), findsOneWidget);

    await _tapVisible(tester, find.byKey(RegistrationNameScreen.continueKey));
    expect(find.byType(RegistrationContactScreen), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'a@b.com'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '1012345678'), findsOneWidget);
    expect(find.text('+966'), findsWidgets);
  });

  testWidgets('change role from contact preserves fields and supports cancel', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await _openContact(tester);

    await tester.enterText(
      find.byKey(RegistrationContactScreen.emailKey),
      'a@b.com',
    );
    await tester.enterText(
      find.byKey(RegistrationContactScreen.mobileKey),
      '1012345678',
    );

    await _tapVisible(
      tester,
      find.byKey(RegistrationContactScreen.changeRoleKey),
    );
    expect(find.byType(ChooseRoleScreen), findsOneWidget);
    await _tapVisible(tester, find.byKey(ChooseRoleScreen.designerKey));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(RegistrationContactScreen), findsOneWidget);
    expect(find.text('Customer'), findsWidgets);
    expect(find.widgetWithText(TextFormField, 'a@b.com'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(RegistrationContactScreen.changeRoleKey),
    );
    await _tapVisible(tester, find.byKey(ChooseRoleScreen.factoryKey));
    await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));
    expect(find.byType(RegistrationContactScreen), findsOneWidget);
    expect(find.text('Factory / Tailor'), findsWidgets);
    expect(find.widgetWithText(TextFormField, 'a@b.com'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '1012345678'), findsOneWidget);
  });

  testWidgets(
    'contact validation shows localized errors and accepts valid input',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await _openContact(tester);

      await _tapVisible(
        tester,
        find.byKey(RegistrationContactScreen.continueKey),
      );
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Mobile number is required'), findsOneWidget);

      await tester.enterText(
        find.byKey(RegistrationContactScreen.emailKey),
        'bad-email',
      );
      await tester.enterText(
        find.byKey(RegistrationContactScreen.mobileKey),
        '123',
      );
      await _tapVisible(
        tester,
        find.byKey(RegistrationContactScreen.continueKey),
      );
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(find.text('Enter a valid mobile number'), findsOneWidget);

      await tester.enterText(
        find.byKey(RegistrationContactScreen.emailKey),
        'user@example.com',
      );
      await tester.enterText(
        find.byKey(RegistrationContactScreen.mobileKey),
        '1012345678',
      );
      await _tapVisible(
        tester,
        find.byKey(RegistrationContactScreen.continueKey),
      );
      expect(find.byType(RegistrationPasswordScreen), findsOneWidget);
      expect(find.text('Enter a valid email address'), findsNothing);
      expect(find.text('Enter a valid mobile number'), findsNothing);
    },
  );

  testWidgets('Designer details validate and are captured for submission', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    RegistrationDraft? captured;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RegistrationContactScreen(
          initialDraft: const RegistrationDraft(
            role: ChooseRoleOption.designer,
            firstName: 'Ada',
            lastName: 'Lovelace',
            email: 'ada@example.com',
            callingCode: '+20',
            mobileNumber: '1012345678',
          ),
          onContinue: (draft) => captured = draft,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(RegistrationContactScreen.specializationKey),
      findsOneWidget,
    );
    expect(
      find.byKey(RegistrationContactScreen.experienceYearsKey),
      findsOneWidget,
    );
    expect(find.byKey(RegistrationContactScreen.bioKey), findsOneWidget);
    expect(find.byKey(RegistrationContactScreen.factoryNameKey), findsNothing);

    await _tapVisible(
      tester,
      find.byKey(RegistrationContactScreen.continueKey),
    );
    expect(find.text('Specialization is required.'), findsOneWidget);
    expect(find.text('Years of experience is required.'), findsOneWidget);
    expect(find.text('Bio must be 2000 characters or fewer.'), findsNothing);
    expect(captured, isNull);

    await tester.enterText(
      find.byKey(RegistrationContactScreen.specializationKey),
      ' Couture ',
    );
    await tester.enterText(
      find.byKey(RegistrationContactScreen.experienceYearsKey),
      '7',
    );
    await tester.enterText(
      find.byKey(RegistrationContactScreen.bioKey),
      'Hand-finished evening wear.',
    );
    await _tapVisible(
      tester,
      find.byKey(RegistrationContactScreen.continueKey),
    );

    expect(captured, isNotNull);
    expect(captured!.specialization, 'Couture');
    expect(captured!.experienceYears, '7');
    expect(captured!.bio, 'Hand-finished evening wear.');
  });

  testWidgets('Factory details validate required fields and capture values', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    RegistrationDraft? captured;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RegistrationContactScreen(
          initialDraft: const RegistrationDraft(
            role: ChooseRoleOption.factoryTailor,
            firstName: 'Nour',
            lastName: 'Hassan',
            email: 'nour@example.com',
            callingCode: '+20',
            mobileNumber: '1012345678',
          ),
          onContinue: (draft) => captured = draft,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(RegistrationContactScreen.factoryNameKey),
      findsOneWidget,
    );
    expect(find.byKey(RegistrationContactScreen.countryKey), findsOneWidget);
    expect(find.byKey(RegistrationContactScreen.cityKey), findsOneWidget);
    expect(find.byKey(RegistrationContactScreen.addressKey), findsOneWidget);
    expect(
      find.byKey(RegistrationContactScreen.productionCapacityKey),
      findsOneWidget,
    );
    expect(
      find.byKey(RegistrationContactScreen.specializationKey),
      findsNothing,
    );

    await _tapVisible(
      tester,
      find.byKey(RegistrationContactScreen.continueKey),
    );
    expect(find.text('Factory name is required.'), findsOneWidget);
    expect(find.text('Country is required.'), findsOneWidget);
    expect(find.text('City is required.'), findsOneWidget);
    expect(
      find.text('Monthly production capacity is required.'),
      findsOneWidget,
    );
    expect(captured, isNull);

    await tester.enterText(
      find.byKey(RegistrationContactScreen.factoryNameKey),
      ' Atelier Nour ',
    );
    await tester.enterText(
      find.byKey(RegistrationContactScreen.countryKey),
      'Egypt',
    );
    await tester.enterText(
      find.byKey(RegistrationContactScreen.cityKey),
      'Cairo',
    );
    await tester.enterText(
      find.byKey(RegistrationContactScreen.addressKey),
      '12 Nile Street',
    );
    await tester.enterText(
      find.byKey(RegistrationContactScreen.productionCapacityKey),
      '450',
    );
    await _tapVisible(
      tester,
      find.byKey(RegistrationContactScreen.continueKey),
    );

    expect(captured, isNotNull);
    expect(captured!.factoryName, 'Atelier Nour');
    expect(captured!.country, 'Egypt');
    expect(captured!.city, 'Cairo');
    expect(captured!.address, '12 Nile Street');
    expect(captured!.productionCapacityPerMonth, '450');
  });

  testWidgets('changing role clears stale Designer values from the form', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    RegistrationDraft? captured;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RegistrationContactScreen(
          initialDraft: const RegistrationDraft(
            role: ChooseRoleOption.designer,
            firstName: 'Ada',
            lastName: 'Lovelace',
            email: 'ada@example.com',
            callingCode: '+20',
            mobileNumber: '1012345678',
            specialization: 'Couture',
            experienceYears: '7',
          ),
          onContinue: (draft) => captured = draft,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _tapVisible(
      tester,
      find.byKey(RegistrationContactScreen.changeRoleKey),
    );
    await _tapVisible(tester, find.byKey(ChooseRoleScreen.factoryKey));
    await _tapVisible(tester, find.byKey(ChooseRoleScreen.continueKey));

    expect(
      find.byKey(RegistrationContactScreen.specializationKey),
      findsNothing,
    );
    final specialization = tester.widget<TextFormField>(
      find.byKey(RegistrationContactScreen.factoryNameKey),
    );
    expect(specialization.controller!.text, isEmpty);

    await tester.enterText(
      find.byKey(RegistrationContactScreen.factoryNameKey),
      'Atelier Nour',
    );
    await tester.enterText(
      find.byKey(RegistrationContactScreen.countryKey),
      'Egypt',
    );
    await tester.enterText(
      find.byKey(RegistrationContactScreen.cityKey),
      'Cairo',
    );
    await tester.enterText(
      find.byKey(RegistrationContactScreen.productionCapacityKey),
      '450',
    );
    await _tapVisible(
      tester,
      find.byKey(RegistrationContactScreen.continueKey),
    );

    expect(captured, isNotNull);
    expect(captured!.role, ChooseRoleOption.factoryTailor);
    expect(captured!.specialization, isEmpty);
    expect(captured!.experienceYears, isEmpty);
    expect(captured!.factoryName, 'Atelier Nour');
  });

  testWidgets('Designer copy is localized and lays out RTL in Arabic', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const RegistrationContactScreen(
          initialDraft: RegistrationDraft(
            role: ChooseRoleOption.designer,
            firstName: 'Ada',
            lastName: 'Lovelace',
            email: 'ada@example.com',
            callingCode: '+20',
            mobileNumber: '1012345678',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('التخصص'), findsOneWidget);
    expect(find.text('سنوات الخبرة'), findsOneWidget);
    expect(
      Directionality.of(
        tester.element(find.byKey(RegistrationContactScreen.continueKey)),
      ),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'contact helper stays below simultaneous email/mobile errors in en/ar',
    (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      Future<void> run(
        Locale locale,
        String emailError,
        String mobileError,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RegistrationContactScreen(
              initialDraft: RegistrationDraft(
                role: ChooseRoleOption.customer,
                firstName: 'A',
                lastName: 'B',
                callingCode: '+20',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(RegistrationContactScreen.emailKey),
          'bad-email',
        );
        await tester.enterText(
          find.byKey(RegistrationContactScreen.mobileKey),
          '123',
        );
        await _tapVisible(
          tester,
          find.byKey(RegistrationContactScreen.continueKey),
        );

        expect(find.text(emailError), findsOneWidget);
        expect(find.text(mobileError), findsOneWidget);
        final helper = tester.getRect(
          find.byKey(RegistrationContactScreen.helperTextKey),
        );
        final mobileErr = tester.getRect(find.text(mobileError).last);
        expect(helper.top, greaterThan(mobileErr.bottom));

        await tester.enterText(
          find.byKey(RegistrationContactScreen.emailKey),
          'ok@example.com',
        );
        await _tapVisible(
          tester,
          find.byKey(RegistrationContactScreen.continueKey),
        );
        expect(find.text(emailError), findsNothing);
        expect(find.text(mobileError), findsOneWidget);
        final helperAfterEmailFix = tester.getRect(
          find.byKey(RegistrationContactScreen.helperTextKey),
        );
        final mobileErrAfterEmailFix = tester.getRect(
          find.text(mobileError).last,
        );
        expect(
          helperAfterEmailFix.top,
          greaterThan(mobileErrAfterEmailFix.bottom),
        );
      }

      await run(
        const Locale('en'),
        'Enter a valid email address',
        'Enter a valid mobile number',
      );
      await run(
        const Locale('ar'),
        'أدخل بريدًا إلكترونيًا صالحًا',
        'أدخل رقم جوال صالحًا',
      );
    },
  );
}
