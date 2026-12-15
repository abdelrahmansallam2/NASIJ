# Team ownership: Customer Design Journey

## Scope split

The Main Screens section of Figma page `1034:2246` is split between two Flutter developers. This repository owns rows 01-03 only. The other developer's implementation is a separate Flutter project and is not a dependency of this repository.

| Owner | Figma row | Count | States/screens |
|---|---|---:|---|
| This repository | 01 — Main Flow | 16 | Home, Laila, Welcome, Begin, Pieces 0, Style 0, Preview, Studio, Fit1, Size, Board, Preferences, Confirm, Seal, Sent, Track |
| This repository | 02 — Swipe & Fit States | 11 | Float, Pieces 1, Pieces 2, Style 1-5, Fit0, Fit2, Fit3 |
| This repository | 03 — Inspiration & Inputs | 14 | Capture, Library, Camera, Saved, Reference, Match, Occasion, Suggest, Idea, Write, Record, Listen, Designers, Draft |
| Other developer | 04 — Customization | Part of 43 | 43 states total across rows 04-06; detailed state inventory awaits delivery of their project. |
| Other developer | 05 — Measurements & Review | Part of 43 | Same separate project; do not implement these screens here. |
| Other developer | 06 — Designer & Navigation | Part of 43 | Same separate project; do not implement these screens here. |

Owned total: **41 visual screens/states**. Other developer total: **43 visual screens/states**. Combined Main Screens scope: 84 visual states. The live prototype has 84 unique navigation destinations (81 unconditional and conditional-only Preview `1021:1358`, Match `1024:2435`, Suggest `1024:2437`) and 637 interactions. A visual state or Figma destination is not a requirement for a separate Flutter page.

## Phase 1 delivery in this repository

This phase prepares shared request state, journey/edit context, draft lifecycle, local catalog boundary, typed feature contracts, and foundation tests. It does not build the screens listed above or any screens in rows 04-06. Existing auth, home, designer profile, localization, assets, and tests remain owned by their existing features.

## Integration rules

1. The immutable `DesignRequestDraft` and `DesignChoice<T>` types in this repository define shared state semantics. Do not introduce a second competing request model during integration; map incoming feature data into this model at the feature boundary.
2. The current authenticated customer journey scope owns one `DesignJourneyController`. Feature screens receive an immutable `DesignRequestFeatureRequest`; they do not own account/session state or mutate a global draft.
3. A future feature returns one typed `DesignFeatureOutcome` (or Navigator `null` for cancellation). The journey controller validates feature type, applies the selected field(s), and routes to the exact origin. Do not add a direct dependency on the other Flutter project's path/package.
4. Add only reviewed screens, widgets, assets, localization entries, and dependencies that are required in this repository. Adapt navigation to the typed contract; don't copy a parallel root app, auth stack, or global state layer.
5. Keep feature UI static-first and local until an approved service contract exists. Device access (camera, gallery, microphone) is an injected capability. No screen may imply upload, AI processing, save-to-disk, or server submission where only local behavior exists.
6. Preserve current auth/session, role routing, Arabic RTL, reduced motion, Home/profile behavior, and all existing tests.

## Future merge procedure

When the other project is delivered, review its branch/project history and file list without changing this repository's branch. Identify exact owned row 04-06 screens, reused assets, dependencies, localization, and required shared types. Prepare a file-by-file integration plan, map its field values to this draft and typed results, then bring only agreed code into this feature tree. Resolve names and assets without deleting this repository's local or untracked work. Run formatter, analyzer, all tests, and diff/status checks before the follow-on UI phase is considered complete. Do not merge their application entry point or auth implementation wholesale.

## Open ownership decisions

- Exact individual 43-state list for rows 04-06, when their project is delivered.
- Whether any shared widgets/assets have already been exported in their project and can be used under existing NASIJ paths.
- Compatibility rules for garment-dependent details and measurement data.
