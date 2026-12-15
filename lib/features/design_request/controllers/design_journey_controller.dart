import 'package:flutter/foundation.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/design_request/models/design_request_draft.dart';
import 'package:nasij/features/design_request/navigation/design_request_feature_contracts.dart';
import 'package:nasij/features/design_request/navigation/journey_step.dart';

/// Session-scoped owner of the active request, in-memory saved draft and route
/// context. Construct it in the authenticated customer feature scope and
/// dispose it with that scope; it is intentionally not a global singleton.
class DesignJourneyController extends ChangeNotifier {
  DesignJourneyController({required this.authSessionStore})
    : _boundUserId = authSessionStore.currentSession?.userId {
    authSessionStore.addListener(_handleSessionChanged);
  }

  final AuthSessionStore authSessionStore;
  String? _boundUserId;
  DesignRequestDraft? _draft;
  DesignRequestDraft? _savedDraft;
  DesignRequestDraft? _featureSnapshot;
  JourneyEditContext? _editContext;
  JourneyLocation _location = const OwnedJourneyLocation(JourneyStep.home);
  final List<JourneyLocation> _history = [];
  final List<JourneyLocation> _savedHistory = [];
  bool _disposed = false;

  DesignRequestDraft? get draft {
    _synchronizeSession();
    return _draft;
  }

  DesignRequestDraft? get savedDraft {
    _synchronizeSession();
    return _savedDraft;
  }

  JourneyLocation get location => _location;
  List<JourneyLocation> get history => List.unmodifiable(_history);
  JourneyEditContext? get editContext => _editContext;
  bool get isEditing => _editContext?.field != null;
  bool get isFeatureOpen => _editContext != null;

  JourneyStep? get currentStep => switch (_location) {
    OwnedJourneyLocation(:final step) => step,
    ExternalFeatureLocation() => _editContext?.origin,
  };

  /// Starts a new in-memory request for the authenticated customer.
  ///
  /// The one saved draft is kept available so an explicit new design does not
  /// silently overwrite a resumable request. The Figma prototype's sample
  /// defaults are applied by [DesignRequestDraft.newJourney].
  DesignRequestDraft startNewDesign({String? selectedDesignerId}) {
    final session = _requireCustomerSession();
    _draft = DesignRequestDraft.newJourney(
      ownerUserId: session.userId,
      selectedDesignerId: selectedDesignerId,
    );
    _featureSnapshot = null;
    _editContext = null;
    _history.clear();
    _location = const OwnedJourneyLocation(JourneyStep.welcome);
    notifyListeners();
    return _draft!;
  }

  /// Resets both active and saved data for the current customer session.
  void resetRequest() {
    _requireCustomerSession();
    _draft = null;
    _savedDraft = null;
    _savedHistory.clear();
    _featureSnapshot = null;
    _editContext = null;
    _history.clear();
    _location = const OwnedJourneyLocation(JourneyStep.home);
    notifyListeners();
  }

  void selectDesigner(String? designerId) => _update(
    (draft) => draft.copyWith(
      selectedDesignerId: NullableFieldUpdate<String>.set(designerId),
    ),
  );

  void selectStartingMethod(DesignChoice<StartingMethod> method) =>
      _update((draft) => draft.copyWith(startingMethod: method));

  /// Changing garment clears only choices tied to garment construction.
  /// Color, fabric, designer, reference, fit and final preferences are retained.
  void changeGarment(GarmentType garment) {
    final draft = _requireDraft();
    if (draft.garment case Selected<GarmentType>(
      value: final current,
    ) when current == garment) {
      return;
    }
    _replaceDraft(
      draft.copyWith(
        garment: Selected(garment),
        style: const Unselected<StyleOption>(),
        pocket: const Unselected<LocalOptionKey>(),
        sleeve: const Unselected<LocalOptionKey>(),
        collar: const Unselected<LocalOptionKey>(),
        buttons: const Unselected<LocalOptionKey>(),
        length: const Unselected<LocalOptionKey>(),
        backside: const Unselected<LocalOptionKey>(),
        logo: const Unselected<ExtraSpecification>(),
        initials: const Unselected<ExtraSpecification>(),
        embroidery: const Unselected<ExtraSpecification>(),
        print: const Unselected<ExtraSpecification>(),
        measurementMethod: const Unselected<MeasurementMethod>(),
        globalSize: const Unselected<GlobalSize>(),
        savedMeasurements: const Unselected<SavedMeasurementSet>(),
        measurementProgress: MeasurementProgress(),
      ),
    );
  }

