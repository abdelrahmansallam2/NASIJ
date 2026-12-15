# Figma screen inventory

## File and access

- File key: `Z4wr2no7s7Vum04j8edY7S`
- Requested page: `1034:2246` — **NASIJ — Visual Journeys**
- Inspection date: 2026-12-13; read-only Figma MCP session.
- Primary screenshot size: screen frames are generally 393 × 852 canvas units. Figma MCP screenshot renders confirmed 393 × 852 original dimensions.
- Supplied prototype entry IDs verified as interaction roots/screens: `1039:2985` resolves to “Laila”; `1039:2984` resolves to “Home”. The MCP overview returns each root’s interactions but does not expose an explicit Figma flow-start marker, so the IDs/names are verified while the start-marker designation itself is not independently machine-confirmed.
- Figma page metadata names the 38 route frames `01 · Quick path · size later` through `38 · Detailed request`. The interaction overview returned **637/637 prototype interactions**.

## Screen/state count reconciliation (verified for Phase 1)

The live prototype contains **637 interactions** and **84 unique navigation destinations**: 81 direct destinations and three that appear only behind conditional actions. The conditional-only destinations are Preview (`1021:1358`), Match (`1024:2435`) and Suggest (`1024:2437`). These are destination nodes, while Figma's visual scenario strips also repeat selected states of shared screens; neither count implies one Flutter widget per node. The three conditional-only branches are now independently verified, so the earlier Phase 0 note that treated 81 as the total is superseded.

The current owner split covers 41 visual screens/states in Main Screens rows 01–03; the second developer owns 43 in rows 04–06. See [team ownership](10_TEAM_OWNERSHIP.md).

## Prototype screens and reusable states

Node IDs below are prototype destination nodes confirmed from the live interaction graph. Visual state names often share one Flutter screen with a different selected value; implement once and bind draft state.

| Group | Prototype node(s) | State/screen labels |
|---|---|---|
| Entry and browse | `1020:2220`, `1020:2258`, `1021:1330`, `1021:1334`, `1020:2298`, `1021:1338`, `1021:1342`, `1021:1346`, `1021:1350`, `1021:1354` | Welcome; Pieces 0/1/2; Style 0–5; float/animated garment state `1021:1326`. |
| Journey choices | `1024:2420`, `1024:2430–2439` (non-contiguous), `1024:2474–2475` | Begin; Capture; Library; Camera; Saved; Reference; Occasion; Suggest; Idea; Write; Record; Listen; Designers; Draft. |
| Studio customization | `1024:2421`, `1024:2442–2447`, `1024:2443–2446`, `1024:2448–2450`, `1024:2451–2456` | Studio; Colors/CustomColor; Fabric/Materials; Details; Extras; Logo/Text; Place; Pocket, Sleeve, Collar, Buttons, Length, Backside. |
| Fit and sizing | `1024:2422–2423`, `1024:2457–2468` | Fit0–Fit3 (Fitted, Regular baseline, Relaxed, Oversized); Size; Global; SavedFit; Chest, Waist, Shoulder, Arm, Hips, Height; Verify. |
| Board and final preferences | `1024:2424–2429`, `1024:2469–2473` | Board; Preferences; Confirm; Seal; Sent; Track; Deadline; Date; Budget; Amount; Note. |
| Customer/designer destinations | `1039:2984–2999` plus `1039:2985` profile | Home; Laila; Featured; Portfolio; Reviews; Look A–D; Menu; Inbox; Projects; Settings; Notifications; About Laila; Brief sent. |

The ranges above are shorthand for named IDs from metadata, not a claim that every integer is present. The detailed exact target list is in the metadata-derived table in [the navigation map](04_NAVIGATION_MAP.md).

## Scenarios and route shape

The actual sequence labels, per-row visual states and node IDs are transcribed in [All 38 scenarios](02_ALL_38_SCENARIOS.md). Most rows share `Home → Laila → Welcome → Begin` then branch, and converge on `Board → Preferences → Confirm → Seal → Sent`. The named route state counts vary by detour. `Detailed request` is an aggregate demonstration, not a 120-screen implementation requirement.

## Screenshot findings

Screenshots were requested through Figma MCP for Home, Laila, Begin, Studio, Colors, Board, Fit, Size, Global, SavedFit, Capture, Occasion, Idea, Designers, Draft and Confirm. Observed UI includes:

