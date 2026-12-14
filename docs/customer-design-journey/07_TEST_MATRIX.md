# Test matrix

## Existing test architecture

The project uses `flutter_test` widget/unit tests, fake HTTP clients (`MockClient`), injected controllers/stores and `test/goldens/` images. At Phase 0 there were 44 `*_test.dart` files, including auth/session/API tests, localization, motion, Customer Home, destinations, designer profile and existing registration golden/layout tests. Phase 1 adds focused design draft/controller tests; visual journey widget/golden tests remain for the UI phases.

## Baseline

| Command | Result |
|---|---|
| `flutter analyze` | Exit 0, no issues, 81.7 s. |
| `flutter test --reporter expanded` | Exit 0, **409 tests passed**. |
| `git diff --check` | Exit 0; five pre-existing LF→CRLF notices, no whitespace errors. |

## Phase 1 results

| Command | Result |
|---|---|
| `flutter analyze` | PASS; no issues found. |
| `flutter test --reporter expanded` | PASS; **429 tests passed** (20 additional tests over Phase 0 baseline). |
| `git diff --check` | PASS; only pre-existing line-ending notices. |

## Model/controller tests

| Area | Assertions |
|---|---|
| Choice semantics | Distinguish unselected, selected, deferred, designer-delegated, not applicable; empty text is not selection; zero measurement/budget is not silently defaulted. |
| Garment changes | Select shirt/dress/blazer; verify dependent style/detail/measurement clearing or explicit revalidation; independent designer/reference/occasion/note/budget survive. |
| Measurement plan | Blazer requires Chest/Waist/Shoulder/Arm per current Figma route; dress requires these plus Hips/Height; incomplete sets remain draftable but fail complete/review validation if policy says so. |
| Color/material | Named swatch + custom color values; feel/material remain separate; board edit updates only color. |
| Journey position | Stable step IDs, back stack and edit return target survive unrelated edits and save/resume. |
| Session ownership | Account A draft is inaccessible to B; session expiration blocks save/submit; stale async result after account change is ignored. |
| Submission lifecycle | Repeated taps share one in-flight operation; timeout/status unknown is not duplicated; retry uses idempotency key. |

## Widget and route tests

| Journey group | Coverage |
|---|---|
| Entry 1, 37 | Home, designer profile, Laila/selected designer passed into Begin; existing Home scroll and profile back destinations remain stable. |
| 01–06 quick/size | Normal path; XS–XXL; saved profile; guided blazer/dress required fields; finish later and resume partial. |
| 07–10 image reference | Gallery selection/cancel, camera permission denied/cancel/success mock, saved inspiration, match, skip and change garment. |
| 11–14 discovery/idea/browse | Occasion selection; written text persists; recording/listen/retake mock; browse piece/style and next/previous. |
| 15–18 color/fabric | Named swatch, custom color, fabric feel, specific material, board return route versus Studio return. |
| 19–28 details/extras | Six independent detail attributes, “let designer decide”, logo/initials/embroidery/print and per-extra placement. |
| 29–31 fit | Each fit selection and designer-delegated fit; Board and Confirm summaries reflect state. |
| 32–34 preferences | Deadline/date, EGP amount and final note; text/date survive back and edit. |
| 35 Board edit | Board Color → choose new value → Board; all non-color draft fields are byte/value-equal before/after; normal Studio Color returns to Studio. |
| 36 save/resume | Save at multiple stages, restore current step/values, start-new leaves saved draft accessible, user isolation. |
| 38 detailed request | One deterministic end-to-end composite using all central control families; alternate branches tested separately (do not drive all 120 listed nodes as one route). |

## Regression, responsive, accessibility and localization

- Re-run existing auth/session-role, login and Customer Home/profile tests after app integration; customer routes require an authenticated customer role and never consume another role’s draft.
- Test at reference 393×852/390×844 and narrow 320 width plus a larger phone; no overflow or bottom CTA obscured by safe areas/keyboard.
- For every screen with controls: semantic labels, selected state, logical focus order and keyboard/assistive-tech field labels.
- Test English LTR and Arabic RTL, dynamic strings and numeral/currency formatting. Keep email, decimal/measurement inputs and any code fields in appropriate natural input direction.
- Set `MediaQuery.disableAnimations` true and verify all state transitions remain readable/usable without motion. Preserve existing `NasijMotion` conventions.
- Golden/screenshot compare representative Home→Begin, Studio, Colors, Board, SavedFit, Confirm and one Arabic RTL screen after exports are approved. Do not golden every variable combination; use shared widgets + state-focused tests.

## Scenario regression ledger

Use scenario IDs 01–38 in [scenario inventory](02_ALL_38_SCENARIOS.md). For each, maintain a data entry with `entry`, `orderedSteps`, `actions`, `expectedDraftDelta`, `backTarget`, `editOrigin`, `draftBehavior`, `finalNode`, `assetKeys`, `mockDependencies`, and test name. A scenario is complete only when route, state and non-regression assertions pass. Record Figma-specific unresolved selections instead of supplying assumed defaults.

## Phase 1 foundation tests added

| Test file | Coverage |
|---|---|
| `test/design_request_draft_test.dart` | Figma defaults; nullable clear semantics; immutable measurement snapshots and partial progress. |
| `test/design_journey_controller_test.dart` | New request; designer, garment, style, fit and independent field mutation; garment invalidation; blazer/dress measurement evidence; defer and partial data; session save/resume/reset; account isolation and customer-role guard; Board, Studio and Confirm edit return; cancellation rollback; typed destination and mismatched result; duplicate-submit guard. |

These are foundation tests, not the 38 scenario UI regression suite. A typed feature result is local state only and does not imply an API call or device capability.
