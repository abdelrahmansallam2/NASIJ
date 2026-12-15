# Design request state architecture

## Recommendation

Introduce a feature-owned `DesignRequestDraft` model and a focused controller/store using the existing ChangeNotifier and constructor injection conventions. Keep widgets split by feature/screen and small field-specific controls. Do not add a state-management dependency for this milestone: existing use of ChangeNotifier, immutable request/response models, local screen state, and injected stores is sufficient. Reassess only if concurrent draft editing becomes a real requirement.

Suggested location (adapt names to repository conventions):

```text
lib/features/design_request/models/design_request_draft.dart
lib/features/design_request/models/design_choice.dart
lib/features/design_request/controllers/design_request_controller.dart
lib/features/design_request/data/design_journey_catalog.dart
lib/features/design_request/repositories/design_request_repository.dart  # local interface only when persistence begins
lib/features/design_request/navigation/design_journey_coordinator.dart
```

Avoid a giant controller/screen: use model `copyWith`/focused operations, small route pages, and shared choice widgets. Screens should receive controller/view state and route context; they should not call remote APIs directly.

## Explicit value-state semantics

For every optional decision use one typed choice value, not nullable values with overloaded meaning:

```dart
sealed class DesignChoice<T> {
  const DesignChoice();
}
final class Unselected<T> extends DesignChoice<T> { const Unselected(); }
final class Selected<T> extends DesignChoice<T> {
  const Selected(this.value, {this.source});
  final T value;
  final String? source;
}
final class Deferred<T> extends DesignChoice<T> {
  const Deferred({this.reason});
  final String? reason;
}
final class DesignerDecision<T> extends DesignChoice<T> {
  const DesignerDecision({this.note});
  final String? note;
}
final class NotApplicable<T> extends DesignChoice<T> { const NotApplicable(); }
```

This supports Figma “Open/None/Later”, an explicit answer, “Let my designer decide”, and garment-inapplicable fields without confusing null, empty text, 0, or unknown. `Selected<T>` may need custom payloads for custom color/material/text; keep machine-readable IDs separately from localized labels.

## Draft fields

| Concern | Suggested type/shape | Notes |
|---|---|---|
| Draft identity/ownership | `draftId`, `ownerUserId`, `designerId?`, created/updated timestamps | Owner captured from live authenticated session; never key draft by display name. |
| Entry | `DesignEntryMethod` enum plus source node/category | Piece browse, reference, occasion, text, voice, designer selection, saved/resume. |
| Garment/style | IDs and `DesignChoice<GarmentId/StyleId>` | Changing garment invalidates only dependent style/details/measurements based on a dependency table. |
| Reference | list of `ReferenceImageDraft` with local URI/temp ID, origin, selected crop/notes, match suggestion | Library/camera/saved provenance; do not persist raw camera bytes by default. |
| Reference attributes | optional typed detected/user-confirmed attributes | Keep AI suggestion and customer-confirmed value separate. |
| Occasion/idea | choice, optional free text, optional audio metadata/attachment | Audio transcript separate, nullable; transcription is future AI. |
| Color | `DesignChoice<DesignColor>`; enum/hex/name for custom | Color values should be color-space aware; Figma provides named palette. |
| Fabric feel/material | independent typed choice fields | Feel and catalog material are distinct journeys. |
| Details | pocket/sleeve/collar/buttons/length/backside choices | Preserve designer-delegated/unselected/not-applicable differences. |
| Extras | logo attachment, initials/custom text, embroidery, print, placement choice/region per embellishment | Keep text and attachments scoped, size/type validated later. |
| Fit/measurements | fit choice; `MeasurementPlan`; units; `Map<MeasurementKind, MeasurementValue>`; completeness | Guided measurements are a typed map; partial values are valid drafts, not valid completion. |
| Global size/saved profile | global-size choice; saved-profile ID/snapshot version | Define whether saved values snapshot at selection or remain live; recommend snapshot. |
| Final preferences | `DeadlineChoice`, optional date/time-zone, amount as integer minor units or decimal + ISO currency `EGP`, final note | Money formatting/limits and date semantics require product/backend agreement. |
| Journey position | `JourneyStepId`, originating `JourneyEntry`, optional `EditReturnTarget` | Persist step ID, not a numeric index tied to one route. |
| Lifecycle | `DraftLifecycle` (inProgress, saved, readyToSubmit, submitting, submitted, failed) | Submission status should not be inferred from screen. |
| Submission | stable idempotency key, attempt ID, server request ID, submitted timestamp, error classification | Prevent duplicate submits and support retry-safe UI. |

