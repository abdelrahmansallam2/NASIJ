import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/design_request/models/design_request_draft.dart';
import 'package:nasij/features/design_request/navigation/journey_step.dart';

void main() {
  group('DesignRequestDraft', () {
    test('starts with explicit prototype defaults and typed open choices', () {
      final draft = DesignRequestDraft.newJourney(ownerUserId: 'customer-a');

      expect(draft.ownerUserId, 'customer-a');
      expect(draft.garment, const Selected(GarmentType.blazer));
      expect(draft.style, const Selected(StyleOption.classic));
      expect(draft.fit, const Selected(FitPreference.regular));
      expect(draft.measurementMethod, isA<Deferred<MeasurementMethod>>());
      expect(
        draft.deadlinePreference,
        const Selected(DeadlinePreference.flexible),
      );
      expect(draft.color, isA<Unselected<DesignColor>>());
      expect(draft.currentStep, JourneyStep.welcome);
    });

    test('copyWith can explicitly clear nullable values', () {
      final original = DesignRequestDraft.newJourney(ownerUserId: 'customer-a')
          .copyWith(
            selectedDesignerId: const NullableFieldUpdate.set('laila'),
            notes: const NullableFieldUpdate.set('For a wedding'),
            writtenIdea: const NullableFieldUpdate.set('A soft silhouette'),
          );

      final cleared = original.copyWith(
        selectedDesignerId: const NullableFieldUpdate.set(null),
        notes: const NullableFieldUpdate.set(null),
        writtenIdea: const NullableFieldUpdate.set(null),
      );

      expect(cleared.selectedDesignerId, isNull);
      expect(cleared.notes, isNull);
      expect(cleared.writtenIdea, isNull);
      expect(original.selectedDesignerId, 'laila');
    });

    test(
      'measurement snapshots are immutable and preserve partial progress',
      () {
        final input = {MeasurementField.chest: const MeasurementValue(92)};
        final saved = SavedMeasurementSet(values: input);
        final progress = MeasurementProgress(values: input);
        input[MeasurementField.waist] = const MeasurementValue(74);

        expect(saved.values, hasLength(1));
        expect(progress.values, hasLength(1));
        expect(
          () => progress.values[MeasurementField.waist] =
              const MeasurementValue(74),
          throwsUnsupportedError,
        );
        expect(
          progress
              .withValue(
                MeasurementField.waist,
                const MeasurementValue(74),
                nextField: MeasurementField.shoulder,
              )
              .currentField,
          MeasurementField.shoulder,
        );
      },
    );
  });
}
