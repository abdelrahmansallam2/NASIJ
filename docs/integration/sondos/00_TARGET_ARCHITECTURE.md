# NASIJ target architecture

**Audit date** 15 December 2026 · `D:\fluuter_projects\NASIJ` · `sallam` tracking `origin/sallam` · HEAD `4b54c7b75466342bf9d07acd72c853cd6f82ec17`.

**Recommendation** — Keep NASIJ as the only app, navigator, session and draft owner. The strongest early candidates are local selectors. Connect them through the existing customer session and typed editor contracts before activating user entry points. The source cannot submit a design request.

## Evidence baseline

Read the working tree, including untracked code. No AGENTS.md was found under either root. README.md establishes naming, assets, directionality and translation conventions. Its early foundation status predates working auth. The active design references are [ownership](../../customer-design-journey/10_TEAM_OWNERSHIP.md), [contracts](../../customer-design-journey/11_INTEGRATION_CONTRACTS.md), [navigation](../../customer-design-journey/04_NAVIGATION_MAP.md), [backend questions](../../customer-design-journey/08_BACKEND_REQUIREMENTS.md) and [progress](../../customer-design-journey/09_PROGRESS.md). The code governs current behavior. Prior test results in progress notes are historical.

Git reported 11 unstaged tracked changes and 165 untracked files with full untracked expansion. No staged entries. Modified paths at baseline follow.

- `lib/features/customer_home/customer_home_screen.dart`
- `lib/features/customer_home/data/customer_home_static_data.dart`
- `lib/features/customer_home/screens/designer_detail_screen.dart`
- `lib/features/customer_home/screens/portfolio_quote_screen.dart`
- `lib/l10n/app_ar.arb`
- `lib/l10n/app_en.arb`
- `lib/l10n/app_localizations.dart`
- `lib/l10n/app_localizations_ar.dart`
- `lib/l10n/app_localizations_en.dart`
- `lib/shared/styles/nasij_text_styles.dart`
- `pubspec.yaml`

The untracked set includes five design_request foundation files, CustomerBottomNav, fonts, designer and hero art, controller and visual tests, references, failure images, QA tools and prior audit documents. Preserve them. A checkout of HEAD alone does not contain this architecture.

## Runtime from launch through sign-out

1. `lib/main.dart` initializes bindings, awaits SharedPreferences and AppSettingsController.load, then starts NasijApp. `lib/app/app.dart` creates missing API clients and stores, accepts injection including HTTP clients and splash codec, tracks ownership, closes/disposes owned resources and clears the owned session on disposal.
2. AnimatedBuilder rebuilds one MaterialApp with localized title, themes, locale and OnboardingFlow as home. `lib/features/onboarding/screens/onboarding_flow.dart` manages splash/create, preview, together, welcome, sign-in, role selection, registration name/contact/password, email verification and account ready, plus recovery email, OTP, new password and password updated. _pushOnce and route-current or generation checks protect asynchronous transitions. Named RouteSettings are used for stack predicates. Most pages use Navigator with NasijPageRoute, including push, replacement, pop, popUntil and pushAndRemoveUntil.
3. Login and email verification establish AuthSession. _openDashboard (around line 827) retains the first route, uses signed-in/dashboard, and dispatches role 1 to CustomerHomeScreen via NasijPageRoute, other roles to DashboardScreen via MaterialPageRoute. The customer receives authSessionStore, currentUserStore, onSignOut and onSessionUnavailable. No public journey entry or global route table.
4. `lib/features/auth/session/auth_session_parser.dart` validates token, future zoned UTC expiry, UUID, name, email and role. It accepts integer roles and maps Admin/Customer/Designer/Factory to 0/1/2/3. AuthSessionStore in auth_session.dart is a ChangeNotifier with an injectable clock. currentSession invalidates expired sessions on read. establish rejects expired sessions, clearIfCurrent compares identity. No independent expiry timer or persisted token restore here.
5. CurrentUserStore listens for session changes, issues one profile load per distinct session, exposes signedOut/loading/loaded/failed and manual retry. Generation, identity and response user ID checks reject stale or mismatched data. Current 401 clears only the matching session. Other failures leave sign-in intact. OnboardingFlow listens for loss and schedules guarded sign-in navigation above the first route. Home also defers unavailable callbacks. Sign-out closes the account sheet and clears the store. Preserve the single guarded redirect.

## Service and state boundaries

Paths relative to `lib/features/auth/`. All five clients support injected HTTP and timeouts (15 seconds by default), parse expected response shapes and expose typed failures. Endpoint suffixes below are relative to the configured `https://nasij.runasp.net/api/v1/auth/`. No network calls were made for this audit.