  void selectStyle(DesignChoice<StyleOption> style) =>
      _update((draft) => draft.copyWith(style: style));

  void updateReferences(DesignChoice<ReferenceCollection> references) =>
      _update((draft) => draft.copyWith(references: references));

  void updateOccasion(DesignChoice<Occasion> occasion) =>
      _update((draft) => draft.copyWith(occasion: occasion));

  void updateWrittenIdea(String? idea) => _update(
    (draft) =>
        draft.copyWith(writtenIdea: NullableFieldUpdate<String>.set(idea)),
  );

  void updateVoiceNote(VoiceNoteDraft? note) => _update(
    (draft) => draft.copyWith(
      voiceNote: NullableFieldUpdate<VoiceNoteDraft>.set(note),
    ),
  );

  void selectColor(DesignChoice<DesignColor> color) =>
      _update((draft) => draft.copyWith(color: color));

  void selectFabricFeel(DesignChoice<FabricFeel> feel) =>
      _update((draft) => draft.copyWith(fabricFeel: feel));

  void selectSpecificMaterial(DesignChoice<SpecificMaterial> material) =>
      _update((draft) => draft.copyWith(specificMaterial: material));

  void selectDetail(
    DetailField field,
    DesignChoice<LocalOptionKey> selection,
  ) => _update((draft) {
    switch (field) {
      case DetailField.pocket:
        return draft.copyWith(pocket: selection);
      case DetailField.sleeve:
        return draft.copyWith(sleeve: selection);
      case DetailField.collar:
        return draft.copyWith(collar: selection);
      case DetailField.buttons:
        return draft.copyWith(buttons: selection);
      case DetailField.length:
        return draft.copyWith(length: selection);
      case DetailField.backside:
        return draft.copyWith(backside: selection);
    }
  });

  void selectExtra(
    ExtraField field,
    DesignChoice<ExtraSpecification> selection,
  ) => _update((draft) {
    switch (field) {
      case ExtraField.logo:
        return draft.copyWith(logo: selection);
      case ExtraField.initials:
        return draft.copyWith(initials: selection);
      case ExtraField.embroidery:
        return draft.copyWith(embroidery: selection);
      case ExtraField.print:
        return draft.copyWith(print: selection);
    }
  });

  void selectFit(DesignChoice<FitPreference> fit) =>
      _update((draft) => draft.copyWith(fit: fit));

  void selectMeasurementMethod(DesignChoice<MeasurementMethod> method) =>
      _update((draft) => draft.copyWith(measurementMethod: method));

  void selectGlobalSize(DesignChoice<GlobalSize> size) => _update(
    (draft) => draft.copyWith(
      globalSize: size,
      measurementMethod: const Selected(MeasurementMethod.globalSize),
    ),
  );

  void selectSavedMeasurements(DesignChoice<SavedMeasurementSet> profile) =>
      _update(
        (draft) => draft.copyWith(
          savedMeasurements: profile,
          measurementMethod: profile is Selected<SavedMeasurementSet>
              ? const Selected(MeasurementMethod.savedProfile)
              : draft.measurementMethod,
        ),
      );

  void setMeasurement(
    MeasurementField field,
    MeasurementValue value, {
    MeasurementField? nextField,
  }) => _update(
    (draft) => draft.copyWith(
      measurementProgress: draft.measurementProgress.withValue(
        field,
        value,
        nextField: nextField,
      ),
      measurementMethod: const Selected(MeasurementMethod.guided),
    ),
  );

  /// Defers completion while retaining any values already entered.
  void deferMeasurements({String? note}) => _update(
    (draft) => draft.copyWith(
      measurementMethod: Deferred<MeasurementMethod>(note: note),
    ),
  );

