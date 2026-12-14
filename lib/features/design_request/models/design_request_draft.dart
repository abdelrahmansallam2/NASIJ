import 'dart:collection';

import 'package:nasij/features/design_request/navigation/journey_step.dart';

sealed class DesignChoice<T> {
  const DesignChoice();
}

final class Unselected<T> extends DesignChoice<T> {
  const Unselected();
}

final class Selected<T> extends DesignChoice<T> {
  const Selected(this.value);

  final T value;
}

final class Deferred<T> extends DesignChoice<T> {
  const Deferred({this.note});

  final String? note;
}

final class DelegatedToDesigner<T> extends DesignChoice<T> {
  const DelegatedToDesigner({this.note});

  final String? note;
}

final class NotApplicable<T> extends DesignChoice<T> {
  const NotApplicable();
}

/// An explicitly supplied update for a nullable value in [copyWith].
///
/// `keep()` leaves the value unchanged; `set(null)` clears it.
final class NullableFieldUpdate<T> {
  const NullableFieldUpdate.keep() : hasValue = false, value = null;
  const NullableFieldUpdate.set(this.value) : hasValue = true;

  final bool hasValue;
  final T? value;
}

enum StartingMethod {
  directPiece,
  photoReference,
  occasionDiscovery,
  writtenIdea,
  voiceIdea,
}

enum GarmentType { blazer, dress, shirt }

/// Local display/catalog key. It is not a server identifier.
final class LocalOptionKey {
  LocalOptionKey(this.value) : assert(value != '');

  final String value;

  @override
  bool operator ==(Object other) =>
      other is LocalOptionKey && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

enum StyleOption { classic, variant1, variant2, variant3, variant4, variant5 }

enum PaletteColor { olive, sand, rose, midnight, ivory, sage }

sealed class DesignColor {
  const DesignColor();
}

final class NamedDesignColor extends DesignColor {
  const NamedDesignColor(this.value);

  final PaletteColor value;
}

final class CustomDesignColor extends DesignColor {
  const CustomDesignColor(this.argb);

  /// A color value, not a backend identifier.
  final int argb;
}

enum FabricFeel { breathable, soft, warm, structured }

enum SpecificMaterial { linen, cotton, wool, silk }

enum DetailField { pocket, sleeve, collar, buttons, length, backside }

enum ExtraField { logo, initials, embroidery, print }

/// A single extra choice and its optional, in-memory content/placement.
final class ExtraSpecification {
  const ExtraSpecification({
    this.option,
    this.text,
    this.localAttachmentUri,
    this.placement,
  });

  final LocalOptionKey? option;
  final String? text;
  final String? localAttachmentUri;
  final LocalOptionKey? placement;
}

enum FitPreference { fitted, regular, relaxed, oversized }

enum MeasurementMethod { savedProfile, globalSize, guided }

enum MeasurementField { chest, waist, shoulder, arm, hips, height }

enum MeasurementUnit { centimeters, inches }

final class MeasurementValue {
  const MeasurementValue(this.value, {this.unit = MeasurementUnit.centimeters});

  final double value;
  final MeasurementUnit unit;
}

final class MeasurementProgress {
  MeasurementProgress({
    Map<MeasurementField, MeasurementValue> values = const {},
    this.currentField,
  }) : values = UnmodifiableMapView(Map.of(values));

  final Map<MeasurementField, MeasurementValue> values;
  final MeasurementField? currentField;

  MeasurementProgress withValue(
    MeasurementField field,
    MeasurementValue value, {
    MeasurementField? nextField,
  }) => MeasurementProgress(
    values: {...values, field: value},
    currentField: nextField,
  );

  MeasurementProgress withoutValues() => MeasurementProgress();
}

enum GlobalSize { xs, s, m, l, xl, xxl }

final class SavedMeasurementSet {
  SavedMeasurementSet({
    required Map<MeasurementField, MeasurementValue> values,
    this.unit = MeasurementUnit.centimeters,
  }) : values = UnmodifiableMapView(Map.of(values));

  final Map<MeasurementField, MeasurementValue> values;
  final MeasurementUnit unit;
}

enum ReferenceSource { library, camera, savedInspiration }

/// Device/local reference metadata. The URI remains in memory in this phase.
final class ReferenceImage {
  const ReferenceImage({required this.localUri, required this.source});

  final String localUri;
  final ReferenceSource source;
}

final class ReferenceCollection {
  ReferenceCollection({
    Iterable<ReferenceImage> images = const [],
    Map<LocalOptionKey, LocalOptionKey> attributes = const {},
  }) : images = List.unmodifiable(images),
       attributes = UnmodifiableMapView(Map.of(attributes));