| Client file | Operations | Consumers and model boundaries |
| --- | --- | --- |
| sign_in/services/login_api_client.dart | login | SignInScreen callbacks, credentials/unverified handling, AuthSessionParser |
| registration/services/registration_api_client.dart | register | RegistrationDraft with role-dependent fields, RegisteredAccount, field errors and registration_error_messages.dart |
| registration/services/verify_email_api_client.dart | verify-email, resend-verification | VerifyEmailController extends OtpCodeController, cooldown, submission/resend locks, verified session |
| password_recovery/services/reset_password_api_client.dart | forgot-password, verify-reset-otp, reset-password | RecoveryResetTicket, generation, expiry and invalid-code handling |
| profile/current_user_api_client.dart | me | Authenticated CurrentUser with identity, status and role-specific fields, CurrentUserStore |

Screen-local State owns text, scroll, focus and animation controllers. Shared dependencies travel through constructors and callbacks. Auth widgets include password field/visibility, OTP inputs, verification email row, resend area and registration progress/field styling. Preserve validators, localized failures and pending guards. No design API client or persistence layer was found.

## Customer surface

Under `lib/features/customer_home/`, customer_home_screen.dart observes stores, uses PopScope(canPop false), account sheet, hero PageController, scroll anchors, designer and category rails, editorial content and fixed navigation. Header notifications/settings show localized placeholders. Home/Designers select and scroll. Create/Projects/Inbox callbacks are null. See [06](06_NAVIGATION_MAPPING.md) for exit details.

- screens/all_designers_screen.dart searches and filters, optionally by initialStyle. Designer cards open screens/designer_detail_screen.dart or screens/portfolio_quote_screen.dart with designerId. Profile exposes optional onStartDesign, onReadReviews and onPreview3d. Without overrides Start opens portfolio/quote, reviews and preview show coming-soon. Quote request shows a local showNasijDialog. No quote transport.
- screens/explore_styles_screen.dart → style_category_screen.dart by categoryId → filtered designers or detail. screens/inspiration_gallery_screen.dart → inspiration_detail_screen.dart by itemId → designer. data/customer_home_static_data.dart constructs localized CustomerDesigner records (laila, omar, nour), CustomerPortfolioPiece, CustomerDesignerReview, StyleCategory, StyleExample and InspirationItem. customerSavedInspirationNotifier is a file-level ValueNotifier of local IDs, independent of auth and draft ownership.
- widgets/ contains CustomerBottomNav, CustomerPageShell, DesignerGridCard, InspirationGridCard, NasijFilterChip and StyleCategoryCard. Retain layout metrics, stable Keys, role and availability checks, localized semantics and existing callbacks.

## Journey foundation present only in the working tree

All five files below are under `lib/features/design_request/`. No app or customer code instantiates DesignJourneyController. There are no rendered journey screens in this feature yet.

| File | Actual contract |
| --- | --- |
| models/design_request_draft.dart | Immutable owner-scoped choices, references, extras, measurement snapshots, nullable updates, lifecycle. newJourney seeds blazer, classic, regular, deferred measurement and flexible deadline. |
| data/design_journey_catalog.dart | Three garments, six style keys, six palette colors, four feels, four materials, six global sizes, four fits and garment-specific field lists. |
| navigation/journey_step.dart | 41 owned steps or states, 15 external feature kinds, locations, edit modes and fields. These are identifiers, not registered pages. |
| navigation/design_request_feature_contracts.dart | Read-only feature request, typed outcomes and navigation-only destinations. |
| controllers/design_journey_controller.dart | Customer-only ChangeNotifier, active draft, one saved in-memory slot, history, edit snapshot and origin, setters, rollback, save/resume and submission guards. Clears on observed user ID change. No I/O. |

## Visual conventions

Use descriptive snake_case files, named classes and typed inputs. Feature UI stays in screens/ and widgets/, shared reuse in lib/shared/. Both package:nasij imports and local relative imports occur. Preserve nearby style.

`lib/app/theme/app_theme.dart` uses Material 3 light/dark seeded from #1F4D3A. Customer tokens in static data include #F7F5F0 background, #164B3F green, #1F1F1C ink and #6B6B62 secondary. Fixed customer colors need explicit dark contrast review. `lib/shared/styles/nasij_text_styles.dart` provides Inter and editorial Cormorant Garamond, with Noto Sans Arabic, Noto Naskh Arabic, Geeza Pro and Arial fallback names. Only the two Latin families are bundled.

AppSettingsController persists settings.localeCode and settings.themeMode, default en/system. l10n.yaml uses lib/l10n/app_en.arb as template, app_ar.arb as peer, 343 non-metadata keys counted in each. Use generated AppLocalizations, directional padding/alignment and natural email/OTP direction. Never manually patch generated Dart.

`lib/core/motion/` contains NasijMotion, NasijPageRoute (320 ms fade with signed 0.045 slide, fade only under disableAnimations), showNasijDialog, NasijPressable, NasijPressScale, NasijMotionSwitcher, NasijAnimatedMessage, NasijScrollReveal, NasijImage and NasijSkeleton. Reuse NasijBackButton and onboarding header logo. Preserve animated splash and account transitions. [05](05_ASSET_MAPPING.md), [07](07_DEPENDENCY_AUDIT.md) and [08](08_TESTING_STRATEGY.md) cover assets, packages and the 48 target test files.
