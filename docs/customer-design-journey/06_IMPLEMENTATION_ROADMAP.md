# Implementation roadmap

Sequence is dependency-aware and preserves existing auth, Customer Home and designer profile architecture. Phase 0 is complete. This repository owns Main Screens rows 01-03 (41 visual states); rows 04-06 (43 states) belong to the second developer. Do not bundle visual states as separate pages.

| Phase | Scope and acceptance criteria | Extend / proposed additions | Assets / dependencies | Tests and Figma references |
|---|---|---|---|---|
| 0 — Audit and planning | This package documents repository, 38 scenario paths, live prototype interactions, model/navigation, assets, backend decisions and test plan. No app implementation. | `docs/customer-design-journey/00–09` | Figma read access; existing references | `flutter analyze`, 409-test baseline, `git diff --check`; page `1034:2246`. |
| 1 — Designer Profile and destinations | Finish/refine the already locally modified profile and portfolio destinations; open design with selected `designerId`; preserve Home scroll; localized EN/AR, RTL and reduced-motion. | Extend existing `customer_home` screens/data/widgets, `CustomerBottomNav`, profile tests; add missing profile child destinations only if needed by approved scope. | Existing `assets/images/customer/designer/`; existing tests/references. | Profile navigation/section/RTL/reduced-motion tests; Home/profile nodes `1039:2984–2998`. |
| 2 — Draft state and journey navigation | Create typed `DesignRequestDraft`, explicit status choices, focused controller, entry/edit/resume route context and guarded account scope. Mutations preserve unrelated fields; static local interactions. | New `features/design_request/models`, `controllers`, `navigation`, `data` files; inject through app/profile. | Current ChangeNotifier/constructor-injection patterns. | Model/controller unit tests incl field state distinctions, account swap and stale async response; Figma `1024:2420`, `2424`, `2474`. |
| 3 — Welcome, Begin, Pieces, Styles, Preview | Implement shared browse progression and entry branches; garment/style/preview state; changing piece invalidation rules. | New screen/widget files under `features/design_request/screens` and `widgets`; reuse customer images only after exact mapping. | Hero garment cutouts, logo/frame artwork. | Widget transition/state tests, back stack, narrow width; `1020:2220`, `1020:2258`, `1021:1330/1334`, `1020:2298`, `1024:2420`. |
| 4 — Customization Studio | Shared Studio shell and tabs, Color/CustomColor, Fabric/Materials, Details subchoices, Extras/Logo/Text/Place, delegation and choice-state UI. | Feature-specific screens and reusable selection swatch/cards; local catalog data. | Exact garment, swatch, fabric, details and embellishment images from asset inventory. | Parameterized selection/unspecified/delegated/back tests; color edit origin routing; nodes `1024:2421`, `2442–2456`. |
| 5 — Fit and Measurements | Fit options and designer choice; global size, saved profile, guided measurements/review, incomplete/defer/edit flows; garment requirement map. | Measurement models/validation/catalog, screen-specific stepper/illustrations. | Fit photos, tape measure, guided illustration assets. | Test per-garment required set, field units/ranges TBD, incomplete/defer/resume and changed garment; nodes `1024:2422–2423`, `2457–2468`. |
| 6 — Design Board and Final Preferences | Summary/edit rows, correct-origin edit return, deadline/date, EGP budget, notes, occasion/inspiration and detail recap. | Board/preferences widgets and EditReturnTarget handlers. | Board material/garment images, date/summary icons. | Critical Board color edit, each field independently preserved, date/budget/note local state; nodes `1024:2424–2425`, `2469–2473`. |
| 7 — Confirmation, Submission and Tracking | Confirm/review, local mock “sent” result and tracking screen state; wire API only after contract approval; idempotent submission lifecycle. | Submission interface, mock service, confirmation/sent/tracking screens. | Success/tracking artwork if exact Figma asset used. | Duplicate tap, retry and status tests; never assert fake backend request; nodes `1024:2426–2429`, `1039:2999`. |
| 8 — Photo, Camera, Voice and Occasion | Local gallery/photo selection, permission-aware camera and microphone hooks, saved inspirations, occasion chooser/suggestion, written/voice idea. | Injected device capability adapters and mock providers; dedicated screens/permissions rationale. | Six occasion photos, reference collage, sketch, voice icons. | No-permission/cancel/retry/manual fallback tests; `1024:2430–2441`. |
| 9 — Draft saving, resuming and editing | Draft ownership, persistence codec/versioning, latest-step restoration, start-new behavior, edit from Board/Confirm, account isolation. | Repository interface and storage adapter chosen after product/privacy decisions. | Draft/thumbnail rules need consent and retention. | App restart, corrupt schema, user switch, expired session, no cross-account leak; `1024:2474`, `1039:2995–2996`. |
| 10 — Supporting destinations and integration | Wire Home View All/profile/portfolio/designers and project/inbox/settings/notifications destinations to their actual supporting screens; define real API seams. | Extend existing `customer_home`; add only agreed destination models/services. | Existing Home assets and relevant Figma screens. | Destination/back/scroll retention, role guard, mocked errors; nodes `1039:2984–2998`. |
| 11 — 38 scenario regression and visual QA | Exercise all scenarios as test data over shared screens; compare screenshots at approved dimensions, EN/AR, RTL, small size and reduced motion. | Test helpers/scenario definitions/goldens; only add after approved implementation exists. | Approved local exports for selected canonical screens, exact assets. | Full 38 route/branch suite, screenshot checks, `flutter analyze`, `flutter test --reporter expanded`, `git diff --check`. All scenario frames under `1034:2540–6685`. |

### Dependency order

```mermaid
flowchart TD
 A[1 Designer entry] --> B[2 Draft + navigation]
 B --> C[3 Piece/style/preview]
 C --> D[4 Studio]
 D --> E[5 Fit/measurements]
 E --> F[6 Board/preferences]
 F --> G[7 Confirm/submit/track]
 B --> H[8 photo/voice/occasion]
 B --> I[9 save/resume]
 A --> J[10 supporting destinations]
 G --> K[11 full regression + visual QA]
 H --> K
 I --> K
 J --> K
```

Phase 1 work in this repository is shared foundation only: typed draft, session-scoped ChangeNotifier, navigation/edit result contracts, static catalogs, and unit tests. It deliberately does not implement visual screens. Existing Customer Home/profile dirty worktree changes belong to preceding work and must be preserved. The next implementation phase can start with owned row 01-03 UI using this foundation; integration of rows 04-06 waits until the other project is delivered and reviewed.