  final List<ReferenceImage> images;
  final Map<LocalOptionKey, LocalOptionKey> attributes;
}

enum Occasion { everyday, work, wedding, party, vacation, other }

final class VoiceNoteDraft {
  const VoiceNoteDraft({
    required this.localUri,
    this.duration,
    this.transcript,
  });

  /// A transient device URI; this model is never persisted to disk in Phase 1.
  final String localUri;
  final Duration? duration;
  final String? transcript;
}

enum DeadlinePreference { flexible, specificDate }

/// Integer minor units avoid floating-point currency drift; currency is EGP.
final class BudgetAmount {
  const BudgetAmount(this.piasters) : assert(piasters >= 0);

  final int piasters;

  double get egp => piasters / 100;
}

final class InspirationSelection {
  const InspirationSelection({required this.localUri, this.note});

  final String localUri;
  final String? note;
}

enum DraftLifecycle {
  inProgress,
  saved,
  readyToSubmit,
  submitting,
  submitted,
  submissionFailed,
}

/// Immutable, session-owned design request state shared across journey features.
final class DesignRequestDraft {
  DesignRequestDraft({
    required this.ownerUserId,
    this.selectedDesignerId,
    this.startingMethod = const Unselected<StartingMethod>(),
    this.garment = const Unselected<GarmentType>(),
    this.style = const Unselected<StyleOption>(),
    this.references = const Unselected<ReferenceCollection>(),
    this.occasion = const Unselected<Occasion>(),
    this.writtenIdea,
    this.voiceNote,
    this.color = const Unselected<DesignColor>(),
    this.fabricFeel = const Unselected<FabricFeel>(),
    this.specificMaterial = const Unselected<SpecificMaterial>(),
    this.pocket = const Unselected<LocalOptionKey>(),
    this.sleeve = const Unselected<LocalOptionKey>(),
    this.collar = const Unselected<LocalOptionKey>(),
    this.buttons = const Unselected<LocalOptionKey>(),
    this.length = const Unselected<LocalOptionKey>(),
    this.backside = const Unselected<LocalOptionKey>(),
    this.logo = const Unselected<ExtraSpecification>(),
    this.initials = const Unselected<ExtraSpecification>(),
    this.embroidery = const Unselected<ExtraSpecification>(),
    this.print = const Unselected<ExtraSpecification>(),
    this.fit = const Unselected<FitPreference>(),
    this.measurementMethod = const Unselected<MeasurementMethod>(),
    this.globalSize = const Unselected<GlobalSize>(),
    this.savedMeasurements = const Unselected<SavedMeasurementSet>(),
    MeasurementProgress? measurementProgress,
    this.deadlinePreference = const Unselected<DeadlinePreference>(),
    this.deadlineDate,
    this.budget = const Unselected<BudgetAmount>(),
    this.notes,
    this.inspiration = const Unselected<InspirationSelection>(),
    this.lifecycle = DraftLifecycle.inProgress,
    this.currentStep = JourneyStep.welcome,
  }) : measurementProgress = measurementProgress ?? MeasurementProgress();

  factory DesignRequestDraft.newJourney({
    required String ownerUserId,
    String? selectedDesignerId,
  }) => DesignRequestDraft(
    ownerUserId: ownerUserId,
    selectedDesignerId: selectedDesignerId,
    garment: const Selected(GarmentType.blazer),
    style: const Selected(StyleOption.classic),
    fit: const Selected(FitPreference.regular),
    measurementMethod: const Deferred(),
    deadlinePreference: const Selected(DeadlinePreference.flexible),
  );

  final String ownerUserId;
  final String? selectedDesignerId;
  final DesignChoice<StartingMethod> startingMethod;
  final DesignChoice<GarmentType> garment;
  final DesignChoice<StyleOption> style;
  final DesignChoice<ReferenceCollection> references;
  final DesignChoice<Occasion> occasion;
  final String? writtenIdea;
  final VoiceNoteDraft? voiceNote;
  final DesignChoice<DesignColor> color;
  final DesignChoice<FabricFeel> fabricFeel;
  final DesignChoice<SpecificMaterial> specificMaterial;
  final DesignChoice<LocalOptionKey> pocket;
  final DesignChoice<LocalOptionKey> sleeve;
  final DesignChoice<LocalOptionKey> collar;
  final DesignChoice<LocalOptionKey> buttons;
  final DesignChoice<LocalOptionKey> length;
  final DesignChoice<LocalOptionKey> backside;
  final DesignChoice<ExtraSpecification> logo;
  final DesignChoice<ExtraSpecification> initials;
  final DesignChoice<ExtraSpecification> embroidery;
  final DesignChoice<ExtraSpecification> print;
  final DesignChoice<FitPreference> fit;
  final DesignChoice<MeasurementMethod> measurementMethod;
  final DesignChoice<GlobalSize> globalSize;
  final DesignChoice<SavedMeasurementSet> savedMeasurements;
  final MeasurementProgress measurementProgress;
  final DesignChoice<DeadlinePreference> deadlinePreference;
  final DateTime? deadlineDate;
  final DesignChoice<BudgetAmount> budget;
  final String? notes;
  final DesignChoice<InspirationSelection> inspiration;
  final DraftLifecycle lifecycle;

