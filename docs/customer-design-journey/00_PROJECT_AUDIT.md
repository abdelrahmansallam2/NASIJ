# NASIJ Customer Design Journey — Project audit

Audit date: 2026-12-13. Repository: `D:\fluuter_projects\NASIJ`. Branch observed: `sallam`.

## Scope and constraints

Phase 0 only. No application source, dependency, test, asset, branch, or Git-index changes were made. The working tree was already dirty before this audit; preserve its tracked and untracked content. The only intended additions from this phase are the ten planning documents in this directory.

## Repository state

- Branch: `sallam` (`sallam...origin/sallam` at audit start).
- Latest commits: `4b54c7b` Merge main into sallam preserving auth and Customer Home; `a792693` Complete Customer Home and motion experience; `1838295` Merge pull request #6 from abdelrahmansallam2/revert-5-sallam; `a0c1519` Revert "Sallam"; `b8c6774` Merge pull request #5 from abdelrahmansallam2/sallam.
- Pre-existing modified files: Customer Home screen/data, designer detail and quote destinations, both ARB and generated localization files, text styles, `pubspec.yaml`.
- Pre-existing untracked files include designer/customer images, `customer_bottom_nav.dart`, a designer profile test and image failure artifacts, customer icon/font references, two comparison screenshots, and the Customer Home/profile Figma exports. These were preserved.
- No `AGENTS.md` was found under the repository paths searched. Repository documentation: `README.md`, `references/README.md`, `references/figma/screen_index.md`, `references/figma/links.md`.

## Architecture observed

NASIJ is a Flutter app organized by feature under `lib/features/`, with app-wide wiring in `lib/app/`, shared motion in `lib/core/motion/`, localization in `lib/l10n/`, and shared text styles/widgets in `lib/shared/`. `main.dart` loads preferences and starts `NasijApp`. `NasijApp` owns/injects auth API clients, session store, current-user store, settings controller and the `OnboardingFlow`. There is no central route table or general-purpose router: screens use imperative `Navigator` calls with `NasijPageRoute` and constructor arguments.

State is deliberately lightweight and feature local: `ChangeNotifier` is used by `AppSettingsController`, `AuthSessionStore`, `CurrentUserStore`, and focused auth controllers; form state is held in screen state and immutable-ish draft values. No Riverpod, Bloc, Provider, Redux, or application-wide repository package appears in `pubspec.yaml`. Customer Home catalog/profile content is static data in `customer_home_static_data.dart`; auth/profile calls have focused API clients and a live in-memory session.

Theme uses Material 3 `ColorScheme.fromSeed`; NASIJ customer screens also use explicit palette/text constants. `NasijTextStyles` uses bundled variable Inter and Cormorant Garamond, with system Arabic fallback. English and Arabic ARB files are wired through generated `AppLocalizations`; locale determines Flutter text direction, and existing layouts use directional spacing selectively. `NasijMotion` centralizes timing/easing; `NasijPageRoute`, motion widgets and `NasijImage` consult `MediaQuery.disableAnimations`.

## Reusable implementation

| Need | Current implementation | Reuse/extension |
|---|---|---|
| Auth/session | `AuthSessionStore`, `CurrentUserStore`, typed API clients, expiration and generation guards | Keep intact; gate design route on authenticated customer session; key draft ownership to session user ID. |
| Customer Home | `CustomerHomeScreen`, reusable section/cards/filter widgets, static catalog, bottom nav | Route Studio from Create/Begin and preserve existing home behavior. |
| Designer details | `DesignerDetailScreen`, `PortfolioQuoteScreen`, profile/portfolio/review/availability data | Reuse profile and hand designer ID into new journey. Extend existing profile action to start a design without duplicating profile. |
| Page transitions | `NasijPageRoute`, dialog/sheet helpers | Use for screen transitions; decide separately whether Studio step selection uses local page-state or route pushes. |
| Localization | `app_en.arb`, `app_ar.arb`, generated localizations | Add paired strings for every new user-facing label and error. Follow existing generated-file practice. |
| Motion/reduced motion | `NasijMotion`, image and switcher helpers | Reuse and add scroll-reveal behavior only if supported by Figma; keep disabled-animation behavior. |
| Static imagery | `assets/images/customer/` includes garment categories, hero images, portraits, designer profile exports | Reuse only exact matches; see asset inventory for uncovered Studio/measurement art. |
| Tests | Flutter widget/unit tests with fakes and `MockClient`; `test/goldens/` includes two older onboarding goldens | Follow widget/controller/API-client patterns; create journeys and test matrix before implementation. |

## Missing for this milestone

No Design Request model, Studio/Board/measurement journey screens, design draft persistence, device gallery/camera/microphone flow, custom color entry, or design submission/tracking API exists in `lib/`. No customer design journey localization keys or scenario tests exist. Relevant exact-match assets are present in references for customer category cutouts and designer profile. Runtime measurement illustrations, studio-specific hero/fit image variants, fabrics and some route visuals must be mapped by Figma node and exported only when the source cannot be matched to a runtime image already present.

## Baseline verification

Ran on the pre-existing working tree (before adding these docs):

- `flutter analyze` — exit 0; `No issues found!` (81.7 seconds).
- `flutter test --reporter expanded` — exit 0; **409 tests passed**, `All tests passed!` (44 `*_test.dart` files present; the runner count is authoritative).
- `git diff --check` — exit 0. Git printed existing LF-to-CRLF working-copy notices for five modified Dart files; no whitespace errors.

Flutter resolved the already-declared package set during the checks and reported 19 newer incompatible versions. No dependency declarations were edited. Repeat `git diff --check` after creating docs; do not attribute any pre-existing failures because there were none in these checks.

## Planning index

- [Figma screen inventory](01_FIGMA_SCREEN_INVENTORY.md)
- [All 38 scenarios](02_ALL_38_SCENARIOS.md)
- [Draft state architecture](03_STATE_ARCHITECTURE.md)
- [Navigation map](04_NAVIGATION_MAP.md)
- [Asset inventory](05_ASSET_INVENTORY.md)
- [Implementation roadmap](06_IMPLEMENTATION_ROADMAP.md)
- [Test matrix](07_TEST_MATRIX.md)
- [Backend requirements](08_BACKEND_REQUIREMENTS.md)
- [Progress](09_PROGRESS.md)
