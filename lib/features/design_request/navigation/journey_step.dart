/// The 41 screens and visual states owned by the NASIJ journey team.
///
/// Several values are states of the same selector, not separate page widgets.
enum JourneyStep {
  home,
  laila,
  welcome,
  begin,
  pieces0,
  style0,
  preview,
  studio,
  fit1,
  size,
  board,
  preferences,
  confirm,
  seal,
  sent,
  track,
  float,
  pieces1,
  pieces2,
  style1,
  style2,
  style3,
  style4,
  style5,
  fit0,
  fit2,
  fit3,
  capture,
  library,
  camera,
  saved,
  reference,
  match,
  occasion,
  suggest,
  idea,
  write,
  record,
  listen,
  designers,
  draft,
}

/// UI destinations owned by the other team's future feature work.
///
/// These are contracts only. They are not registered as routes or backed by
/// placeholder screens in this repository.
enum DesignRequestFeature {
  color,
  fabric,
  details,
  extras,
  measurements,
  deadline,
  budget,
  notes,
  designerSelection,
  portfolio,
  reviews,
  featured,
  aboutDesigner,
  requestDetails,
  supportingNavigation,
}

sealed class JourneyLocation {
  const JourneyLocation();
}

final class OwnedJourneyLocation extends JourneyLocation {
  const OwnedJourneyLocation(this.step);

  final JourneyStep step;
}

final class ExternalFeatureLocation extends JourneyLocation {
  const ExternalFeatureLocation(this.feature);

  final DesignRequestFeature feature;
}

enum JourneyEditMode {
  progression,
  boardEdit,
  confirmationEdit,
  preferencesEdit,
}

enum DesignRequestField {
  designer,
  startingMethod,
  garment,
  style,
  reference,
  referenceAttributes,
  occasion,
  writtenIdea,
  voiceNote,
  color,
  fabricFeel,
  specificMaterial,
  pocket,
  sleeve,
  collar,
  buttons,
  length,
  backside,
  logo,
  initials,
  embroidery,
  print,
  fit,
  measurementMethod,
  globalSize,
  savedMeasurements,
  measurements,
  deadline,
  budget,
  notes,
  inspiration,
}

/// Captures where an external feature was opened and how its result is used.
final class JourneyEditContext {
  const JourneyEditContext({
    required this.feature,
    required this.origin,
    required this.mode,
    this.field,
  });

  final DesignRequestFeature feature;
  final JourneyStep origin;
  final JourneyEditMode mode;
  final DesignRequestField? field;
}
