# Architecture compatibility and conversion rules

**Decision** — Integrate individual interactions under the NASIJ customer feature. Retain one root, one Navigator, one authenticated identity and one owner of mutable request state. This is a proposal only.

| Concern | Source behavior | Required target adaptation |
| --- | --- | --- |
| Navigation | Named strings, external override map, backTo, replacements and restart | Constructor injection with NasijPageRoute, Navigator results and the owned JourneyStep history. Keep OnboardingFlow. Never clear the root stack for a new request. |
| State and controllers | Global NasijBrief.I, immediate choices, PageController and local favorite indices | One DesignJourneyController per authenticated customer scope, surviving journey host pops for session resume. Use local staged values for editors, dispose controllers, retain stable catalog IDs. |
| Models | Display strings, dynamic associations and fallback values | DesignRequestDraft, DesignChoice, typed snapshots, enums and stable keys. Confirm only the relevant fields. |
| Services | No runtime API or DTO | Keep current auth clients. For approved endpoints use injected typed clients outside widgets, with target HTTP ownership, parsing and timeouts. Never infer a design endpoint from auth URLs. |
| Errors | No validation or service recovery | Follow target failure enums and localized messages. Validate before commit, preserve retryable edits, reject malformed or wrong-owner data. |
| Loading | Timer forces success, static data elsewhere | Render pending, empty, recoverable failure and success from real state. Disable duplicate sends. Use NasijSkeleton only when waiting for data. |
| Authentication | Demo starts directly in Home | OnboardingFlow owns login, recovery and role dispatch. Require role 1 for draft operations. No new login flow. |
| Session | No owner, global reset, mutable brief shared across screens | Bind to AuthSessionStore. Invalidate editors and saved slot on loss or user change. Verify session identity at async return and re-evaluate same-ID role changes. Avoid storing tokens, personal measurements or attachment URIs in preferences. |
| Theme | NC green #144B3E and NT fixed typography | Customer palette and AppTheme win. Reuse NasijTextStyles, preserve profile editorial serif and fallback fonts. Validate dark backgrounds and selected states. |
| Localization | English labels double as data | Paired app_en.arb and app_ar.arb messages, AppLocalizations, localized designer interpolation, dates, counts, money and semantics. Keep identifiers invariant when locale changes. |
| RTL and layout | Fixed 393 canvas, physical arrows and insets | Directional positioning and icons for chrome. Scale artwork and its hit rectangles together, keep garment anatomy and logos upright, use scrolling and safe bottom clearance. |
| Animation | Per-page constants and implicit Material transitions | NasijMotion curves and durations, NasijPageRoute, reduced-motion branches and reversible page behavior. No timer as business state. |
| Components | Four large screen files, parallel nav and widget library | Split feature-local screens and widgets by function. Reuse CustomerPageShell, CustomerBottomNav, NasijBackButton, existing header logo, NasijImage and press widgets. Keep specialized ruler, stage and choice rows inside design_request. |
| Dependencies | Flutter, flutter_svg, demo lint set | Keep target pubspec and lock resolution. No source package path, router, new state library or font package. |

## Feature return protocol

DesignRequestFeatureRequest carries feature, immutable draft, current origin and optional field. beginFeature requires a draft and owned step with no active editor. beginEdit captures a field. completeFeature accepts one compatible result, restores origin and clears edit state. cancelFeature restores its snapshot. The controller checks the feature category but does not enforce every field-to-result pair or match every destination enum to its feature. Check requested field and expected destination before applying. FitFeatureResult is accepted under measurements. navigation-only FeatureDestinationResult does not create a route or mutate data. No external feature exists for style or garment.

| Source value or behavior | Target mapping and unresolved constraints |
| --- | --- |
| Empty, Open, None, Later, Laila decides | Distinguish Unselected, Selected, Deferred, DelegatedToDesigner, NotApplicable. Do not treat every “Open” as the same. Reserve null Navigator return for cancel. Use NullableFieldUpdate.set(null) for deliberate clearing. |
| Blazer, Dress, Shirt | GarmentType via changeGarment. A change clears style, six details, four extras, sizing method, size, saved profile and progress. Keep color, fabric, designer, references, fit and final preferences. Avoid eager writes while swiping. |
| Two conflicting style lists, three fits, occasion labels | Only Classic has an obvious named style key. Confirm variant1–5 and art, Modern and the missing Oversized fit. Everyday/work/wedding have direct occasion equivalents. Resolve Special occasion explicitly. |
| Start, photos, favorites, voice | StartingMethod tracks provenance. ReferenceCollection contains transient ReferenceImage URIs and attributes. Final inspiration takes InspirationSelection. A local favorite index is not an asset URI. Written idea and notes have different setters. VoiceNoteDraft requires a real local URI. |
| Colors and material | NamedDesignColor for six PaletteColor values. CustomDesignColor needs ARGB. Approve custom swatches and reference handling. FabricFeatureResult carries both FabricFeel and SpecificMaterial choices even when only one changes. |
| Details and extras | DetailFeatureResult with one DetailField and LocalOptionKey. ExtraFeatureResult with logo, initials, embroidery or print and an ExtraSpecification containing option, text, local URI or placement. A single global place or None cannot safely overwrite all extras. |
| Fit and sizing | FitPreference includes oversized. MeasurementFeatureResult replaces method, progress, globalSize and savedProfile together. Explicitly preserve unrelated fields. MeasurementValue supports double and units. Defaults are samples. Derive count from catalog (blazer four, dress six, shirt unknown). Deferred completion retains partial progress. |
| Date and budget | DeadlinePreference supports flexible or specificDate. Relative presets require agreed calculation. Calendar date needs a timezone/cutoff policy. BudgetAmount stores piasters. 1,000 EGP is 100,000 piasters and a 100 EGP step is 10,000. Confirm range and quote semantics. |
| Designer and request details | DesignerFeatureResult carries nullable local designer ID. RequestDetailsFeatureResult edits deadline/date, budget and notes together. A sent brief requires immutable server data, separate from that editor. |
| Submission | beginSubmission guards duplicate in-flight/submitted requests. It does not check all required fields or perform I/O. finishSubmission updates lifecycle only. Validate readiness separately, use a server-agreed idempotency key and reconcile unknown outcomes before retry. |

## Boundary cases to settle

Keep a single feature open. Nested choices such as Fabric → Materials and Extra → Placement are local panels within it. Multi-field editing requires explicit typed support or separate commits. Owned screens cannot complete an external result without an active request. Avoid wrapping ordinary profile browsing in a fake design. Use [06](06_NAVIGATION_MAPPING.md) for the exact push and return sequence.