  void selectDeadline(
    DesignChoice<DeadlinePreference> preference, {
    DateTime? date,
  }) => _update(
    (draft) => draft.copyWith(
      deadlinePreference: preference,
      deadlineDate: NullableFieldUpdate<DateTime>.set(date),
    ),
  );

  void selectBudget(DesignChoice<BudgetAmount> budget) =>
      _update((draft) => draft.copyWith(budget: budget));

  void updateNotes(String? notes) => _update(
    (draft) => draft.copyWith(notes: NullableFieldUpdate<String>.set(notes)),
  );

  void selectInspiration(DesignChoice<InspirationSelection> inspiration) =>
      _update((draft) => draft.copyWith(inspiration: inspiration));

  /// Advances through an owned route/state and records a stable step ID.
  void navigateTo(JourneyStep step) {
    _requireDraft();
    if (_editContext != null) {
      throw StateError(
        'Complete or cancel the open feature before navigating.',
      );
    }
    final next = OwnedJourneyLocation(step);
    if (_location == next) return;
    _history.add(_location);
    _location = next;
    if (step != JourneyStep.draft) {
      _replaceDraft(_draft!.copyWith(currentStep: step), notify: false);
    }
    notifyListeners();
  }

  /// Opens a future feature contract from the current owned step.
  ///
  /// The selection page is pushed by its host with [featureRequest]. The
  /// controller owns its input snapshot, edit rollback, and return target.
  DesignRequestFeatureRequest beginFeature(
    DesignRequestFeature feature, {
    DesignRequestField? field,
    JourneyStep? origin,
  }) {
    final draft = _requireDraft();
    if (_editContext != null) throw StateError('A feature is already open.');
    final location = _location;
    if (location is! OwnedJourneyLocation) {
      throw StateError('A feature must start from an owned journey step.');
    }
    final returnStep = origin ?? location.step;
    if (returnStep != location.step) {
      throw ArgumentError.value(origin, 'origin', 'Must be the current step.');
    }
    final mode = field == null
        ? JourneyEditMode.progression
        : switch (returnStep) {
            JourneyStep.board => JourneyEditMode.boardEdit,
            JourneyStep.confirm => JourneyEditMode.confirmationEdit,
            JourneyStep.preferences => JourneyEditMode.preferencesEdit,
            _ => JourneyEditMode.progression,
          };
    _featureSnapshot = draft;
    _editContext = JourneyEditContext(
      feature: feature,
      origin: returnStep,
      mode: mode,
      field: field,
    );
    _history.add(_location);
    _location = ExternalFeatureLocation(feature);
    notifyListeners();
    return DesignRequestFeatureRequest(
      feature: feature,
      draft: draft,
      origin: returnStep,
      field: field,
    );
  }

  /// Convenience API for Board, Confirm and Preferences edit actions.
  DesignRequestFeatureRequest beginEdit({
    required DesignRequestField field,
    required DesignRequestFeature feature,
  }) => beginFeature(feature, field: field);

