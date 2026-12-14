# Navigation and conditional logic

## Prototype route graph

```mermaid
flowchart LR
  H[Customer Home] --> L[Designer profile]
  H --> B[Begin]
  L --> W[Welcome]
  W --> B
  B --> P[Pieces]
  B --> R[Reference / occasion / idea]
  P --> S[Style]
  S --> V[Preview]
  V --> U[Studio]
  U --> F[Fit]
  F --> Z[Size]
  Z --> M[Global / saved / guided]
  M --> D[Design Board]
  Z --> D
  D -->|edit| E[Field editor]
  E -->|edit source| D
  D --> Q[Preferences]
  Q --> C[Confirm]
  C --> X[Seal]
  X --> Y[Sent]
  Y --> T[Track]
  B -->|Save| Draft[Draft saved]
  Draft -->|Resume| B
```

## Exact high-value destinations

| Destination | Node |
|---|---|
| Welcome | `1020:2220` |
| Pieces 0/1/2 | `1020:2258`, `1021:1330`, `1021:1334` |
| Style 0–5 | `1020:2298`, `1021:1338`, `1021:1342`, `1021:1346`, `1021:1350`, `1021:1354` |
| Begin / Studio / Board / Preferences / Confirm | `1024:2420`, `1024:2421`, `1024:2424`, `1024:2425`, `1024:2426` |
| Fit / Size / Global / SavedFit | `1024:2422`, `1024:2423`, `1024:2460`, `1024:2461` |
| Colors / CustomColor | `1024:2442`, `1024:2447` |
| Fabric / Materials | `1024:2443`, `1024:2444` |
| Details / extras | `1024:2445`, `1024:2446`, `1024:2451–2456`, `1024:2448–2450`, `1024:2449` |
| Draft / Designers | `1024:2474`, `1024:2475` |
| Sent / Track | `1024:2428`, `1024:2429` |
| Home / Laila | `1039:2984`, `1039:2985` |

Other destination IDs and screen labels are listed in [Figma screen inventory](01_FIGMA_SCREEN_INVENTORY.md).

## Navigation implementation rules

1. Use one draft controller for every path and one canonical `JourneyStepId` catalog. Avoid per-scenario route stacks.
2. Separate `NormalProgression` from `EditField(field, returnTarget)` and `ResumeDraft(draftId)` entry modes. A screen’s destination alone cannot determine which route to return to.
3. The Design Board edit action pushes an editor with an explicit return target; commit pops to the Board after updating just that field. Back/cancel discards only the in-progress editor buffer, not the saved draft.
4. Critical Figma behavior: Board → Color sets `VariableID:1024:2405` true; Colors swatch writes selection and conditionally returns to Board. Normal Studio → Colors has that flag false and returns to Studio. In Flutter represent this with typed `EditReturnTarget`, not a global mutable boolean. Add tests that assert destination and full-draft equality except for edited Color.
5. Final Confirm review should reuse the Board/draft summary and route editing through the same edit-target mechanism, returning to Confirm after commit. Confirm does not duplicate the draft.
6. Changing garment clears/revalidates only dependent style, garment-specific attributes and measurements. Preserve designer, entry provenance, note/occasion and non-dependent values. Ask product/backend to define compatibility matrix.
7. Changing designer updates `designerId` and availability/quote data only. Keep design fields unless catalog or backend explicitly rejects them.
8. Save stores draft and current stable step; Resume loads by current user and restores current step. “Start screen” is a new-draft action; it must not overwrite the resumable draft implicitly.
9. Prevent duplicate submission by guarding `submitting`, disabling repeated taps, assigning stable idempotency key and handling timeout with a status check before retry.
10. On account switch/session expiration, close the old draft scope. Resume after reauth only if authenticated user ID matches `ownerUserId`; otherwise do not expose, merge or submit it.
11. Back follows route history for normal flow; back from an edit returns to its exact origin. A canceled device picker/camera/mic action returns to caller with no state mutation.

## Prototype audit observations and ambiguity

- Color selection conditional routing and state are verified in interaction details. The exact Figma edit-context variable ID is `VariableID:1024:2405`; the variable definition name is not returned by variable-def inspection.
- Home’s Create tab enters Welcome with a large series of variable resets, while Home’s Begin action enters Begin directly. Reset logic is broad in the prototype. App state must create a new draft deliberately and never clear another account’s saved drafts.
- Figma home/profile areas route to projects, inbox, menu, settings, notifications, portfolio, reviews and related screens. Several of these screens are represented in the prototype but are not implemented in current `CustomerHomeScreen`; they are supporting destinations, not 38 separate Studio screens.
- The scenario #38 strip is an aggregate: it lays out alternate screen nodes after the main sequence. Do not treat its list as a serial path.
- Back links and `GO_BACK` appear in several screens; other prototype nodes use explicit navigation. Preserve the semantic return target in product code rather than trusting implicit stack state after a deep link.

## Phase 1 navigation contract

`DesignJourneyController` stores a `JourneyLocation` and stable owned `JourneyStep`, with owned-screen history. `beginFeature` returns a `DesignRequestFeatureRequest` snapshot containing feature, current draft, exact origin, and optional edited field. A host can push its real future page with `Navigator.push<DesignFeatureOutcome>` and pass a typed result to `completeFeature`; `null` is cancellation and can be mapped to `FeatureCancelled`. No empty route is registered.

When opened from Board, Confirm or Preferences with an explicit field, `JourneyEditContext` records the matching edit mode. A successful typed result applies only its field(s), then goes directly to the recorded origin. Cancellation restores the pre-route immutable snapshot and returns to origin. Normal progression records its origin and returns there after a selection. Thus Board -> Color -> Olive -> Board and Studio -> Color -> Sage -> Studio share one feature result but use different contexts. Confirm -> Size -> result returns to Confirm.

The current contract uses one push/one result instead of chains of `Navigator.pop` calls. The host owns visual navigation and decides the next owned step after completion. It must not infer return targets from screen names or use a global boolean. See [integration contracts](11_INTEGRATION_CONTRACTS.md).

Use `goBack()` for owned progression history. Calling it while a feature is open cancels that edit and restores its snapshot. Save stores the stable step and opens Draft; resume restores that saved step. Starting a new request does not replace the saved draft; explicit reset removes both.
