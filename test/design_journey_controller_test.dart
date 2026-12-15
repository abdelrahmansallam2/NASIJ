import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/design_request/controllers/design_journey_controller.dart';
import 'package:nasij/features/design_request/data/design_journey_catalog.dart';
import 'package:nasij/features/design_request/models/design_request_draft.dart';
import 'package:nasij/features/design_request/navigation/design_request_feature_contracts.dart';
import 'package:nasij/features/design_request/navigation/journey_step.dart';

AuthSession _session(String userId, {int role = 1}) => AuthSession(
  accessToken: 'token-$userId',
  expiresAtUtc: DateTime.utc(2030),
  userId: userId,
  name: userId,
  email: '$userId@example.com',
  role: role,
);

void _expectSelected<T>(DesignChoice<T> choice, Object valueOrMatcher) {
  expect(
    choice,
    isA<Selected<T>>().having(
      (selection) => selection.value,
      'value',
      valueOrMatcher is Matcher ? valueOrMatcher : equals(valueOrMatcher),
    ),
  );
}

void main() {
  late AuthSessionStore sessions;
  late DesignJourneyController controller;

  setUp(() {
    sessions = AuthSessionStore()..establish(_session('customer-a'));
    controller = DesignJourneyController(authSessionStore: sessions);
    controller.startNewDesign(selectedDesignerId: 'laila');
  });

  tearDown(() {
    controller.dispose();
    sessions.dispose();
  });

  group('DesignJourneyController draft state', () {
    test('starts a new request and accepts garment, style, fit and values', () {
      final draft = controller.draft!;
      expect(draft.ownerUserId, 'customer-a');
      expect(draft.selectedDesignerId, 'laila');

      controller.changeGarment(GarmentType.dress);
      controller.selectStyle(const Selected(StyleOption.variant2));
      controller.selectFit(const Selected(FitPreference.relaxed));
      controller.updateNotes('A garden wedding');
      controller.selectColor(
        const Selected(NamedDesignColor(PaletteColor.olive)),
      );

      _expectSelected(controller.draft!.garment, GarmentType.dress);
      _expectSelected(controller.draft!.style, StyleOption.variant2);
      _expectSelected(controller.draft!.fit, FitPreference.relaxed);
      expect(controller.draft!.notes, 'A garden wedding');
      _expectSelected(
        controller.draft!.color,
        isA<NamedDesignColor>().having(
          (color) => color.value,
          'value',
          PaletteColor.olive,
        ),
      );
    });

    test(
      'individual changes preserve unrelated selections and clear explicitly',
      () {
        controller.selectDesigner('laila');
        controller.updateNotes('Keep this');
        controller.selectBudget(const Selected(BudgetAmount(125000)));
        controller.updateNotes(null);
        controller.selectDesigner(null);

        expect(controller.draft!.notes, isNull);
        expect(controller.draft!.selectedDesignerId, isNull);
        expect(controller.draft!.budget, const Selected(BudgetAmount(125000)));
      },
    );

    test('changing garment invalidates garment-dependent choices only', () {
      controller.selectColor(
        const Selected(NamedDesignColor(PaletteColor.olive)),
      );
      controller.selectDetail(
        DetailField.pocket,
        Selected(LocalOptionKey('patch')),
      );
      controller.selectExtra(
        ExtraField.logo,
        Selected(const ExtraSpecification(text: 'N')),
      );
      controller.setMeasurement(
        MeasurementField.chest,
        const MeasurementValue(92),
      );
      controller.changeGarment(GarmentType.dress);

      _expectSelected(
        controller.draft!.color,
        isA<NamedDesignColor>().having(
          (color) => color.value,
          'value',
          PaletteColor.olive,
        ),
      );
      expect(controller.draft!.pocket, isA<Unselected<LocalOptionKey>>());
      expect(controller.draft!.logo, isA<Unselected<ExtraSpecification>>());
      expect(controller.draft!.measurementProgress.values, isEmpty);
      expect(controller.draft!.style, isA<Unselected<StyleOption>>());
    });

    test(
      'measurement deferral retains partial progress and catalog is explicit',
      () {
        controller.setMeasurement(
          MeasurementField.chest,
          const MeasurementValue(92),
          nextField: MeasurementField.waist,
        );
        controller.deferMeasurements(note: 'Finish later');

        expect(
          controller.draft!.measurementMethod,
          isA<Deferred<MeasurementMethod>>(),
        );
        expect(
          controller.draft!.measurementProgress.values,
          contains(MeasurementField.chest),
        );
        expect(DesignJourneyCatalog.guidedMeasurementsFor(GarmentType.blazer), [
          MeasurementField.chest,
          MeasurementField.waist,
          MeasurementField.shoulder,
          MeasurementField.arm,
        ]);
        expect(
          DesignJourneyCatalog.guidedMeasurementsFor(GarmentType.shirt),
          isNull,
        );
      },
    );

    test('session draft can be saved, resumed and reset', () {
      controller.updateNotes('Resume me');
      controller.navigateTo(JourneyStep.board);
      expect(controller.saveSessionDraft(), isTrue);
      expect(controller.currentStep, JourneyStep.draft);
      expect(controller.savedDraft!.currentStep, JourneyStep.board);

      controller.startNewDesign(selectedDesignerId: 'another-local-designer');
      expect(controller.draft!.notes, isNull);
      expect(controller.savedDraft!.notes, 'Resume me');
      expect(controller.resumeDraft(), isTrue);
      expect(controller.currentStep, JourneyStep.board);
      expect(controller.draft!.notes, 'Resume me');

      controller.resetRequest();
      expect(controller.draft, isNull);
      expect(controller.savedDraft, isNull);
    });

    test('draft and saved data are cleared when customer account changes', () {
      controller.updateNotes('Private to A');
      controller.saveSessionDraft();
      sessions.establish(_session('customer-b'));

      expect(controller.draft, isNull);
      expect(controller.savedDraft, isNull);
      expect(() => controller.startNewDesign(), returnsNormally);
      expect(controller.draft!.ownerUserId, 'customer-b');
      expect(controller.draft!.notes, isNull);
    });

    test('non-customer accounts cannot start a design', () {
      sessions.establish(_session('designer', role: 2));
      expect(() => controller.startNewDesign(), throwsStateError);
    });

    test('session expiry clears the in-memory customer draft', () {
      var now = DateTime.utc(2026, 12, 13);
      final expiringSessions = AuthSessionStore(clock: () => now)
        ..establish(
          AuthSession(
            accessToken: 'short-lived',
            expiresAtUtc: now.add(const Duration(minutes: 5)),
            userId: 'expiring-customer',
            name: 'Customer',
            email: 'customer@example.com',
            role: 1,
          ),
        );
      final expiringController = DesignJourneyController(
        authSessionStore: expiringSessions,
      )..startNewDesign();
      expiringController.updateNotes('private in-memory note');
      now = now.add(const Duration(minutes: 6));

      expect(expiringController.draft, isNull);
      expect(expiringController.savedDraft, isNull);

      expiringController.dispose();
      expiringSessions.dispose();
    });
  });

  group('feature editing and return context', () {
    test('Board color edit returns to Board and preserves other values', () {
      controller.updateNotes('Preserve this');
      controller.navigateTo(JourneyStep.board);
      final request = controller.beginEdit(
        field: DesignRequestField.color,
        feature: DesignRequestFeature.color,
      );
      expect(request.origin, JourneyStep.board);
      expect(request.draft.notes, 'Preserve this');

      controller.completeFeature(
        const ColorFeatureResult(
          Selected(NamedDesignColor(PaletteColor.olive)),
        ),
      );

      expect(controller.currentStep, JourneyStep.board);
      expect(controller.draft!.notes, 'Preserve this');
      _expectSelected(
        controller.draft!.color,
        isA<NamedDesignColor>().having(
          (color) => color.value,
          'value',
          PaletteColor.olive,
        ),
      );
    });

    test('Studio color selection completes in Studio progression context', () {
      controller.navigateTo(JourneyStep.studio);
      controller.beginFeature(DesignRequestFeature.color);
      controller.completeFeature(
        const ColorFeatureResult(Selected(NamedDesignColor(PaletteColor.sage))),
      );

      expect(controller.currentStep, JourneyStep.studio);
      expect(controller.editContext, isNull);
      _expectSelected(
        controller.draft!.color,
        isA<NamedDesignColor>().having(
          (color) => color.value,
          'value',
          PaletteColor.sage,
        ),
      );
    });

    test('fit edit from Board returns directly to Board', () {
      controller.navigateTo(JourneyStep.board);
      controller.beginEdit(
        field: DesignRequestField.fit,
        feature: DesignRequestFeature.measurements,
      );
      controller.completeFeature(
        const FitFeatureResult(Selected(FitPreference.relaxed)),
      );

      expect(controller.currentStep, JourneyStep.board);
      _expectSelected(controller.draft!.fit, FitPreference.relaxed);
    });

    test('confirmation edit returns to confirmation review', () {
      controller.navigateTo(JourneyStep.confirm);
      controller.beginEdit(
        field: DesignRequestField.measurements,
        feature: DesignRequestFeature.measurements,
      );
      controller.completeFeature(
        MeasurementFeatureResult(
          method: const Selected(MeasurementMethod.globalSize),
          progress: MeasurementProgress(),
          globalSize: const Selected(GlobalSize.m),
        ),
      );

      expect(controller.currentStep, JourneyStep.confirm);
      _expectSelected(controller.draft!.globalSize, GlobalSize.m);
    });

    test(
      'preferences edit returns to Preferences and updates deadline only',
      () {
        controller.updateNotes('Keep notes');
        controller.navigateTo(JourneyStep.preferences);
        controller.beginEdit(
          field: DesignRequestField.deadline,
          feature: DesignRequestFeature.deadline,
        );
        controller.completeFeature(
          DeadlineFeatureResult(
            preference: const Selected(DeadlinePreference.specificDate),
            date: DateTime.utc(2027, 2, 10),
          ),
        );

        expect(controller.currentStep, JourneyStep.preferences);
        expect(controller.draft!.notes, 'Keep notes');
        _expectSelected(
          controller.draft!.deadlinePreference,
          DeadlinePreference.specificDate,
        );
        expect(controller.draft!.deadlineDate, DateTime.utc(2027, 2, 10));
      },
    );

    test(
      'cancel restores snapshot and leaves origin and selections intact',
      () {
        controller.selectColor(
          const Selected(NamedDesignColor(PaletteColor.olive)),
        );
        controller.navigateTo(JourneyStep.board);
        controller.beginEdit(
          field: DesignRequestField.color,
          feature: DesignRequestFeature.color,
        );
        controller.selectColor(
          const Selected(NamedDesignColor(PaletteColor.rose)),
        );
        controller.cancelFeature();

        expect(controller.currentStep, JourneyStep.board);
        _expectSelected(
          controller.draft!.color,
          isA<NamedDesignColor>().having(
            (color) => color.value,
            'value',
            PaletteColor.olive,
          ),
        );
      },
    );

    test(
      'typed destination result is handled without changing request data',
      () {
        controller.navigateTo(JourneyStep.designers);
        controller.beginFeature(DesignRequestFeature.portfolio);
        controller.completeFeature(
          const FeatureDestinationResult(DesignFeatureDestination.portfolio),
        );

        expect(controller.currentStep, JourneyStep.designers);
        expect(controller.draft!.selectedDesignerId, 'laila');
      },
    );

    test('mismatched external result is rejected and cancellation is safe', () {
      controller.beginFeature(DesignRequestFeature.color);
      expect(
        () => controller.completeFeature(
          const BudgetFeatureResult(Selected(BudgetAmount(500))),
        ),
        throwsStateError,
      );
      controller.completeFeature(const FeatureCancelled());
      expect(controller.currentStep, JourneyStep.welcome);
    });
  });

  group('submission guard', () {
    test('prevents duplicate submission until the first attempt completes', () {
      expect(controller.beginSubmission(), isTrue);
      expect(controller.beginSubmission(), isFalse);
      expect(controller.finishSubmission(succeeded: true), isTrue);
      expect(controller.beginSubmission(), isFalse);
    });
  });
}