  /// Applies one typed result and returns directly to the exact originating
  /// step. A cancelled result restores the pre-editor snapshot.
  void completeFeature(DesignFeatureOutcome outcome) {
    final context = _editContext;
    if (context == null) throw StateError('No feature is open.');
    if (outcome is FeatureCancelled) {
      cancelFeature();
      return;
    }
    _requireDraft();
    final current = _draft!;
    final next = switch (outcome) {
      ColorFeatureResult(:final color) => _expect(
        context,
        DesignRequestFeature.color,
      ).copyWith(color: color),
      FitFeatureResult(:final fit) => _expect(
        context,
        DesignRequestFeature.measurements,
      ).copyWith(fit: fit),
      FabricFeatureResult(:final feel, :final material) => _expect(
        context,
        DesignRequestFeature.fabric,
      ).copyWith(fabricFeel: feel, specificMaterial: material),
      DetailFeatureResult(:final field, :final selection) => _applyDetail(
        _expect(context, DesignRequestFeature.details),
        field,
        selection,
      ),
      ExtraFeatureResult(:final field, :final selection) => _applyExtra(
        _expect(context, DesignRequestFeature.extras),
        field,
        selection,
      ),
      MeasurementFeatureResult(
        :final method,
        :final progress,
        :final globalSize,
        :final savedProfile,
      ) =>
        _expect(context, DesignRequestFeature.measurements).copyWith(
          measurementMethod: method,
          measurementProgress: progress,
          globalSize: globalSize,
          savedMeasurements: savedProfile,
        ),
      DeadlineFeatureResult(:final preference, :final date) =>
        _expect(context, DesignRequestFeature.deadline).copyWith(
          deadlinePreference: preference,
          deadlineDate: NullableFieldUpdate<DateTime>.set(date),
        ),
      BudgetFeatureResult(:final budget) => _expect(
        context,
        DesignRequestFeature.budget,
      ).copyWith(budget: budget),
      NotesFeatureResult(:final notes) => _expect(
        context,
        DesignRequestFeature.notes,
      ).copyWith(notes: NullableFieldUpdate<String>.set(notes)),
      DesignerFeatureResult(:final designerId) =>
        _expect(context, DesignRequestFeature.designerSelection).copyWith(
          selectedDesignerId: NullableFieldUpdate<String>.set(designerId),
        ),
      RequestDetailsFeatureResult(
        :final deadlinePreference,
        :final deadlineDate,
        :final budget,
        :final notes,
      ) =>
        _expect(context, DesignRequestFeature.requestDetails).copyWith(
          deadlinePreference: deadlinePreference,
          deadlineDate: NullableFieldUpdate<DateTime>.set(deadlineDate),
          budget: budget,
          notes: NullableFieldUpdate<String>.set(notes),
        ),
      FeatureDestinationResult() => _expectDestinationResult(context),
      FeatureCancelled() => current,
    };
    _draft = next;
    _finishFeature(context);
    notifyListeners();
  }

  /// Cancels an external screen without retaining any live edits it made.
  void cancelFeature() {
    final context = _editContext;
    if (context == null) return;
    _draft = _featureSnapshot;
    _finishFeature(context);
    notifyListeners();
  }

  bool goBack() {
    if (_editContext != null) {
      cancelFeature();
      return true;
    }
    if (_history.isEmpty) return false;
    final previous = _history.removeLast();
    if (previous is! OwnedJourneyLocation) return false;
    _location = previous;
    if (_draft != null && previous.step != JourneyStep.draft) {
      _draft = _draft!.copyWith(currentStep: previous.step);
    }
    notifyListeners();
    return true;
  }

  /// Saves a session-only snapshot and opens the owned Draft state.
  bool saveSessionDraft() {
    final draft = _requireDraft();
    if (_editContext != null || _location is! OwnedJourneyLocation) {
      return false;
    }
    _savedHistory
      ..clear()
      ..addAll(_history);
    _savedDraft = draft.copyWith(lifecycle: DraftLifecycle.saved);
    _draft = _savedDraft;
    _history.add(_location);
    _location = const OwnedJourneyLocation(JourneyStep.draft);
    notifyListeners();
    return true;
  }

  /// Restores the last saved snapshot at its previous stable journey step.
  bool resumeDraft() {
    final session = _requireCustomerSession();
    final saved = _savedDraft;
    if (saved == null || saved.ownerUserId != session.userId) return false;
    _draft = saved.copyWith(lifecycle: DraftLifecycle.inProgress);
    _editContext = null;
    _featureSnapshot = null;
    _history
      ..clear()
      ..addAll(_savedHistory);
    _location = OwnedJourneyLocation(saved.currentStep);
    notifyListeners();
    return true;
  }

  /// Submission guard for a future service. This performs no network request.
  bool beginSubmission() {
    final draft = _requireDraft();
    if (_editContext != null ||
        draft.lifecycle == DraftLifecycle.submitting ||
        draft.lifecycle == DraftLifecycle.submitted) {
      return false;
    }
    _replaceDraft(draft.copyWith(lifecycle: DraftLifecycle.submitting));
    return true;
  }

  bool finishSubmission({required bool succeeded}) {
    final draft = _requireDraft();
    if (draft.lifecycle != DraftLifecycle.submitting) return false;
    _replaceDraft(
      draft.copyWith(
        lifecycle: succeeded
            ? DraftLifecycle.submitted
            : DraftLifecycle.submissionFailed,
      ),
    );
    return true;
  }

