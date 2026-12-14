# Testing strategy

Static audit only. No tests, analyzer, generator, app launch or downloads were run. The 443 passes in prior target progress notes are historical. Existing test/failures images do not establish the current result.

## Reuse and gaps

Source `D:\nasij_flow\nasij_flow\test\widget_test.dart` is a counter smoke test. The nested `nasij_flow/test/widget_test.dart` relative to that root still expects MyApp, while the nested entry point defines NasijDemoApp and lacks a declared flutter_test dev dependency. Neither exercises any of the 65 flow routes. There is no source journey widget, navigation, state, API, localization, RTL, responsive or regression suite to port.

All 48 target test files under test/ are grouped below. Preserve the untracked suites alongside tracked tests.

| Coverage | Existing test files | Reuse and extension |
| --- | --- | --- |
| Journey unit state | `design_journey_controller_test.dart`, `design_request_draft_test.dart` | Defaults, explicit nullable clear, immutable partial measurements, garment invalidation, role/expiry, save/resume, origin restoration, cancellation, mismatched feature and submit guard. Extend to every outcome and wrong-field result. |
| Customer navigation and rendering | `customer_home_destinations_test.dart`, `customer_home_motion_test.dart`, `customer_home_phase21_test.dart`, `customer_home_refinements_test.dart`, `customer_home_screen_test.dart`, `designer_profile_test.dart` | Hero and nav metrics, scroll restoration, directory filters, gallery favorite, selected designer, at-capacity state, quote fallback, placeholders, reduced motion and Arabic widths. Exercise the same routes with journey enabled and disabled. |
| Session, identity and sign-in | `auth_session_role_compatibility_test.dart`, `current_user_api_client_test.dart`, `current_user_store_test.dart`, `dashboard_screen_test.dart`, `sign_in_navigation_test.dart`, `sign_in_screen_test.dart`, `unverified_email_sign_in_test.dart` | Reuse injected HTTP clients, pending profile futures, timeout and unauthorized tests, account A/B and role routing. Add simultaneous editor, sign-out and late-result cases. |
| Registration and verification | `account_ready_screen_test.dart`, `choose_role_artwork_mapping_test.dart`, `registration_api_client_test.dart`, `registration_contact_flow_test.dart`, `registration_draft_test.dart`, `registration_error_messages_test.dart`, `registration_field_contrast_test.dart`, `registration_name_flow_test.dart`, `registration_name_layout_test.dart`, `registration_password_flow_test.dart`, `verify_email_api_client_test.dart`, `verify_email_controller_test.dart`, `verify_email_screen_test.dart` | Keep field validation, role-specific payloads, layout, email OTP, timers and account-ready handoff intact. Assert customer entry after verification. |
| Password recovery | `forgot_password_screen_test.dart`, `new_password_screen_test.dart`, `password_updated_screen_test.dart`, `recovery_verify_code_screen_test.dart`, `reset_password_api_client_test.dart` | Preserve ticket and OTP sequencing, error handling, password update and back to sign-in. No journey reachable from recovery. |
| Localization, typography, motion and forms | `app_localizations_ar_test.dart`, `app_settings_test.dart`, `auth_forms_error_layout_test.dart`, `auth_motion_system_test.dart`, `back_button_consistency_test.dart`, `font_rendering_overflow_test.dart`, `nasij_text_styles_test.dart` | Extend locale restoration, Arabic integrity, shared Back, motion, contrast and narrow layout checks to journey pages. |
| Launch and onboarding | `animated_nasij_logo_test.dart`, `create_screen_test.dart`, `login_api_client_test.dart`, `nasij_background_glows_test.dart`, `onboarding_navigation_flow_test.dart`, `preview_navigation_test.dart`, `splash_gif_timing_test.dart`, `widget_test.dart` | Preserve GIF completion, logo/glows, Create → Preview → Together → Welcome, and root launch. Keep journey welcome separate. |

## New tests, in order