- Studio: garment hero, category tabs for Colors/Fabric/Details/Extras, three summary rows, “Let my designer decide”, and “Choose your fit”.
- Colors: Olive, Sand, Rose, Midnight, Ivory and Sage swatches; More colors; surprise Sage; done. More colors opens CustomColor.
- Fit: Fitted, Regular, Relaxed, Oversized; the example starts at Regular; “Let Laila decide” is separate.
- Size: Saved measurements, Global size, Guide me step by step, and “Add later · go to my brief”. Global size visibly offers XS, S, M, L, XL, XXL.
- SavedFit: centimeter units and prototype values Chest 88, Waist 70, Shoulder 39, Sleeve 58, Hips 96, Height 168. This is sample design content, not a production data contract.
- Board: editable summary rows; example displays Piece Blazer, Style Classic, Color Open, Fabric Open, Extra None, Fit Regular, Size Later.
- Preferences: Deadline Flexible, Budget · EGP Open, Note None, Inspiration None, Occasion Any, and detail rows. Confirm repeats core values and offers “Review my brief” and “Send design request”.
- Capture/idea paths explicitly offer library/camera/saved inspiration, written note/voice/photo respectively. Device permissions and real capture are not implied by the prototype screenshot.

## Cross-view inconsistencies to resolve

- Scenario 04 (blazer) shows Chest → Waist → Shoulder → Arm → Verify, while the shared guided Chest prototype frame `1024:2462` visibly says “MEASUREMENT 1 / 6”. Scenario 05 (dress) is the six-field route. This is a Figma route/state-label inconsistency unless the prototype changes the count conditionally; inspect the actual variable-driven state before implementation. Do not hardcode the six count for blazer or infer that the route is wrong.
- The Size screen offers both saved profile and guide-me-step-by-step, while a quick path selects “Later”; incomplete saved/guided results require explicit state semantics, not a numeric placeholder.
- Scenario-row visual states are instances/copies with repeated screen titles; the 84 figure appears to count states, not independent Flutter screens. Current live navigation destinations are 81 unique nodes and interaction count is 637.

## Prototype variables and conditions verified

Interaction details on Colors (`1024:2442`) and Board (`1024:2424`) confirm a boolean edit-context variable `VariableID:1024:2405`:

1. Board row actions set this boolean `true` before opening a Studio/Color/Fit/Size route where shown.
2. Selecting a swatch writes the selected name and color variables, then checks that boolean.
3. If true, swatch selection clears it and navigates directly back to Board. If false, it navigates back to Studio.
4. The Colors “Done with details” action follows the same conditional route.
5. The prototype uses `SET_VARIABLE`, `NAVIGATE_TO`, `GO_BACK`, `ON_CLICK`, `ON_DRAG`, and a delayed Welcome transition. Detail rows may include repeated bulk `SET_VARIABLE` resets before opening Begin; do not reproduce by wiping draft fields during unrelated edits.

The user-provided names “Visual Journeys”, “Main screens”, “Assets and components”, and page groupings should be retained as Figma landmarks; metadata reports pages `00 / Components & foundations`, `06 / NASIJ Wireframes 2026 — v4`, Page 8, Page 9, `Customer / Home · Atelier`, and `NASIJ — Visual Journeys`. The last is the requested page. Asset export and exact ownership mapping continue in [asset inventory](05_ASSET_INVENTORY.md).

### Owned Main Screens rows

| Row | Owned visual states (41 total) | Shared implementation expectation |
|---|---|---|
| 01 — Main flow (16) | Home, Laila, Welcome, Begin, Pieces 0, Style 0, Preview, Studio, Fit1, Size, Board, Preferences, Confirm, Seal, Sent, Track | Main route states and reusable flow screens. |
| 02 — Swipe & fit states (11) | Float, Pieces 1, Pieces 2, Style 1–5, Fit0, Fit2, Fit3 | Selected/swiped states of Piece, Style, Fit, and shared animated Welcome/Float presentation. |
| 03 — Inspiration & inputs (14) | Capture, Library, Camera, Saved, Reference, Match, Occasion, Suggest, Idea, Write, Record, Listen, Designers, Draft | Feature-specific screens where needed, sharing draft/session contracts. |

The other developer's 43 states are the Figma Main Screens rows 04 Customization, 05 Measurements & Review, and 06 Designer & Navigation. Their project is not available in this repository at Phase 1; see integration contracts for expected boundaries.