  void _handleSessionChanged() {
    final session = authSessionStore.currentSession;
    final userId = session?.role == 1 ? session?.userId : null;
    if (userId == _boundUserId) return;
    _boundUserId = userId;
    _clearSessionState();
    notifyListeners();
  }

  void _synchronizeSession() {
    if (_disposed) return;
    final session = authSessionStore.currentSession;
    final userId = session?.role == 1 ? session?.userId : null;
    if (userId == _boundUserId) return;
    _boundUserId = userId;
    _clearSessionState();
    notifyListeners();
  }

  void _clearSessionState() {
    _draft = null;
    _savedDraft = null;
    _savedHistory.clear();
    _featureSnapshot = null;
    _editContext = null;
    _history.clear();
    _location = const OwnedJourneyLocation(JourneyStep.home);
  }

  AuthSession _requireCustomerSession() {
    _synchronizeSession();
    final session = authSessionStore.currentSession;
    if (session == null) throw StateError('A signed-in customer is required.');
    if (session.role != 1) {
      throw StateError('Design requests are available to customer accounts.');
    }
    return session;
  }

  DesignRequestDraft _requireDraft() {
    final session = _requireCustomerSession();
    final draft = _draft;
    if (draft == null) throw StateError('Start a design before editing it.');
    if (draft.ownerUserId != session.userId) {
      _clearSessionState();
      throw StateError('The active design belongs to another account.');
    }
    return draft;
  }

  void _update(DesignRequestDraft Function(DesignRequestDraft) update) {
    _replaceDraft(update(_requireDraft()));
  }

  void _replaceDraft(DesignRequestDraft draft, {bool notify = true}) {
    _draft = draft;
    if (notify) notifyListeners();
  }

  DesignRequestDraft _expect(
    JourneyEditContext context,
    DesignRequestFeature feature,
  ) {
    if (context.feature != feature) {
      throw StateError(
        'Feature result $feature does not match open ${context.feature}.',
      );
    }
    return _draft!;
  }

  DesignRequestDraft _expectDestinationResult(JourneyEditContext context) {
    const valid = <DesignRequestFeature>{
      DesignRequestFeature.portfolio,
      DesignRequestFeature.reviews,
      DesignRequestFeature.featured,
      DesignRequestFeature.aboutDesigner,
      DesignRequestFeature.requestDetails,
      DesignRequestFeature.supportingNavigation,
    };
    if (!valid.contains(context.feature)) {
      throw StateError(
        'A destination result is invalid for ${context.feature}.',
      );
    }
    return _draft!;
  }

  DesignRequestDraft _applyDetail(
    DesignRequestDraft draft,
    DetailField field,
    DesignChoice<LocalOptionKey> selection,
  ) => switch (field) {
    DetailField.pocket => draft.copyWith(pocket: selection),
    DetailField.sleeve => draft.copyWith(sleeve: selection),
    DetailField.collar => draft.copyWith(collar: selection),
    DetailField.buttons => draft.copyWith(buttons: selection),
    DetailField.length => draft.copyWith(length: selection),
    DetailField.backside => draft.copyWith(backside: selection),
  };

  DesignRequestDraft _applyExtra(
    DesignRequestDraft draft,
    ExtraField field,
    DesignChoice<ExtraSpecification> selection,
  ) => switch (field) {
    ExtraField.logo => draft.copyWith(logo: selection),
    ExtraField.initials => draft.copyWith(initials: selection),
    ExtraField.embroidery => draft.copyWith(embroidery: selection),
    ExtraField.print => draft.copyWith(print: selection),
  };

  void _finishFeature(JourneyEditContext context) {
    while (_history.isNotEmpty) {
      final previous = _history.removeLast();
      if (previous case OwnedJourneyLocation(
        step: final step,
      ) when step == context.origin) {
        break;
      }
    }
    _location = OwnedJourneyLocation(context.origin);
    _editContext = null;
    _featureSnapshot = null;
  }

  @override
  void dispose() {
    _disposed = true;
    authSessionStore.removeListener(_handleSessionChanged);
    _draft = null;
    _savedDraft = null;
    _savedHistory.clear();
    _featureSnapshot = null;
    super.dispose();
  }
}
