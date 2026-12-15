# Phase 2 — Customer Home and Laila designer profile visual refinement

Date: 2026-12-14. Branch: `sallam`. Scope: Figma rows 01–03 only (Customer Home,
designer profile). No other developer's screens were touched, no branch, commit,
stage or push operation was made.

## References

| Screen | Local export | Size | Node |
|---|---|---|---|
| Customer Home | `references/figma/mobile-frames/Home.png` | 393 × 852 (1x logical) | `1039:2984` |
| Laila profile | `references/figma/mobile-frames/Laila.png` | 393 × 852 (1x logical) | `1039:2985` |
| Full home scroll | `references/figma/mobile-frames/Customer Home  Full scroll  Editing map.png` | used to verify the lower sections | page `1034:2246` |

Both exports are 1x logical pixels, so no scaling was applied when comparing
them with Flutter logical pixels. Figma MCP was not available in this session;
the PNG exports and the existing docs were used instead. This is the only
reference-access limitation for this phase.

## Customer Home changes

- Header rebuilt to the reference chrome: bare 24 px menu on the leading edge,
  centred wordmark, notification bell with an unread dot and a settings gear on
  the trailing edge. The menu keeps opening the existing account sheet, so
  account details, retry and sign out are unchanged. Header height 56 → 64.
- Hero block left-aligned (was centred): eyebrow, 34 px green headline at 1.06
  line height and 14 px support line. Title colour is the NASIJ green.
- 360° affordance changed from a 44 px circle to the reference bordered pill
  with a cube icon and the existing `customerHomeHero360` label.
- Pagination dots use a visible warm-grey idle colour instead of the hairline
  border colour.
- Continue-project card changed from a bordered white card with a green arrow
  disc to the reference sage card (`#E7EDE2`), radius 24, plain arrow, and a
  larger 14 px green eyebrow.
- Designer cards rebuilt to the reference: 168 px cover image, green name,
  `4.9 · 128 reviews` metadata, a plain "Portfolio & quote" text action and a
  sage "View profile →" pill. Rail height 302 → 316.
- Editorial cards follow the reference composition: rounded image with the
  title, credit and arrow below it, instead of a gradient-scrim overlay.
  Rail height 238 → 258.
- "From idea to final stitch" tiles lost the soft square behind the artwork.
- Closing call to action lost the green gradient panel: the green heading and
  the shared primary button remain, as in the full-scroll reference.
- Section headings use a 23 px bold green Inter style (the reference home
  headings are a bold grotesque, not the serif used on the profile).

## Laila designer profile changes

- Header menu lost its white circle, matching the home chrome; notifications
  and settings are unchanged.
- Gutter 20 → 24, cover alignment centred, avatar 84 → 92 px.
- Designer name, featured-piece title, "Design language", "Portfolio" and
  "Client love" headings now use the editorial serif (`Cormorant Garamond`)
  in NASIJ green, as in the reference export.
- Design-language chips are 34 px tall with a hairline border.
- Fixed CTA 52 → 56 px tall (radius 26) with the same touch target.
- Designer data still comes from `customerDesigners()`; no Laila data was
  hardcoded in a shared widget. Omar and Nour keep their own profile, cover,
  portfolio and availability state.

## Reused components (no duplicates added)

`CustomerBottomNav`, `NasijPageRoute`, `NasijMotion`, `NasijScrollReveal`,
`NasijPressable`/`NasijPressScale`, `NasijImage`, `NasijHeaderLogo`,
`NasijTextStyles`, `customerDesigners()` and the existing bottom-nav keys.
No dependency was added.

## Assets

No new runtime asset was added. Everything is the existing bundled artwork:
`hero_trousers.png`, `category_jackets.png`, `hero_linen.png`,
`laila_portrait.png`, `designer/cover.png`, `designer/avatar.png`,
`designer/featured_blazer.png`, `designer/portfolio_*.png`,
`designer/review_avatar.png`, `designer/atelier_art.png`, `step_*.png`,
`category_*.png`, `editorial_olive_fixed.png` and the five nav glyphs.
No image is mirrored, substituted or replaced by Material icons.

## Localization

Only the designer specialty strings changed separator: `Contemporary / Custom
wear` → `Contemporary · Custom wear` (and the Omar/Nour equivalents, in both
EN and AR) to match the reference. `flutter gen-l10n` was run afterwards.

## Navigation and interaction

- Home → designer card "View profile" → profile → back returns to Home with the
  scroll offset preserved (covered by a new test).
- Menu → account sheet → sign out unchanged.
- Start your design / Find your designer still scroll to the designers section.
- View all on every rail still opens the existing destination screens.
- Notifications and settings on both headers show the existing "coming soon"
  message; they do not create fake screens.
- Future destinations keep their existing typed integration contracts
  (`onStartDesign`, `onPreview3d`, `onReadReviews`, `onCreate`, `onProjects`,
  `onInbox` are still nullable integration points).

## Visual QA

The real Flutter widget tree is rendered by
`tool/visual_qa/phase02_capture_test.dart` at 393 × 852 and 3x pixel ratio with
Inter, Cormorant Garamond and the Material Icons font loaded, then captures are
written to `references/comparisons/customer-design-journey/phase-02/`.

Run it with:

```
flutter test tool/visual_qa/phase02_capture_test.dart
```

Evidence per screen: `reference.png`, `after.png` (top viewport),
`top.png`, `middle.png`, `bottom.png` and `comparison.png` (reference left,
Flutter right).

Result: on Home the header, hero composition, 360° pill, CTA, continue card,
section headings and bottom navigation now line up with the reference; lower
sections match the full-scroll export. On the profile, identity, metadata,
stats, featured card and headings match the export after accounting for the
safe-area offset described below.

`before.png` is not included: the first captures were overwritten by later
capture runs before they were archived. The delivered state is verified against
the reference exports directly.

## Remaining discrepancies

1. The Home reference shows four equal pagination dots; only three hero garment
   cut-outs exist locally, so the screen keeps three dots and the existing
   width-animated pagination. A fourth exact garment asset is required.
2. The continue-project thumbnail in the reference is an editorial photo of a
   model; the bundled artwork is the linen-shirt cut-out. The reference photo
   does not exist in the repository, so the available asset is used.
3. The reference home designer portrait and editorial photos differ from the
   bundled portraits for the same reason.
4. The profile export draws its header over the status bar (cover starts at
   y = 57). The app respects `SafeArea`, so the cover starts about 50 px lower
   and the first viewport shows less content. This is intentional.
5. The profile reference uses a heavier display serif for the designer name;
   the bundled variable Cormorant Garamond is lighter. No other serif font is
   bundled and adding one was out of scope.
6. The reference frame excludes the fixed nav shadow details; the existing
   shared nav component (height 49, margin 10) was kept unchanged because its
   metrics are already covered by regression tests.

## Verification

| Check | Result |
|---|---|
| `dart format` on changed Dart files | clean |
| `flutter gen-l10n` | run after the specialty strings changed |
| `flutter analyze` | no issues found |
| `flutter test --reporter expanded` | 432 tests passed (429 baseline + 3 new) |
| `flutter build windows --debug` | built `build/windows/x64/runner/Debug/nasij.exe` |
| `git diff --check` | no whitespace errors |

The Windows binary was built but not launched, so the desktop window itself was
not inspected. The UI evidence comes from the widget-level renders above at
393, 360 and 320 px in English and Arabic.
