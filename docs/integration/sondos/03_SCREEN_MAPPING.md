# Source-to-target screen decisions

The authoritative baseline is the target working tree, including untracked foundation files. Counts below exclude the two non-product surfaces at the end. Each row is a primary decision. An existing type or enum alone does not establish a working page.

| Class | Named routes | Meaning |
| --- | ---: | --- |
| A | 2 | Existing target experience wins. Retain target behavior even when demo links differ. |
| B | 17 | Missing UI ready for local adaptation using target contracts after shared prerequisites. |
| C | 5 | Existing partial capability or content. Extend or consolidate. |
| D | 32 | Refactor flow, data, behavior or unresolved choices before adoption. |
| E | 2 | Unsuitable as presented. Preserve target UX or re-scope. |
| F | 7 | Real operation depends on absent backend contract or receipt. |

The first 22 records overlap the target team's planned rows 01–03. They are evidence for gaps, not approval to replace those designs. The remaining 43 correspond to 04–06. Target references use `lib/features/customer_home/` for discovery and `lib/features/design_request/` for the proposed host, screens and typed contracts. See [09](09_INTEGRATION_ROADMAP.md) for exact proposed file paths.

| Source route | Class | Target destination, gap and decision |
| --- | --- | --- |
| `/nasij/home` | A | CustomerHomeScreen owns discovery. Preserve both scroll CTAs, account sheet and authenticated landing. Only wire new or resumed drafts deliberately. |
| `/nasij/designer` | A | DesignerDetailScreen by designerId. Keep availability, portfolio, review and quote fallbacks. Inject journey callback only in a supported customer scope. |
| `/nasij/welcome` | D | JourneyStep.welcome / float, separate from onboarding WelcomeScreen. Respect selected designer and continue to begin. |
| `/nasij/wear-choice` | D | Fold into pieces0–2 after begin. Avoid asking for the garment twice. Stage before changeGarment. |
| `/nasij/start-options` | D | begin, selectStartingMethod. Use owned capture, occasion, idea and designers only when available. No implied photo selection. |
| `/nasij/piece-carousel` | B | pieces0–2, commit changeGarment once, then style0. In edit mode restore caller and revalidate dependent fields. |
| `/nasij/style-carousel` | D | style0–5, selectStyle. Approve all six IDs, order and art before enabling. Do not assign variant numbers from indices. |
| `/nasij/starting-point` | B | preview, bind draft, edited choice returns here without replaying the next route. |
| `/nasij/studio` | D | studio hosts independent editor calls. Derive actual garment art, keep feel distinct from material, never delegate unrelated fields implicitly. |
| `/nasij/fit` | D | fit0–3, include Oversized. Use selectFit for owned progression or FitFeatureResult via measurements for an edit. |
| `/nasij/size-choice` | D | size opens measurements editor. Explicit deferMeasurements keeps partial progress. Gate unavailable saved data and Shirt guidance. |
| `/nasij/board` | D | board with typed summary. Capture boardEdit, ensure exactly one return and distinguish guided, saved and deferred values. |
| `/nasij/piece-choice` | D | Use owned piece selector in edit mode. changeGarment invalidates construction data. No delegated garment setter, hold unsupported choice. |
| `/nasij/style-choice` | D | Reuse style selector with edit origin. Reconcile Modern vs carousel set and six target keys. |
| `/nasij/preferences` | D | preferences, keep field and preferencesEdit for editors. Separate idea, voice and final note. Open details directly on chosen field. |
| `/nasij/occasion-choice` | D | occasion, updateOccasion. Map first three directly, resolve Special occasion vs party/other. Continue to suggest only from discovery. |
| `/nasij/saved-inspiration` | C | saved, bridge existing InspirationGalleryScreen and known local IDs. Choose reference collection for starts vs selectInspiration for final touches. |
| `/nasij/voice` | E | Only reuse text UX under write or notes. record/listen require permission, capture, playback and VoiceNoteDraft with URI. |
| `/nasij/ready` | D | confirm, bind actual designer and complete summary. Edit from confirm with direct return. Validate readiness before submission. |
| `/nasij/sending` | F | seal, drive from beginSubmission and actual result. Block repeat actions, reconcile timeout, suppress Brief while pending. |
| `/nasij/sent` | F | sent requires acknowledged request ID. Start new through host, retain saved draft and authenticated stack. |
| `/nasij/track` | F | track by authorized request ID. Show real lifecycle and retry, return to existing designer or Home. |
| `/nasij/colors` | B | color → ColorFeatureResult with NamedDesignColor. Studio selection returns to Studio, boardEdit selection to Board. Stage locally until the intended commit. |
| `/nasij/custom-color` | D | Same color editor, approve ARGB values or reference handling. Open has no guaranteed meaning. Distinguish deferred from delegated. |
| `/nasij/fabric` | B | fabric → FabricFeatureResult. Stage feel independently and retain current material. |
| `/nasij/materials` | B | Same fabric editor, return SpecificMaterial with preserved feel to original caller. |
| `/nasij/details` | D | details editor for one DetailField at a time. Return each committed choice to owner, reopen from owner for another. No untyped batch. |
| `/nasij/extras` | D | extras → ExtraFeatureResult for one field. Other needs a separate notes action. Define None scope before clearing. |
| `/nasij/logo` | D | ExtraField.logo, stage option and optional local URI only with approved input. Never claim upload. |
| `/nasij/text` | D | ExtraField.initials, collect and validate real text, preserve placement in ExtraSpecification. |
| `/nasij/place` | D | Pass originating ExtraField explicitly. Fold placement key into that specification. Resolve placement-only delegation vs delegating entire extra. |
| `/nasij/pocket` | B | DetailFeatureResult for DetailField.pocket, use approved LocalOptionKey or delegated. Preferences edit returns directly there. |
| `/nasij/sleeve` | B | DetailFeatureResult for DetailField.sleeve, use approved LocalOptionKey or delegated. Preferences edit returns directly there. |
| `/nasij/collar` | B | DetailFeatureResult for DetailField.collar, use approved LocalOptionKey or delegated. Preferences edit returns directly there. |
| `/nasij/buttons` | B | DetailFeatureResult for DetailField.buttons, use approved LocalOptionKey or delegated. Preferences edit returns directly there. |
| `/nasij/length` | B | DetailFeatureResult for DetailField.length, use approved LocalOptionKey or delegated. Preferences edit returns directly there. |
| `/nasij/backside` | B | DetailFeatureResult for DetailField.backside, use approved LocalOptionKey or delegated. Preferences edit returns directly there. |
| `/nasij/global-size` | B | measurements → MeasurementFeatureResult with globalSize method, typed size, preserved progress. Advance only from normal size flow. |
| `/nasij/saved-fit` | D | Require account-owned SavedMeasurementSet or explicit sample. Stage edits on a copy, return savedProfile snapshot. No implicit persistence. |
| `/nasij/verify` | D | Validate only applicable entered values. Return guided MeasurementFeatureResult. Preserve edit origin and avoid adding another Board. |
| `/nasij/deadline` | D | deadline → DeadlineFeatureResult. Flexible clears stale date. Hold relative presets until cutoff rules exist. |
| `/nasij/date` | D | Within deadline use localized calendar and specificDate with DateTime. Validate future range and timezone policy. |
| `/nasij/budget` | D | budget → BudgetFeatureResult. Resolve quote mode semantics explicitly, never encode as zero by default. |
| `/nasij/amount` | D | Same budget editor. Use integer piasters, localized formatting and range checks. Cancel discards staged changes. |
| `/nasij/note` | D | notes → NotesFeatureResult. Null clears, cancel leaves untouched. Distinguish final note from initial idea and extras. |
| `/nasij/chest` | B | Guided editor, MeasurementField.chest. Advance by catalog order. Stage progress and current field. |
| `/nasij/waist` | B | Guided editor, MeasurementField.waist. Advance by catalog order. Stage progress and current field. |
| `/nasij/shoulder` | B | Guided editor, MeasurementField.shoulder. Advance by catalog order. Stage progress and current field. |
| `/nasij/arm` | D | Guided editor, MeasurementField.arm. Branch by catalog. Block unconfirmed Shirt path. Stage progress and current field. |
| `/nasij/hips` | B | Guided editor, MeasurementField.hips. Dress path only in confirmed catalog. Stage progress and current field. |
| `/nasij/height` | B | Guided editor, MeasurementField.height. Dress path only in confirmed catalog. Stage progress and current field. |
| `/nasij/portfolio` | C | Extend PortfolioQuoteScreen and CustomerPortfolioPiece by stable identity. Preserve local quote dialog and designerId. |
| `/nasij/reviews` | C | Use onReadReviews and CustomerDesignerReview. Existing inline review covers preview. Require data for lists and verification claims. |
| `/nasij/featured` | C | Use existing featuredImage in DesignerDetailScreen. Optional still viewer through typed featured destination, never advertise a 3D capability here. |
| `/nasij/menu` | E | Retain Home account sheet, retry and sign-out. Add only approved supporting links. Reject replacement menu. |
| `/nasij/inbox` | F | supportingNavigation, keep Inbox inactive until authorized thread data exists. Gate Board by active draft. |
| `/nasij/projects` | F | supportingNavigation, distinguish session resume from projects service. Validate owner and status before opening. |
| `/nasij/settings` | D | supportingNavigation, keep AppSettingsController. Separate account preferences from changes to active draft. |
| `/nasij/notifications` | F | supportingNavigation, require scoped feed and destination IDs. Preserve existing placeholder until valid. |
| `/nasij/about-laila` | C | Reuse designer bio and stats in DesignerDetailScreen. Only add aboutDesigner if a separate view is approved. |
| `/nasij/brief-sent` | F | Read-only requestDetails by immutable receipt. FeatureDestinationResult for navigation. Never use editable RequestDetailsFeatureResult for history. |
| `/nasij/look-a` | D | One parameterized portfolio item viewer with designerId and validated piece key. Confirm outerwear vs abaya or dress. |
| `/nasij/look-b` | D | One parameterized portfolio item viewer with designerId and validated piece key. Check flatlay crop and JPEG format. |
| `/nasij/look-c` | D | One parameterized portfolio item viewer with designerId and validated piece key. No approved corresponding target item. |
| `/nasij/look-d` | D | One parameterized portfolio item viewer with designerId and validated piece key. Verify shirt cutout against hero linen. |

## Exclusions and gaps

- E also applies to outer MyHomePage, unknown-route _Placeholder, both demo app roots, example launcher, fetch script, source NNav, parallel brief store and test scaffolds.
- No dedicated source implementation for Float, oversized fit, the full six-style selector, capture/library/camera, reference refinement or match, suggestion results, a real record/listen pair, designer directory selection, or draft save/resume. Text summary and hard-coded look lists address only parts of these needs. Keep existing AllDesignersScreen and the target controller's in-memory save/resume as foundations.
- A route-to-state count cannot prove visual parity with the 84 states in target ownership notes. Validate the 38 scenarios against the retained product flow independently. No external design file was used as a substitute for implementation evidence.
