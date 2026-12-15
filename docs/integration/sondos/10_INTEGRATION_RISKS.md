# Integration risks and release decisions

**Recommendation** — After approval, begin with a session scope and a tested typed editor handoff. Keep production submission, tracking and support destinations disabled until contracts are available. No implementation or package changes form part of this audit.

## Prioritized risks

Severity reflects the impact of adopting the source behavior unchanged. Evidence references use the exact file bases in [00](00_TARGET_ARCHITECTURE.md) and [01](01_SOURCE_ARCHITECTURE.md).

| Severity | Evidence and failure mode | Required mitigation and release check |
| --- | --- | --- |
| Critical | Source NasijBrief.I retains measurements, notes and budget globally. A new user could inherit private content. Target customerSavedInspirationNotifier is also global for local favorites. | Customer-scoped controller and editor buffers only. Reconcile favorites ownership separately. Exercise sign-out, expiry, replacement, role changes and stale callbacks with users A and B. Verify no retained customer data in UI, preferences or logs. |
| Critical | NNav.restart clears all routes. backTo can discard intervening screens when its target is absent. Source header pushes Board even on Board. | Reject global routing and reset helpers. Retain the authenticated root, typed origin and one result. Verify Back never reveals the counter, placeholder, signed-out draft or duplicate Board. |
| Critical | Sending uses a timer, Sent has no receipt, Track is static and BriefSent reads the mutable draft. A covered timer can replace the wrong top route. | No timer-driven success, no Send without an approved service. Require validated request ID, owner, idempotency and status reconciliation. Read receipt from immutable data. |
| High | Controller is present but unwired. A short-lived page owner would lose saved drafts when leaving the journey. | Scope above individual host routes in the customer session. Verify save → exit → resume, explicit new vs reset and disposal on account loss. |
| High | AuthSessionStore checks expiry on read. DesignJourneyController clears on user ID change. A same-ID role change or late result needs additional attention. | Verify current session, role, active editor and generation before applying. Check lifecycle resume and expiration while an editor is visible. Clear or close unauthorized scope through existing auth flow. |
| High | Profile Home uses popUntil(isFirst), while dashboard retains OnboardingFlow beneath it. Both start controls call _startDesign without checking the availability badge. | Exercise full app stack, both start actions and every designer entry. Return to the one customer dashboard. Define at-capacity policy and preserve quote fallback without granting automatic access to requests. |
| High | Source tabs use pushReplacementNamed, including Studio switching to tools. Preferences detail options return to Details. Note actually pops one page. | Keep tabs local, capture origin and use explicit field. Test Board → color, Preferences → pocket, Confirm → fit, and Extras → note. Verify full draft and history before and after cancel. |
| High | completeFeature primarily validates feature kind. A wrong detail or extra within that kind can change another field. MeasurementFeatureResult replaces several fields. | Validate field and destination equality at the boundary. Preserve unrelated snapshot values on commit. Test wrong-field, duplicate, null and late returns. |
| High | Every measurement starts populated and each ruler says six. Arm assumes all non-dresses use four. Verify and SavedFit expose all six. | No invented profile. Derive count from catalog and confirm Shirt, units, bounds, precision and partial-submission rules before enabling unsupported paths. |
| High | Free strings for Open, None, delegation, extras and money can be confused with valid choices. Date only offers January 2027 samples. | Approve ID and meaning crosswalk, ranges and timezone rules. Validate exact EGP minor units, clearing, deferral and placement ownership. Use [04](04_ARCHITECTURE_COMPATIBILITY.md). |
| High | Source duplicates Home/Profile and bypasses target account menu, search, quote and bottom-nav behavior. Additional source screens overlap target-owned rows. | Keep authoritative surfaces. Approval for changed actions must cover Home, all designer entry paths and placeholder tests. Stage independently using [09](09_INTEGRATION_ROADMAP.md). |
| High | Mixed project roots, missing source history, stale nested test, and a dirty target create integration and provenance risks. | Treat nested files as review evidence only. Preserve all original changes. Confirm reviewed asset provenance and baseline test results in a later authorized phase. |
| Medium | No localized strings, fixed physical layout and fixed 393 scenes can clip or invert controls. | EN/AR semantics, 320–430 widths, scaled text, safe areas, reduced motion and dark contrast. Keep artwork and measurement anatomy unmirrored. |
| Medium | No shared image hashes, likely alternate exports, mislabeled JPEGs, source Inter declaration commented out, differing SVG lock versions. | Reuse approved target assets, verify crops, SVG renders and bundle resolution. No wholesale source directory or lockfile replacement. |
| Medium | aboutLaila and briefSent have no incoming source UI links. Menu, Inbox, Projects, Settings and Notifications are shortcut lists. | Require an approved entry and exit for each real destination, valid owner and real content where promised. Keep unsupported items inactive. |

## Decisions needed before the relevant implementation slice

1. **Product and design** — Confirm six styles, Oversized art, custom color behavior, fit/garment compatibility, explicit None, at-capacity designers and which customer actions should launch the journey.
2. **Backend and product** — Approve measurement requirements and validation, saved profile ownership, quote and deadline policy, payload, request identity, retry/reconciliation and status lifecycle. No production endpoints can be inferred from these projects.
3. **Device and data handling** — Agree on permissions, cancellation, access, retention and transport before enabling photos, recordings, cross-device drafts or real personal attachments.
4. **QA and release** — Compare enabled and fallback routes, repeat all applicable [scenario tests](08_TESTING_STRATEGY.md), confirm approved image crops and preserve the existing auth, role, profile and navigation suites.

## Audit verification scope

The comparison uses full-path Git status with optional locks disabled, branch and HEAD, plus a SHA-256 aggregate over sorted relative paths, per-file SHA-256 and UTC last-write ticks. Target scope comprises tracked and non-ignored untracked files, excluding the new report directory. Source scope includes all files under the outer root, including hidden files and build output. The source has no Git metadata. No Flutter tooling, asset downloader, generator, test or network request was used.

| Baseline | Value |
| --- | --- |
| Target branch and HEAD | sallam · `4b54c7b75466342bf9d07acd72c853cd6f82ec17` |
| Git changes | 11 modified, 165 untracked, no staged changes |
| Original target files and digest | `500 F78BBF9E4535C809673DAAEBC4CA57278BBB6CA900A65BC86728FEF6F45F64B5` |
| Source files and digest | `448 10E2C83F017BDB61046B0013EA3239158336EE180920629EF6B259030CF8770C` |

The only expected status delta is eleven untracked reports under docs/integration/sondos/. Compare the final report set against all 65 NR paths, 44 source asset paths and 48 target test files. This inspection establishes static implementation and routing evidence only. Runtime, compilation, rendered parity and backend behavior remain unverified.
