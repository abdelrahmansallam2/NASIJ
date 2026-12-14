import 'package:nasij/features/design_request/models/design_request_draft.dart';
import 'package:nasij/features/design_request/navigation/journey_step.dart';

/// Snapshot passed into a future feature-owned route.
///
/// A host may pass this through a typed `Navigator.push<T>` constructor. The
/// route returns a [DesignFeatureOutcome]; `null` from Navigator is equivalent
/// to cancellation. No feature page or route is created by this contract.
final class DesignRequestFeatureRequest {
  const DesignRequestFeatureRequest({
    required this.feature,
    required this.draft,
    required this.origin,
    this.field,
  });

  final DesignRequestFeature feature;
  final DesignRequestDraft draft;
  final JourneyStep origin;
  final DesignRequestField? field;
}

sealed class DesignFeatureOutcome {
  const DesignFeatureOutcome();
}

final class FeatureCancelled extends DesignFeatureOutcome {
  const FeatureCancelled();
}

final class ColorFeatureResult extends DesignFeatureOutcome {
  const ColorFeatureResult(this.color);
  final DesignChoice<DesignColor> color;
}

final class FitFeatureResult extends DesignFeatureOutcome {
  const FitFeatureResult(this.fit);
  final DesignChoice<FitPreference> fit;
}

final class FabricFeatureResult extends DesignFeatureOutcome {
  const FabricFeatureResult({required this.feel, required this.material});
  final DesignChoice<FabricFeel> feel;
  final DesignChoice<SpecificMaterial> material;
}

final class DetailFeatureResult extends DesignFeatureOutcome {
  const DetailFeatureResult({required this.field, required this.selection});
  final DetailField field;
  final DesignChoice<LocalOptionKey> selection;
}

final class ExtraFeatureResult extends DesignFeatureOutcome {
  const ExtraFeatureResult({required this.field, required this.selection});
  final ExtraField field;
  final DesignChoice<ExtraSpecification> selection;
}

final class MeasurementFeatureResult extends DesignFeatureOutcome {
  const MeasurementFeatureResult({
    required this.method,
    required this.progress,
    this.globalSize = const Unselected<GlobalSize>(),
    this.savedProfile = const Unselected<SavedMeasurementSet>(),
  });

  final DesignChoice<MeasurementMethod> method;
  final MeasurementProgress progress;
  final DesignChoice<GlobalSize> globalSize;
  final DesignChoice<SavedMeasurementSet> savedProfile;
}

final class DeadlineFeatureResult extends DesignFeatureOutcome {
  const DeadlineFeatureResult({required this.preference, this.date});
  final DesignChoice<DeadlinePreference> preference;
  final DateTime? date;
}

final class BudgetFeatureResult extends DesignFeatureOutcome {
  const BudgetFeatureResult(this.budget);
  final DesignChoice<BudgetAmount> budget;
}

final class NotesFeatureResult extends DesignFeatureOutcome {
  const NotesFeatureResult(this.notes);
  final String? notes;
}

final class DesignerFeatureResult extends DesignFeatureOutcome {
  const DesignerFeatureResult(this.designerId);
  final String? designerId;
}

final class RequestDetailsFeatureResult extends DesignFeatureOutcome {
  const RequestDetailsFeatureResult({
    required this.deadlinePreference,
    required this.deadlineDate,
    required this.budget,
    required this.notes,
  });

  final DesignChoice<DeadlinePreference> deadlinePreference;
  final DateTime? deadlineDate;
  final DesignChoice<BudgetAmount> budget;
  final String? notes;
}

enum DesignFeatureDestination {
  portfolio,
  reviews,
  featured,
  aboutDesigner,
  requestDetails,
  supportingNavigation,
}

/// Navigation-only completion for profile/supporting destinations.
final class FeatureDestinationResult extends DesignFeatureOutcome {
  const FeatureDestinationResult(this.destination);
  final DesignFeatureDestination destination;
}