## Ownership and immutability

Expose a read-only snapshot and focused operations (`selectColor`, `deferSize`, `setMeasurement`, `changeGarment`, `saveDraft`, `beginSubmit`). Each operation returns/sets a new immutable model. Validate cross-field consequences in `changeGarment`; preserve independent preferences. Track `ownerUserId` and session generation. On session change, dispose/lock the old controller, discard its in-memory draft reference, and load only drafts owned by the new user. On expiration, stop save/submit; prompt sign-in and resume only after verifying the same owner. Never fall back to a process-global singleton draft.

## Static-first and future boundaries

`DesignJourneyCatalog` supplies local option IDs, labels, exact-matched images and mock designer/occasion data. Controller changes run locally and are testable. `DesignRequestRepository` should initially be an in-memory fake or local-only adapter if persistence is authorized; later remote repository implements agreed backend contracts. Camera/gallery/recording use injected device services, not fake network calls. AI reference matching is a mock/manual value until a named service exists. Keep mock status visible in development/test context, never state that an unsent local draft was submitted.

## Persistence choices

No draft storage package is currently present. For truly static Phase 1, an in-memory store is enough. When save/resume across app restarts is implemented, choose a scoped storage adapter only after attachment handling, privacy, encryption, retention and account switching are specified. Keep codecs versioned and include `schemaVersion`; avoid storing bearer tokens or images in the draft JSON. Cross-device drafts require backend support.

## Phase 1 implementation

Implemented under `lib/features/design_request/`:

- `models/design_request_draft.dart`: immutable draft, typed choice states, field-specific enums/value objects, explicit nullable clearing, immutable measurement/reference snapshots, and local EGP minor units.
- `controllers/design_journey_controller.dart`: focused `ChangeNotifier` with session ownership, local mutations, garment invalidation, edit snapshots, session save/resume, reset, and duplicate-submit guard.
- `data/design_journey_catalog.dart`: static option sets and only the Figma-verified blazer/dress guided measurement lists. Shirt requirements intentionally remain unknown (`null`).
- `navigation/journey_step.dart`: 41 stable owned visual-state keys plus typed external destinations and edit context.
- `navigation/design_request_feature_contracts.dart`: immutable input snapshot and typed completion results for future feature-owned routes.

`DesignChoice<T>` supports Unselected, Selected, Deferred, DelegatedToDesigner and NotApplicable without mapping those to labels. Designer and catalog keys are local keys, not fabricated server identifiers. Custom color stores a color value; money uses integer piasters and exposes EGP. `copyWith` takes `NullableFieldUpdate<T>` where explicit `set(null)` clears a nullable field.

Draft ownership uses the existing `AuthSessionStore`; no package or process-wide singleton was added. The controller requires role 1, observes the session, and clears active and saved in-memory data on identity change, sign-out or expiry. Start New Design leaves the in-memory saved draft available; Reset clears both. No images, measurements, voice recordings, or personal data are written to disk.

Changing garment resets style, garment details/extras, and measurement choices/progress while retaining color, fabric, designer, references, fit and unrelated preferences. This client rule is conservative pending backend/product compatibility rules. The controller implements no screens, storage, device capability, AI or API behavior.

Instantiate the controller in an authenticated customer journey scope and dispose it with that scope. Do not make this repository depend on the second developer's unavailable feature files.