  /// The last owned screen. Saving opens the Draft screen separately.
  final JourneyStep currentStep;

  DesignRequestDraft copyWith({
    NullableFieldUpdate<String> selectedDesignerId =
        const NullableFieldUpdate.keep(),
    DesignChoice<StartingMethod>? startingMethod,
    DesignChoice<GarmentType>? garment,
    DesignChoice<StyleOption>? style,
    DesignChoice<ReferenceCollection>? references,
    DesignChoice<Occasion>? occasion,
    NullableFieldUpdate<String> writtenIdea = const NullableFieldUpdate.keep(),
    NullableFieldUpdate<VoiceNoteDraft> voiceNote =
        const NullableFieldUpdate.keep(),
    DesignChoice<DesignColor>? color,
    DesignChoice<FabricFeel>? fabricFeel,
    DesignChoice<SpecificMaterial>? specificMaterial,
    DesignChoice<LocalOptionKey>? pocket,
    DesignChoice<LocalOptionKey>? sleeve,
    DesignChoice<LocalOptionKey>? collar,
    DesignChoice<LocalOptionKey>? buttons,
    DesignChoice<LocalOptionKey>? length,
    DesignChoice<LocalOptionKey>? backside,
    DesignChoice<ExtraSpecification>? logo,
    DesignChoice<ExtraSpecification>? initials,
    DesignChoice<ExtraSpecification>? embroidery,
    DesignChoice<ExtraSpecification>? print,
    DesignChoice<FitPreference>? fit,
    DesignChoice<MeasurementMethod>? measurementMethod,
    DesignChoice<GlobalSize>? globalSize,
    DesignChoice<SavedMeasurementSet>? savedMeasurements,
    MeasurementProgress? measurementProgress,
    DesignChoice<DeadlinePreference>? deadlinePreference,
    NullableFieldUpdate<DateTime> deadlineDate =
        const NullableFieldUpdate.keep(),
    DesignChoice<BudgetAmount>? budget,
    NullableFieldUpdate<String> notes = const NullableFieldUpdate.keep(),
    DesignChoice<InspirationSelection>? inspiration,
    DraftLifecycle? lifecycle,
    JourneyStep? currentStep,
  }) => DesignRequestDraft(
    ownerUserId: ownerUserId,
    selectedDesignerId: selectedDesignerId.hasValue
        ? selectedDesignerId.value
        : this.selectedDesignerId,
    startingMethod: startingMethod ?? this.startingMethod,
    garment: garment ?? this.garment,
    style: style ?? this.style,
    references: references ?? this.references,
    occasion: occasion ?? this.occasion,
    writtenIdea: writtenIdea.hasValue ? writtenIdea.value : this.writtenIdea,
    voiceNote: voiceNote.hasValue ? voiceNote.value : this.voiceNote,
    color: color ?? this.color,
    fabricFeel: fabricFeel ?? this.fabricFeel,
    specificMaterial: specificMaterial ?? this.specificMaterial,
    pocket: pocket ?? this.pocket,
    sleeve: sleeve ?? this.sleeve,
    collar: collar ?? this.collar,
    buttons: buttons ?? this.buttons,
    length: length ?? this.length,
    backside: backside ?? this.backside,
    logo: logo ?? this.logo,
    initials: initials ?? this.initials,
    embroidery: embroidery ?? this.embroidery,
    print: print ?? this.print,
    fit: fit ?? this.fit,
    measurementMethod: measurementMethod ?? this.measurementMethod,
    globalSize: globalSize ?? this.globalSize,
    savedMeasurements: savedMeasurements ?? this.savedMeasurements,
    measurementProgress: measurementProgress ?? this.measurementProgress,
    deadlinePreference: deadlinePreference ?? this.deadlinePreference,
    deadlineDate: deadlineDate.hasValue
        ? deadlineDate.value
        : this.deadlineDate,
    budget: budget ?? this.budget,
    notes: notes.hasValue ? notes.value : this.notes,
    inspiration: inspiration ?? this.inspiration,
    lifecycle: lifecycle ?? this.lifecycle,
    currentStep: currentStep ?? this.currentStep,
  );
}
