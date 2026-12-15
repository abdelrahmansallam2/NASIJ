# Customer Design Journey progress

Last updated: 2026-12-14. Phase: **2.1 — final polish and runtime verification complete**.

## Phase ledger

| Phase | Status | Notes |
|---|---|---|
| 0 — Project audit, Figma analysis and implementation planning | Complete | Repository, Figma page/prototype and assets inspected; ten planning docs created; baseline checks pass. |
| 1 — Designer Profile and related destinations | Complete | Home, profile and destination screens already existed. Refined against the updated 393 × 852 exports; see [Phase 2 refinement](12_PHASE_02_VISUAL_REFINEMENT.md). |
| 2.1 — Final polish and runtime verification | Complete | Fourth hero garment added from the original cut-outs, profile typography corrected to Inter, profile made edge-to-edge with a transparent status bar, Windows runtime run and captured; see [Phase 2.1](13_PHASE_02_1_FINAL_POLISH.md). |
| 2 — Shared design request state and journey navigation | Pending | Proposed `DesignRequestDraft`, choice semantics and edit-return routing in docs. |
| 3 — Welcome, Begin, Pieces, Styles and Preview | Pending | No design journey implementation in `lib/`. |
| 4 — Customization Studio | Pending | No screens or state in `lib/`. |
| 5 — Fit and Measurements | Pending | Required-field mapping is design evidence; backend rules remain open. |
| 6 — Design Board and Final Preferences | Pending | Board color-return behavior is confirmed in prototype. |
| 7 — Confirmation, Submission and Tracking | Pending | Static mock first; production API not specified. |
| 8 — Photo, Camera, Voice and Occasion | Pending | Device permissions and AI/service contracts open. |
| 9 — Draft saving, resuming and editing | Pending | Draft privacy/storage rules need decisions. |
| 10 — Supporting destinations and integration | Pending | Some Customer Home destinations exist; remaining project/inbox/settings routes need scope. |
| 11 — 38 scenario regression tests and visual QA | Pending | Baseline tests exist; no journey tests yet. |

## Current implementation status

- Existing app architecture is feature-first Flutter; imperative `Navigator` + `NasijPageRoute`; ChangeNotifier stores/controllers; static Customer Home data; live auth and in-memory session; EN/AR localization; RTL and reduced-motion utilities.
- Designer profile, Customer Home, related images/localization and a profile test appear in the pre-existing dirty worktree. None was edited during Phase 0.
- No customer design journey screens/model/controller/service have been added.
- Figma access works. Requested page `1034:2246` exists, all 38 route frames are present, 637/637 interactions are returned, and supplied entry IDs 1039:2985 (Laila), 1039:2984 (Home) resolve correctly. MCP does not expose a separate flow-start marker.
- Current interaction graph contains 81 distinct navigation destinations. Prior figure “84 screens/states” needs a canonical definition because repeated visual states can share one destination node.

## Decisions outstanding

1. Confirm supported garments and required measurements/units/ranges; prototype currently depicts blazer four fields and dress six.
2. Confirm draft storage scope, account isolation, retention and attachment persistence.
3. Confirm whether incomplete measurements can reach Submit.
4. Confirm budget precision/range, deadline/timezone rules, designer-choice serialization and compatibility invalidation matrix.
5. Confirm photo/voice permissions, supported formats, upload/storage/privacy and Arabic/English transcription/AI behavior.
6. Confirm submission idempotency, status lifecycle, tracking, retry and notification contracts.
7. Resolve prior “84 screen/state” figure to a count rule (unique Figma nodes vs variable-driven visual states).
8. Inspect/map remaining scenario artwork and obtain export dimensions/IDs for measurement, occasion and design request images.

## Known blockers

- No production design-request, designer selection, measurement, upload, tracking or AI API contract was supplied.
- No canonical 84-state list or variable catalog name for `VariableID:1024:2405` was returned by the current tools; interaction behavior itself is verified.
- Assets for several design journey states have no verified local runtime match. Export only exact source assets before implementing those visuals.
- This repo has a large set of user-owned local modifications/untracked files at the audit baseline; future work must retain them.

## Last verification results