1. Use a controllable clock, AuthSessionStore, injected clients and a real NavigatorObserver. Run the authentic sign-in → signed-in/dashboard stack as well as isolated component tests. Verify one controller per customer, one editor at a time, correct disposal and no profile fetch on scroll or rebuild. Test expired-on-read, old vs new 401, sign-out while editing and role change with same ID.
2. For each proposed editor, pump a populated snapshot and a fresh draft. Test loading where applicable, semantics, disabled actions, user selections, explicit confirm, app Back, system Back, swipe cancellation, null result, double tap and stale result. Compare every draft field including unrelated choices, units and saved state. Test caller history after each result. Ensure entered text survives keyboard insets and deliberate deferral.
3. Render EN/LTR and AR/RTL at 320, 360, 375, 390, 393, 412 and 430 logical pixels, large text (at least 1.3× and 2×), small height and nonzero safe areas. Check directional arrows, hit regions, reading order, unmirrored art, Arabic fallbacks, mixed digits, cm, dates and EGP. Verify paired ARB keys and parameters. Switch locale mid-edit without losing IDs. Light/dark and reduced motion must preserve legibility, selection state and tappability.
4. Bundle-test each approved asset and decode or render it with the target lock. Compare scaled hotspots, tape, portrait and garment crops. Preserve test/goldens/frame15_flutter.png and frame16_flutter.png. Reuse tool/visual_qa/phase02_capture_test.dart, phase21_capture_test.dart and phase21_runtime_main.dart as visual QA references only. Review any baseline change explicitly.
5. API coverage uses fakes and recorded contract fixtures once supplied. Assert no live calls for local choices. Check exact authorized payload, no local-only labels or private URIs, malformed results, offline, 401 for current and replaced sessions, validation, timeouts, retry, duplicate taps, idempotent reconciliation, wrong-owner responses and tracking lifecycle. Only authoritative acknowledgement can yield Sent.
6. Preserve the original CTA and header placeholder tests until an explicitly approved behavior change. Test enabled callbacks separately. Run focused suites after each future slice, then analyzer, full tests and device/visual review before activation. Record actual results separately. Never regenerate goldens to conceal regressions.

## Journey acceptance matrix

Cross-reference [the 38 target scenarios](../../customer-design-journey/02_ALL_38_SCENARIOS.md) and [the existing test matrix](../../customer-design-journey/07_TEST_MATRIX.md). These are proposed checks, including missing capabilities. No row is marked passed by inspection.

| ID | Scenario | Additional acceptance assertion |
| --- | --- | --- |
| 1 | Quick path — size later | Defer explicitly with no size or fabricated cm. |
| 2 | Global size | Exercise XS through XXL and retain previous progress. |
| 3 | Saved measurements | Use owned snapshot, edit a copy, cancel restores original. Reject absent profile. |
| 4 | Guided measurements — blazer | Four fields only, verify after arm. |
| 5 | Guided measurements — dress | Six fields including hips and height. |
| 6 | Finish measuring later | Defer after two fields, reopen at pending field. |
| 7 | Photo — Library | No source picker. Simulate cancel, denial and empty library without mutation. |
| 8 | Photo — Camera | No camera. Inject success, denial and cancellation, no implicit upload. |
| 9 | Photo — Saved | Select a valid saved reference and handle removed favorites. |
| 10 | Photo — Change piece | Retain provenance, clear only incompatible garment data. |
| 11 | Discover by occasion | Map typed occasion, distinguish edit from discovery, no simulated AI success. |
| 12 | Written idea | Preserve writtenIdea separately from notes through Back and resume. |
| 13 | Voice idea | Text cannot satisfy audio. Test permission, cancel, disposal and replay when supported. |
| 14 | Browse pieces and styles | Test boundaries, swipes, thumbnail taps, canceled change and all approved style IDs. |
| 15 | Color | All six palette values, Studio return and delegated state. |
| 16 | Custom color | Check ARGB round trip and disallow unapproved reference mode. |
| 17 | Fabric feel | Feel-only edit preserves specific material. |
| 18 | Specific fabric | Material-only edit preserves feel. |
| 19 | Details — Pocket | Commit only pocket, test delegation, cancel and exact Preferences return. |
| 20 | Details — Sleeve | Commit only sleeve, test delegation, cancel and exact Preferences return. |
| 21 | Details — Collar | Commit only collar, test delegation, cancel and exact Preferences return. |
| 22 | Details — Buttons | Commit only buttons, test delegation, cancel and exact Preferences return. |
| 23 | Details — Length | Commit only length, test delegation, cancel and exact Preferences return. |
| 24 | Details — Backside | Commit only backside, test delegation, cancel and exact Preferences return. |
| 25 | Extras — Logo | Logo placement stays with logo. Reject fake upload. |
| 26 | Extras — Initials | Validate user initials, mixed script and length. No sample text committed. |
| 27 | Extras — Embroidery | Embroidery placement survives editing another extra. |
| 28 | Extras — Print | Print placement and None do not erase unrelated extras. |
| 29 | Fit — Fitted | Fitted survives Board edit, swipe and cancel. |
| 30 | Fit — Relaxed | Relaxed survives Board edit, swipe and cancel. |
| 31 | Fit — Oversized | Oversized survives Board edit, swipe and cancel. |
| 32 | Date | Flexible clears date, enforce cutoff and test both locales. |
| 33 | Budget | EGP conversion, 0 vs open, upper bounds and canceled step. |
| 34 | Final note | Preset vs raw user text, clear vs cancel and notes/idea isolation. |
| 35 | Edit color from board | One direct Board return. Compare every other field and history depth. |
| 36 | Save and resume | Save, leave host, resume same user at stable step. Reject different user, expiry and sign-out. |
| 37 | Designer selection | All designer IDs, capacity, no unintended garment change and existing quote fallback. |
| 38 | Detailed request | Exercise realistic alternatives separately. Verify full review, precise edit returns and one acknowledged send. |
