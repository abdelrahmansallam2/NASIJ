# Integration roadmap for approval

**No phase has started.** Phase 1 below means the first proposed integration change after this audit. It builds on the target's existing, untracked journey foundation. These file paths are proposals, not files created in the audit. Treat each lettered phase as a separate review and test unit.

## Scope and prerequisites

- Protect the existing local work before implementation. Keep one app, one Navigator and one customer journey owner. No path dependency or source code transplant. Apply the decisions in [03](03_SCREEN_MAPPING.md).
- Source files below are relative to `D:\nasij_flow\nasij_flow\nasij_flow\lib\nasij_flow\`. Each slice also references nasij_router.dart for variant settings, nasij_core.dart for current values and nasij_widgets.dart for presentation. Route keys map to declarations in [02](02_COMPLETE_SCREEN_INVENTORY.md).
- Target J/ expands to `lib/features/design_request/` and C/ to `lib/features/customer_home/`. Existing shared inputs are J/models/design_request_draft.dart, J/navigation/journey_step.dart, J/navigation/design_request_feature_contracts.dart, J/controllers/design_journey_controller.dart and J/data/design_journey_catalog.dart. Keep feature files cohesive. Split independent call sites within an activation phase when practical.
- Each UI slice includes paired `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb` changes for new copy only, target localization generation in a later approved implementation, and asset registration in pubspec.yaml only if required by [05](05_ASSET_MAPPING.md). Source filenames below identify candidates. Exact target reuse or hold decisions in 05 take precedence. No dependency upgrade.
- Each slice runs its named proposed test file, relevant existing regressions and [08](08_TESTING_STRATEGY.md) locale, motion and viewport checks. A slice passes only with the stated behavior, no new analyzer findings or existing regression, and no unrelated tree changes. Test earlier components with injected requests before the full host is reachable. Keep incomplete branches inaccessible. Roll back an activation by disconnecting its new callback, retaining existing fallbacks and saved data.

## Order of work

01–02 establish shared boundaries. 03–10c can be evaluated independently on that foundation. 11–12 compose the owned journey using only accepted editors. 13 adds optional starts. 14 activates completed local flows. 15 can proceed independently after 01–02. 16a is optional. 16b–d require backend contracts in sequence. 16e and 16f require separate service approval. No fake requests or placeholder routes.

### 01 · Customer scope and return protocol

- **Screens and source** HomeScreen (home), DesignerProfileScreen (designer) from `screens_flow.dart`.
- **Target files** `J/navigation/design_journey_host.dart`, `J/navigation/design_request_feature_contracts.dart`, `J/controllers/design_journey_controller.dart`, `C/customer_home_screen.dart`.
- **Components** Customer lifetime owner, route-result adapter and back handling. No user-visible entry.
- **Assets** No additional artwork.
- **Navigation and state** One injected session, one typed push and result. Cancel on loss. Guard mismatched field and late completion.
- **API or prerequisite** Existing auth only.
- **Tests and acceptance** `test/sondos_01_test.dart` — Account switch and null return. No draft survives loss, no duplicate navigation or root changes.

### 02 · Shared UI and asset readiness

- **Screens and source** StudioScreen (studio), ColorsScreen (colors) from `screens_flow.dart`, `screens_customization.dart`.
- **Target files** `J/widgets/journey_page.dart`, `J/widgets/choice_tile.dart`, `J/widgets/garment_stage.dart`.
- **Components** Header, progress, staged choice, responsive Stage and semantic buttons in isolation.
- **Assets** `halo.svg`, `floor.svg`, `look_blazer.png`.
- **Navigation and state** Inject actions. Brief disabled during editor. No new live routes.
- **API or prerequisite** Local.
- **Tests and acceptance** `test/sondos_02_test.dart` — Render 320–430 in both locales. Stage and hotspots scale together. No new dependency.

### 03 · Palette editor

- **Screens and source** ColorsScreen (colors), CustomColorScreen (customColor) from `screens_customization.dart`.
- **Target files** `J/screens/color_editor_screen.dart`, `J/widgets/color_swatch.dart`.
- **Components** Palette and alternate panel. Hold unresolved custom choices.
- **Assets** `editorial_21.png`.
- **Navigation and state** Begin color, return ColorFeatureResult to exact caller, cancel unchanged.
- **API or prerequisite** Local ARGB rules.
- **Tests and acceptance** `test/sondos_03_test.dart` — Studio and Board swatches, custom cancel, delegation. Only color changes.

### 04 · Fabric editor

- **Screens and source** FabricScreen (fabric), MaterialsScreen (materials) from `screens_customization.dart`.
- **Target files** `J/screens/fabric_editor_screen.dart`.
- **Components** Feel tiles and nested material list.
- **Assets** `editorial_21.png`, `editorial_22.png`, `editorial_23.png`, `editorial_24.png`, `editorial_25.png`.
- **Navigation and state** One fabric route with local stages, both fields returned atomically.
- **API or prerequisite** Local.
- **Tests and acceptance** `test/sondos_04_test.dart` — Feel-only, material-only and cancel tests retain the other field.

### 05 · Construction pilot

- **Screens and source** DetailsScreen (details), PocketScreen (pocket) from `screens_customization.dart`.
- **Target files** `J/screens/detail_editor_screen.dart`, `J/widgets/detail_hotspots.dart`.
- **Components** One detail selector and accessible pocket hotspot plus list equivalent.
- **Assets** `editorial_30.png`, `editorial_31.png`, `editorial_32.png`.
- **Navigation and state** Pass pocket field and typed key. Preserve direct Preferences origin.
- **API or prerequisite** Approved local keys.
- **Tests and acceptance** `test/sondos_05_test.dart` — Hotspot and row agree. Back discards local changes. No second active feature.

### 06a · Sleeve and neckline

- **Screens and source** SleeveScreen (sleeve), CollarScreen (collar) from `screens_customization.dart`.
- **Target files** `J/data/detail_options.dart`, `J/screens/detail_editor_screen.dart`.
- **Components** Reuse detail selector with per-field options.
- **Assets** `look_blazer.png`.
- **Navigation and state** Return requested DetailField only, including delegation.
- **API or prerequisite** Local keys and compatibility.
- **Tests and acceptance** `test/sondos_06a_test.dart` — Both fields independently round-trip from Studio and Preferences.

### 06b · Finishes and construction

- **Screens and source** ButtonsScreen (buttons), LengthScreen (length), BacksideScreen (backside) from `screens_customization.dart`.
- **Target files** `J/data/detail_options.dart`, `J/screens/detail_editor_screen.dart`.
- **Components** Button, length and back option sets.
- **Assets** `editorial_45.png`, `look_blazer.png`.
- **Navigation and state** Same single-field return. Filter unsupported garments.
- **API or prerequisite** Local compatibility.
- **Tests and acceptance** `test/sondos_06b_test.dart` — Each choice isolated. Garment change invalidates dependent options.

### 07a · Extras and placement

- **Screens and source** ExtrasScreen (extras), PlaceScreen (place) from `screens_customization.dart`.
- **Target files** `J/screens/extra_editor_screen.dart`, `J/widgets/placement_options.dart`.
- **Components** Embroidery and print selector with placement. Hold Other and broad None.
- **Assets** `look_blazer.png`.
- **Navigation and state** Carry originating field through local panels, commit one ExtraFeatureResult.
- **API or prerequisite** Local keys.
- **Tests and acceptance** `test/sondos_07a_test.dart` — Editing print preserves embroidery. Canceled placement has no side effects.

### 07b · Text and logo

- **Screens and source** TextScreen (text), LogoScreen (logo) from `screens_customization.dart`.
- **Target files** `J/screens/extra_editor_screen.dart`, `J/widgets/extra_content_field.dart`.
- **Components** Validated text and optional supported logo choice.
- **Assets** `look_blazer.png`.
- **Navigation and state** Bind text, placement and optional URI to one specification. No fake upload.
- **API or prerequisite** No network. Attachments gated by approved picker..
- **Tests and acceptance** `test/sondos_07b_test.dart` — No MH default. Test Arabic initials, denial and cancel. Unsupported attachments absent.

### 08 · Global size and deferral

- **Screens and source** SizeChoiceScreen (sizeChoice), GlobalScreen (global) from `screens_flow.dart`, `screens_measurements.dart`.
- **Target files** `J/screens/size_screen.dart`, `J/screens/measurement_editor_screen.dart`.
- **Components** Method tiles and six size options. Hide unsupported methods.
- **Assets** `editorial_37.png`, `measurement_photo.png`, `editorial_36.png`.
- **Navigation and state** Open measurements, preserve snapshots. Later defers. Only normal progression continues to Board.
- **API or prerequisite** Local.
- **Tests and acceptance** `test/sondos_08_test.dart` — All sizes and deferred progress survive edit and cancel.

### 09a · Guided editor pilot

- **Screens and source** ChestScreen (chest), WaistScreen (waist) from `screens_measurements.dart`.
- **Target files** `J/widgets/measurement_scene.dart`, `J/screens/measurement_editor_screen.dart`.
- **Components** Responsive mannequin, ruler and stepper in isolated editor.
- **Assets** `mannequin_legs.svg`, `mannequin_left_arm.svg`, `mannequin_right_arm.svg`, `mannequin_neck.svg`, `mannequin_torso.svg`, `mannequin_head.svg`.
- **Navigation and state** Stage cm values and cursor. Back navigates locally, Finish later returns partial progress.
- **API or prerequisite** Confirm units and ranges.
- **Tests and acceptance** `test/sondos_09a_test.dart` — No default becomes measured. Tap regions, progress and partial resume verified.

### 09b · Blazer guidance

- **Screens and source** ShoulderScreen (shoulder), ArmScreen (arm), VerifyScreen (verify) from `screens_measurements.dart`.
- **Target files** `J/screens/measurement_editor_screen.dart`, `J/widgets/measurement_summary.dart`, `J/data/design_journey_catalog.dart`.
- **Components** Complete four-field path and editable review.
- **Assets** `editorial_36.png`.
- **Navigation and state** Use catalog sequence. Verify before returning typed result.
- **API or prerequisite** Local validation.
- **Tests and acceptance** `test/sondos_09b_test.dart` — Four steps only, no forced six or fabricated hips/height. Shirt stays gated.

### 09c · Dress guidance

- **Screens and source** HipsScreen (hips), HeightScreen (height) from `screens_measurements.dart`.
- **Target files** `J/screens/measurement_editor_screen.dart`, `J/widgets/measurement_scene.dart`.
- **Components** Two additional tapes with dynamic denominator.
- **Assets** `mannequin_legs.svg`, `mannequin_left_arm.svg`, `mannequin_right_arm.svg`, `mannequin_neck.svg`, `mannequin_torso.svg`, `mannequin_head.svg`.
- **Navigation and state** Dress extends arm to hips then height and Verify.
- **API or prerequisite** Local validation.
- **Tests and acceptance** `test/sondos_09c_test.dart` — Six-step dress and four-step blazer tests pass independently.

### 09d · Saved measurement profile

- **Screens and source** SavedFitScreen (savedFit) from `screens_measurements.dart`.
- **Target files** `J/screens/measurement_editor_screen.dart`, `J/widgets/measurement_summary.dart`.
- **Components** Review and edit an immutable supplied snapshot.
- **Assets** `editorial_36.png`, `measurement_photo.png`.
- **Navigation and state** Guard ownership, return saved profile or guided selection to originating step.
- **API or prerequisite** Injected snapshot. Real saved profiles need approved account API..
- **Tests and acceptance** `test/sondos_09d_test.dart` — Empty state, wrong user, edit rollback and unit preservation proven.

### 10a · Deadline

- **Screens and source** DeadlineScreen (deadline), DateScreen (date) from `screens_measurements.dart`.
- **Target files** `J/screens/deadline_editor_screen.dart`.
- **Components** Localized calendar and flexible preference.
- **Assets** `editorial_40.png`.
- **Navigation and state** Single deadline outcome with nullable date. Discard on Back.
- **API or prerequisite** Confirm date policy.
- **Tests and acceptance** `test/sondos_10a_test.dart` — Invalid dates blocked, stale dates clear. No fixed sample dates.

### 10b · Budget

- **Screens and source** BudgetScreen (budget), AmountScreen (amount) from `screens_measurements.dart`.
- **Target files** `J/screens/budget_editor_screen.dart`, `J/widgets/amount_stepper.dart`.
- **Components** Mode selector and EGP amount input.
- **Assets** `editorial_41.png`.
- **Navigation and state** Return BudgetFeatureResult in piasters. Keep quote semantics distinct.
- **API or prerequisite** Confirm limits and open mode.
- **Tests and acceptance** `test/sondos_10b_test.dart` — Round trip, bounds, cancel and quote tests pass.

### 10c · Final notes

- **Screens and source** NoteScreen (note), VoiceNoteScreen (voice) from `screens_measurements.dart`, `screens_flow.dart`.
- **Target files** `J/screens/notes_editor_screen.dart`.
- **Components** Text-only notes, accessible multiline field. Reject voice label for typing.
- **Assets** `editorial_45.png`.
- **Navigation and state** NotesFeatureResult, including clear, returns to origin. No recording route.
- **API or prerequisite** Local text policy.
- **Tests and acceptance** `test/sondos_10c_test.dart` — Clear differs from cancel. No audio claim or idea overwrite.

### 11a · Owned journey entry

- **Screens and source** WelcomeScreen (welcome), CarouselChoiceScreen (wearChoice), StartOptionsScreen (startOptions) from `screens_flow.dart`.
- **Target files** `J/screens/journey_welcome_screen.dart`, `J/screens/begin_screen.dart`, `J/navigation/design_journey_host.dart`.
- **Components** Intro and method cards. Fold redundant wear prompt into later selector.
- **Assets** `editorial_41.png`, `editorial_45.png`, `editorial_21.png`, `look_blazer.png`.
- **Navigation and state** In isolated host, startNewDesign with captured designer, choose supported method. Preserve saved slot.
- **API or prerequisite** Local.
- **Tests and acceptance** `test/sondos_11a_test.dart` — No collision with onboarding Welcome. Back restores caller. Unavailable paths hidden.

### 11b · Garment selection

- **Screens and source** CarouselChoiceScreen (pieceCarousel), BriefOptionScreen (pieceChoice) from `screens_flow.dart`.
- **Target files** `J/screens/piece_screen.dart`, `J/widgets/choice_carousel.dart`.
- **Components** Accessible PageView, thumbnails and staged edit.
- **Assets** `look_blazer.png`, `portfolio_ivory.png`, `portfolio_shirting.png`, `favorite.svg`, `favorite_filled.svg`, `arrow_right.svg`.
- **Navigation and state** One owned selector for progression or edit. changeGarment on commit only.
- **API or prerequisite** Confirm garment art.
- **Tests and acceptance** `test/sondos_11b_test.dart` — Swipe cancellation preserves existing draft. Committed change invalidates only dependent values.

### 11c · Style and preview

- **Screens and source** CarouselChoiceScreen (styleCarousel), BriefOptionScreen (styleChoice), StartingPointScreen (startingPoint) from `screens_flow.dart`.
- **Target files** `J/screens/style_screen.dart`, `J/screens/design_preview_screen.dart`, `J/data/design_journey_catalog.dart`.
- **Components** Reuse carousel and preview rows. Resolve all six style IDs first.
- **Assets** `style_relaxed.png`, `style_minimal.png`, `style_bold.png`, `style_elegant.png`, `style_classic.png`.
- **Navigation and state** selectStyle, then preview. Edits return to preview or summary.
- **API or prerequisite** Approved style mapping and missing image.
- **Tests and acceptance** `test/sondos_11c_test.dart` — Every approved style survives locale switch and preview edit. No guessed variant IDs.

### 11d · Studio and fit

- **Screens and source** StudioScreen (studio), FitScreen (fit) from `screens_flow.dart`.
- **Target files** `J/screens/studio_screen.dart`, `J/screens/fit_screen.dart`.
- **Components** Garment stage, independent tool launchers and fit selector.
- **Assets** `fit_fitted.png`, `fit_regular.png`, `fit_relaxed.png`, `halo.svg`, `floor.svg`.
- **Navigation and state** Wire editors 03–07 and size. Owned fit setter or measurements result for Board edit.
- **API or prerequisite** Oversized art and policy needed.
- **Tests and acceptance** `test/sondos_11d_test.dart` — Correct garment art, four fit states and single Back per step. No reset loop.

### 12a · Summary and final preferences

- **Screens and source** BoardScreen (board), PreferencesScreen (preferences) from `screens_flow.dart`.
- **Target files** `J/screens/design_board_screen.dart`, `J/screens/preferences_screen.dart`, `J/widgets/draft_summary.dart`.
- **Components** Shared typed summary, accessible rows and edit triggers.
- **Assets** `editorial_22.png`, `editorial_45.png`, `look_blazer.png`, `portfolio_ivory.png`, `portfolio_shirting.png`.
- **Navigation and state** beginEdit with explicit field and origin. Separate owned choice edits from feature results.
- **API or prerequisite** Local.
- **Tests and acceptance** `test/sondos_12a_test.dart` — All applicable fields displayed. One return after edit, untouched fields preserved.

### 12b · Confirmation and draft lifecycle

- **Screens and source** ReadyScreen (ready) from `screens_flow.dart`.
- **Target files** `J/screens/confirmation_screen.dart`, `J/screens/saved_draft_screen.dart`, `J/navigation/design_journey_host.dart`.
- **Components** Reuse full summary and selected designer. Save and resume at stable steps.
- **Assets** `laila_profile.png`.
- **Navigation and state** Direct confirmationEdit return, session save/resume. No live send action.
- **API or prerequisite** Local.
- **Tests and acceptance** `test/sondos_12b_test.dart` — Save, host exit, same-user resume, new design and expiry tested. No false success.

### 13a · Saved inspiration

- **Screens and source** SavedInspirationScreen (savedInspiration) from `screens_flow.dart`.
- **Target files** `J/screens/saved_inspiration_screen.dart`, `C/data/customer_home_static_data.dart`.
- **Components** Use existing saved IDs and gallery art, empty state.
- **Assets** Target gallery.
- **Navigation and state** Owner-safe selection updates references or final inspiration depending on origin.
- **API or prerequisite** Local. No upload..
- **Tests and acceptance** `test/sondos_13a_test.dart` — Removed items and account changes cannot leak selections. No index coupling.

### 13b · Occasion and written start

- **Screens and source** BriefOptionScreen (occasionChoice), VoiceNoteScreen (voice) from `screens_flow.dart`.
- **Target files** `J/screens/occasion_screen.dart`, `J/screens/written_idea_screen.dart`.
- **Components** Typed occasion selector and clearly labeled text entry.
- **Assets** No additional artwork.
- **Navigation and state** Owned method routes, updateOccasion or updateWrittenIdea. Hold AI and recording paths.
- **API or prerequisite** Local mapping only.
- **Tests and acceptance** `test/sondos_13b_test.dart` — Cancel returns to Begin. No false match, recording or transcription.

### 14 · Customer activation

- **Screens and source** HomeScreen (home), DesignerProfileScreen (designer) from `screens_flow.dart`.
- **Target files** `C/customer_home_screen.dart`, `C/widgets/customer_bottom_nav.dart`, `C/screens/designer_detail_screen.dart`, `C/screens/all_designers_screen.dart`, `C/screens/style_category_screen.dart`, `C/screens/inspiration_detail_screen.dart`.
- **Components** Use existing callbacks. Exercise each designer launch site separately before enabling.
- **Assets** Target Home/profile.
- **Navigation and state** Connect only completed local paths to scoped host. Keep scroll, capacity, account sheet, role routing and quote fallback.
- **API or prerequisite** Existing auth only.
- **Tests and acceptance** `test/sondos_14_test.dart` — Login, Create, profile, Back, sign-out, expiry and noncustomer regression pass. No unsupported CTA.

### 15a · Portfolio and featured

- **Screens and source** PortfolioScreen (portfolio), FeaturedScreen (featured) from `screens_designer.dart`.
- **Target files** `C/screens/portfolio_quote_screen.dart`, `C/screens/designer_detail_screen.dart`, `C/data/customer_home_static_data.dart`.
- **Components** Reuse selected portfolio and still featured art.
- **Assets** Target portfolio.
- **Navigation and state** Use typed item identity. Preserve quote and preview fallback.
- **API or prerequisite** Local.
- **Tests and acceptance** `test/sondos_15a_test.dart` — Different designers resolve different content. No misleading 3D claim.

### 15b · Look variants

- **Screens and source** LookAScreen (lookA), LookBScreen (lookB), LookCScreen (lookC), LookDScreen (lookD) from `screens_designer.dart`.
- **Target files** `C/screens/portfolio_item_screen.dart`, `C/data/customer_home_static_data.dart`.
- **Components** One parameterized image viewer, no four hard-coded pages.
- **Assets** `portfolio_ivory.png`, `portfolio_soft.png`, `portfolio_olive.png`, `portfolio_shirting.png`.
- **Navigation and state** Push from portfolio, pop to caller, handle invalid IDs.
- **API or prerequisite** Approved item keys and crops.
- **Tests and acceptance** `test/sondos_15b_test.dart` — Each validated item resolves or is hidden. No duplicate portfolio stack.

### 15c · Reviews and about

- **Screens and source** ReviewsScreen (reviews), AboutLailaScreen (aboutLaila) from `screens_designer.dart`.
- **Target files** `C/screens/designer_detail_screen.dart`, `C/screens/designer_reviews_screen.dart`.
- **Components** Reuse inline bio and review, optional approved review detail.
- **Assets** `reviewer_avatar.png`, `about_laila.png`.
- **Navigation and state** Bind onReadReviews by designer ID. No fixed Laila routing.
- **API or prerequisite** Local preview. Verified lists require service..
- **Tests and acceptance** `test/sondos_15c_test.dart` — No invented reviews, availability or verification. Back retains profile scroll.

### 16a · Supporting links

- **Screens and source** MenuScreen (menu), SettingsScreen (settings) from `screens_designer.dart`.
- **Target files** `C/customer_home_screen.dart`, `C/screens/customer_settings_screen.dart`.
- **Components** Extend account sheet only when destinations work. Do not import demo Menu.
- **Assets** Target icons.
- **Navigation and state** Push supported settings, keep retry and sign-out. Never write draft as account settings.
- **API or prerequisite** Existing settings.
- **Tests and acceptance** `test/sondos_16a_test.dart` — Original account and recovery flows remain intact. Unsupported rows unavailable.

### 16b · Submission contract and pending state

- **Screens and source** SendingScreen (sending) from `screens_flow.dart`.
- **Target files** `J/services/design_request_api_client.dart`, `J/controllers/design_journey_controller.dart`, `J/screens/submission_screen.dart`.
- **Components** Injected service, validation, pending and recoverable error UI.
- **Assets** `sending_idea.png`.
- **Navigation and state** beginSubmission once, confirm session generation before finish. Reconcile ambiguous timeout.
- **API or prerequisite** Approved auth, DTO, idempotency and lookup contract.
- **Tests and acceptance** `test/sondos_16b_test.dart` — Duplicate, timeout, stale response and failure tests. Timer cannot produce success.

### 16c · Receipt and details

- **Screens and source** SentScreen (sent), BriefSentScreen (briefSent) from `screens_flow.dart`, `screens_designer.dart`.
- **Target files** `J/models/design_request_receipt.dart`, `J/screens/request_receipt_screen.dart`.
- **Components** Acknowledgement and read-only immutable detail.
- **Assets** `envelope_confirmation.png`.
- **Navigation and state** Only acknowledged receipt opens Sent. Fresh design preserves saved slot and dashboard.
- **API or prerequisite** Server ID and authorized details.
- **Tests and acceptance** `test/sondos_16c_test.dart` — Editing a later draft cannot change receipt. Missing ID blocks success.

### 16d · Status and projects

- **Screens and source** TrackScreen (track), ProjectsScreen (projects) from `screens_flow.dart`, `screens_designer.dart`.
- **Target files** `J/services/request_status_api_client.dart`, `J/screens/request_status_screen.dart`, `C/screens/projects_screen.dart`.
- **Components** Authorized list, timeline, empty/error states.
- **Assets** Target nav.
- **Navigation and state** Enable Projects only with owner checks and validated status navigation.
- **API or prerequisite** List and lifecycle service.
- **Tests and acceptance** `test/sondos_16d_test.dart` — Cross-user denial, offline retry, stale ID, Back and sign-out tests pass.

### 16e · Inbox

- **Screens and source** InboxScreen (inbox) from `screens_designer.dart`.
- **Target files** `C/screens/inbox_screen.dart`, `C/services/inbox_api_client.dart`.
- **Components** Real thread list with authorized links.
- **Assets** Target nav.
- **Navigation and state** Enable Inbox slot only after supported thread navigation.
- **API or prerequisite** Messaging contract.
- **Tests and acceptance** `test/sondos_16e_test.dart` — No static links posing as conversations. Unauthorized and empty cases tested.

### 16f · Notifications

- **Screens and source** NotificationsScreen (notifications) from `screens_designer.dart`.
- **Target files** `C/screens/notifications_screen.dart`, `C/services/notifications_api_client.dart`.
- **Components** Scoped alert list and validated links.
- **Assets** Target icons.
- **Navigation and state** Replace placeholder only for ready destinations. Preserve account sheet.
- **API or prerequisite** Notification contract.
- **Tests and acceptance** `test/sondos_16f_test.dart` — Wrong-account events rejected. Back returns to exact caller.

## Work outside the delivered implementation

Capture, library, camera, reference matching, suggestion services, real voice record/listen, avatar editing, 3D rendering and persistent cross-device drafts are outside the working source functionality. Schedule separate capability decisions before making these available. Follow the target ownership and backend notes. They are not prerequisites for isolated local editor review.
