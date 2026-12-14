# Future feature integration contracts

## Shared ownership

`DesignJourneyController` is the single owner of the active request within an authenticated customer session. It uses the existing `AuthSessionStore`, ChangeNotifier convention, and in-memory data. Feature routes receive an immutable draft snapshot and return a typed result. Feature UI does not own session identity or call APIs directly. Do not create routes or fake pages for unavailable features.

## Route protocol

```mermaid
sequenceDiagram
  participant Host as Owned journey host
  participant State as DesignJourneyController
  participant Feature as Future feature route
  Host->>State: beginFeature(feature, field?)
  State-->>Host: DesignRequestFeatureRequest snapshot + origin
  Host->>Feature: Navigator.push<T>(request)
  alt User saves selection
    Feature-->>Host: DesignFeatureOutcome
    Host->>State: completeFeature(outcome)
    State->>State: validate feature, apply typed result
    State-->>Host: origin step restored
  else User cancels / route returns null
    Feature-->>Host: null / FeatureCancelled
    Host->>State: cancelFeature()
    State->>State: restore editor snapshot
    State-->>Host: origin step restored
  end
```

There is one external push and one typed return. A result changes only the returned field(s); all unrelated values are retained. `DesignJourneyController` rejects a result for a different feature. Edit context records Board, Confirm, Preferences, or normal progression origin. For a Board Color edit the returned color goes directly to Board; normal Studio color returns to Studio. A cancelled edit leaves its pre-editor draft intact.

## Feature inputs and outputs

Every request currently receives `DesignRequestFeatureRequest`:

| Input | Meaning |
|---|---|
| `feature` | Typed feature boundary, from `DesignRequestFeature`. |
| `draft` | Immutable current request snapshot; use only the values relevant to the feature. |
| `origin` | Stable owned `JourneyStep` to restore after completion/cancel. |
| `field` | Optional `DesignRequestField` for an edit launched from a summary/review. |

Return one result below. `FeatureCancelled` or Navigator `null` leaves data unchanged. Do not return presentation labels; use enums/value objects, `DesignChoice<T>`, local catalog keys, and raw customer content only when needed.

| Feature boundary | Typed outcome | Result fields |
|---|---|---|
| Color selection | `ColorFeatureResult` | `DesignChoice<DesignColor>` including named or custom color. |
| Fabric selection | `FabricFeatureResult` | Independent feel and specific material choices. |
| Detail selection | `DetailFeatureResult` | One `DetailField` and its typed choice. |
| Extra selection | `ExtraFeatureResult` | One `ExtraField` and `ExtraSpecification` including optional text/placement/local attachment URI. |
| Fit selection | `FitFeatureResult` | `DesignChoice<FitPreference>`. |
| Measurement selection | `MeasurementFeatureResult` | Method, partial measurement progress, global size and/or saved profile snapshot. |
| Deadline selection | `DeadlineFeatureResult` | Deadline choice and optional date. |
| Budget selection | `BudgetFeatureResult` | `DesignChoice<BudgetAmount>` in EGP piasters. |
| Notes | `NotesFeatureResult` | Nullable note; `null` explicitly clears on successful completion. |
| Designer selection | `DesignerFeatureResult` | Nullable local designer catalog key; no fake server ID. |
| Combined request details | `RequestDetailsFeatureResult` | Deadline/date, budget, notes. |
| Portfolio, reviews, featured, about designer, supporting navigation | `FeatureDestinationResult` | Typed destination; no request field mutation. |

The future route is responsible for returning its typed result. The journey host is responsible for calling `completeFeature` exactly once or `cancelFeature` when Navigator returns `null`. Duplicate completion after context closes is rejected. A destination result navigates within its future feature host; it does not silently mutate the design request.

## Data ownership and persistence

- The controller owns the active and saved in-memory draft and current journey step.
- A feature receives a read-only snapshot. It may stage selection locally and return a complete result only on its own confirm action.
- Cancellation discards feature-local staged edits. Do not mutate the controller while a feature route is open.
- Draft data is scoped by authenticated `userId`; session switch, sign-out and expiry clear active and saved data. No global mutable singleton.
- This phase persists nothing to disk. Do not store measurements, image/audio URIs, recordings or other personal data. Add durable storage only with an agreed privacy/retention and attachment policy.
- Static catalogs are local mock data. Device APIs, AI, upload, portfolio/review services, price/deadline validation, and submission/tracking remain future integrations.

## Data model constraints

Use `DesignChoice<T>` to preserve Unselected, Selected, Deferred, DelegatedToDesigner and NotApplicable. A nullable update uses `NullableFieldUpdate.set(null)` to clear a field. Keep saved measurement data as a snapshot and preserve partial guided values. Garment-specific required measurements are verified for Blazer (Chest, Waist, Shoulder, Arm) and Dress (those four plus Hips and Height); Shirt remains unspecified pending design/product confirmation.

Money is represented in integer piasters (1/100 EGP) pending backend range/rounding policy. Dates are `DateTime` pending timezone and deadline cutoff rules. Local attachment URI types are transient and must not be sent to services without a separately approved upload flow.

## Integration checklist for the future project

1. Inventory the exact 43 row 04-06 states and implementation files on delivery.
2. Map all selection values to the existing model and result classes; add a typed class only if the existing result shape cannot represent the real feature.
3. Verify every screen supports local staging, explicit confirm, and cancel with no draft mutation.
4. Use exact approved assets and localized EN/AR labels; preserve RTL and reduced-motion behavior.
5. Keep API/device/AI adapters outside widgets and do not invent production endpoints.
6. Integrate without replacing this app's entry point, auth, profile, router conventions or session stores.
7. Add feature tests and end-to-end coverage for all scenarios after the screens are integrated.