- `flutter analyze`: PASS, exit 0, no issues found (81.7 s).
- `flutter test --reporter expanded`: PASS, exit 0, 409 tests passed.
- `git diff --check`: PASS after documents were added; Git printed only five existing LF/CRLF notices on modified Dart files. An explicit whitespace scan of all ten untracked Markdown files found no trailing spaces (Git's diff check does not include untracked files).
- Branch observed: `sallam`; no branch changes, staging, commits or pushes.

## Deliverables

- [00 Project audit](00_PROJECT_AUDIT.md)
- [01 Figma screen inventory](01_FIGMA_SCREEN_INVENTORY.md)
- [02 All 38 scenarios](02_ALL_38_SCENARIOS.md)
- [03 State architecture](03_STATE_ARCHITECTURE.md)
- [04 Navigation map](04_NAVIGATION_MAP.md)
- [05 Asset inventory](05_ASSET_INVENTORY.md)
- [06 Implementation roadmap](06_IMPLEMENTATION_ROADMAP.md)
- [07 Test matrix](07_TEST_MATRIX.md)
- [08 Backend requirements](08_BACKEND_REQUIREMENTS.md)
- [09 Progress](09_PROGRESS.md)

## Phase 1 milestone: shared foundation and architecture

Updated: 2026-12-13. This Phase 1 refers to the team's current implementation milestone, not the older roadmap's numbered UI phases.

| Work area | Status | Evidence |
|---|---|---|
| Ownership split | Complete | This repo owns Figma Main Screens rows 01-03 (41 visual states); other developer owns rows 04-06 (43 states). See [team ownership](10_TEAM_OWNERSHIP.md). |
| Immutable shared draft | Complete | `DesignRequestDraft`, typed choice statuses, value objects, copy/update and nullable clearing. |
| Journey state/controller | Complete | Session-scoped `ChangeNotifier`, local mutations, garment invalidation, history, edit context, save/resume/reset, submission guard. |
| Feature boundaries | Complete | Typed input snapshots and selection/destination/cancel outcomes; no other-project code dependency. |
| Static data and Figma measurement lists | Complete | Blazer 4 fields, Dress 6; Shirt requirements unknown. |
| Foundation regression tests | Added | Draft and controller unit test files; final full-suite count is recorded after verification below. |
| Owned visual screens | Pending | No new design journey UI screens implemented in this milestone. |
| Other developer's rows 04-06 | Pending integration | Separate project not yet delivered. |

### Current implementation status

- Existing UI and live authentication remain unchanged by this milestone; the new controller is an injectable feature-scope component and is not yet wired to a journey screen.
- Drafts are in-memory and bound to the current authenticated customer. A user change, sign-out or expiry clears active and saved data. Start New Design preserves the one in-memory saved snapshot; Reset clears it. No personal attachments, measurements or voice data are written to disk.
- Editing routes store an explicit origin. Board, Confirm, Preferences, and normal progression return to their recorded origin; cancellation restores the immutable pre-editor snapshot.
- Future API/device/AI operations remain absent. No production endpoint is assumed.

### Outstanding decisions and blockers

- Other project delivery and exact row 04-06 screen list.
- Backend/product compatibility rules when garment changes, measurement ranges/units and Shirt requirements.
- Draft durability and retention; attachment privacy/upload handling.
- EGP range/rounding and date/timezone rules.
- Submission/idempotency, device permissions, AI and tracking service contracts.
- How the future journey scope will be mounted in the app's authenticated customer navigation tree (owned UI is not yet implemented).

### Figma verification update

Figma MCP verified 637 interactions and 84 unique destination nodes: 81 unconditional and conditional-only Preview `1021:1358`, Match `1024:2435`, Suggest `1024:2437`. Board edit variable `VariableID:1024:2405` routes color selection back to Board; normal Studio selection returns to Studio. This updates the Phase 0 count note above; see [inventory](01_FIGMA_SCREEN_INVENTORY.md).

### Phase 1 verification results

| Command | Result |
|---|---|
| `dart format` | PASS; all 7 changed Dart files formatted, no formatting changes on final run. |
| `flutter analyze` | PASS; no issues found (5.0 s). |
| `flutter test --reporter expanded` | PASS; **429 tests passed**, up from 409 baseline (+20). |
| `git diff --check` | PASS; only existing LF-to-CRLF notices for pre-existing modified files. |
| `git status --short` | PASS; branch remains `sallam`; no staging/commit/push/branch operation. Pre-existing dirty files and assets remain present. |

## Phase 2 milestone: Customer Home and Laila profile refinement

Updated: 2026-12-14. Full detail in [Phase 2 refinement](12_PHASE_02_VISUAL_REFINEMENT.md).

| Work area | Status | Evidence |
|---|---|---|
| Reference inspection | Complete | `Home.png` and `Laila.png` are 393 × 852 at 1x; the full-scroll home export verified the lower sections. Figma MCP was unavailable, so component/interaction inspection relied on the exports and existing docs. |
| Customer Home refinement | Complete | Header, left-aligned hero, 360° pill, continue card, designer cards, editorial cards, step tiles, closing CTA and section headings rebuilt to the reference. |
| Laila profile refinement | Complete | Bare menu, gutter, avatar, serif headings, chips and CTA height aligned; data still driven by `customerDesigners()`. |
| Bottom navigation | Unchanged | Shared `CustomerBottomNav` reused on both screens; metrics and keys preserved. |
| Visual QA | Complete | Captures in `references/comparisons/customer-design-journey/phase-02/` produced by `tool/visual_qa/phase02_capture_test.dart`. |
| Regression tests | Added | `test/customer_home_refinements_test.dart` covers the new header actions, designer-card navigation with scroll restoration and the RTL header. |

### Phase 2 verification results

| Command | Result |
|---|---|
| `dart format` | PASS on all changed Dart files. |
| `flutter gen-l10n` | PASS after the specialty separator strings changed. |
| `flutter analyze` | PASS, no issues found. |
| `flutter test --reporter expanded` | PASS; **432 tests passed** (429 baseline + 3 new). |
| `git diff --check` | PASS, no whitespace errors. |
| `git status --short` | Branch remains `sallam`; nothing staged, committed or pushed; unrelated local modifications preserved. |

### Known discrepancies after Phase 2

Four hero dots vs three available garment cut-outs; a reference model photo in the
continue card that does not exist locally; the profile export drawing its header
over the status bar while the app respects `SafeArea`; a lighter bundled display
serif than the reference artwork; and the `before.png` captures that were
overwritten during iteration. All are listed in the Phase 2 document.

## Phase 2.1 milestone: final polish and runtime verification

Updated: 2026-12-14. Full detail in
[Phase 2.1 final polish](13_PHASE_02_1_FINAL_POLISH.md).

| Work area | Status | Evidence |
|---|---|---|
| Fourth hero garment | Complete | `hero_blazer.png` and `hero_abaya.png` cut from the original reference artwork (`references/assets/icons/Customer Icons/`). Four pages, four dots, blazer centred as in the export. |
| Continue Project image | Unavailable | The reference street photograph is not in the repository; the only related original is Omar's studio portrait, which was not reused. The linen cut-out stays, now cropped with `BoxFit.cover`. |
| Laila safe area | Complete | Edge-to-edge ivory header behind a transparent status bar with dark icons; header row 56 → 44, cover 131 → 116; content starts at inset + 44 with no duplicate padding. |
| Laila typography | Complete | Export identity and section headings are a grotesque, not the serif: corrected to Inter w600 (name 24, headings 15). Featured title stays serif, 26 px, two lines. |
| Windows runtime | Complete | `flutter build windows --debug` plus a real `flutter run -d windows` launch, and Home/Laila captures from the Windows engine in `phase-02.1/runtime/`. |
| Mobile | Simulated only | Pixel 7a emulator booted but the APK could not install (`INSTALL_FAILED_INSUFFICIENT_STORAGE`); 320–430 px viewport renders captured instead. |
| Visual QA | Complete | `phase-02.1/{home,laila_profile}/` with reference, before, after, top, middle, bottom and comparison. |
| Regression tests | Added | `test/customer_home_phase21_test.dart` (11 tests). |

### Phase 2.1 verification results

| Command | Result |
|---|---|
| `dart format` | PASS on every changed Dart file. |
| `flutter gen-l10n` | PASS after the EN specialty text change. |
| `flutter analyze` | PASS, no issues found. |
| `flutter test --reporter expanded` | PASS; **443 tests passed** (432 + 11 new). |
| `flutter build windows --debug` | PASS. |
| `git diff --check` | PASS, no whitespace errors. |
| `git status --short` | Branch `sallam`; nothing staged, committed or pushed; unrelated work preserved. |

### Remaining discrepancies after Phase 2.1

The inferred identity of the hidden fourth hero page; a tighter hero crop in the
export than the proportion-preserving `BoxFit.contain` render; the animated
pagination pill versus the export's equal dots; the missing Continue Project
photograph; the real status inset that the Figma frame omits; and mobile
verification that is simulated rather than physical.
