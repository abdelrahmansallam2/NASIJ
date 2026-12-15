# Phase 2.1 — Final visual polish, missing assets and runtime verification

Date: 2026-12-14. Branch: `sallam`. Scope: the four remaining Phase 2 items —
hero garments, Continue Project artwork, the Laila status bar and the Laila
typography — plus real Windows runtime verification and mobile viewport checks.
No redesign, no branch change, nothing staged, committed or pushed.

References: `references/figma/mobile-frames/Home.png` (393 × 852),
`references/figma/mobile-frames/Laila.png` (393 × 852), the full-scroll home
export and `View Designer Profile  Reference Match.png` (393 × 1352). Figma MCP
was not available in this session, so the original image fills were matched
against the local exports and the local original artwork.

## 1. Fourth hero garment — found locally

The repository already contained the original Figma garment cut-outs under
`references/assets/icons/Customer Icons/`; they had simply never been added to
the runtime assets. They are the artwork that matches the reference:

| Page | Runtime asset | Source | Size |
|---|---|---|---|
| 1 | `hero_trousers.png` | `Beige Pleated Wide-Leg Trousers-1.png` | 533 × 800 |
| 2 | `hero_blazer.png` (new) | `Olive Green Tailored Blazer Cutout-4.png` | 755 × 800 |
| 3 | `hero_linen.png` | `Cream Relaxed Linen Button-Down Shirt-2.png` | 731 × 800 |
| 4 | `hero_abaya.png` (new) | `Ivory and Olive Layered Abaya Robe-5.png` | 533 × 800 |

- The blazer replaces `category_jackets.png` on page 2. The reference centres
  the tailored blazer with the trousers on the left and the linen shirt on the
  right; that fixes the first three pages. `category_jackets.png` stays in the
  category rail, where it belongs.
- The fourth page uses the remaining original cut-out, the layered abaya robe.
  The export only shows the centred page, so the identity of the hidden fourth
  page is an inference; it is the only unused original garment of the same set,
  and no substitute or mirrored image is used.
- Transparency, proportions and resolution are untouched: each file is a
  straight resize to 800 px height with `magick -strip`.
- `itemCount` already derives from `_heroGarments`, so pagination, swipe and the
  entrance animation follow the four children automatically.

## 2. Continue Project model photograph — unavailable

The reference thumbnail is a street photograph of a model in a sage shirt. It
does not exist anywhere in the repository:

- The only related original is `references/assets/icons/Smiling young man in
  sage green (1) 1.png` (162 × 358). It is byte-identical to
  `assets/images/customer/omar_portrait.png`, the designer portrait already used
  for Omar, and it is a white-background studio shot, not the reference photo.
  Reusing it would present a designer portrait as the customer's project, so it
  was not used.
- No other local image matches the crop, setting or pose.

The card keeps the original linen-shirt cut-out, which matches the card text
("Olive linen shirt"), and now crops it with `BoxFit.cover`, a rounded clip and
a placeholder colour. The exact photograph is still required from Figma; it is
listed in the asset inventory as a missing export.

## 3. Laila status bar and safe area

**The issue.** The export is a 393 × 852 frame with no real status inset: the
status icons sit at y ≈ 9–20, the compact header row at y ≈ 30–57 and the cover
starts at y = 57. The app used `SafeArea` plus a 56 px header and a 131 px
cover, so the cover started at `inset + 56` and the first viewport carried less
content.

**Why removing `SafeArea` is wrong.** On a device the status inset is 24–59 px.
Drawing the 44 px header row from y = 0 puts the wordmark under the clock and
the menu under the system icons. The export simply omits the inset.

**Implementation.**

- Both customer screens wrap their `Scaffold` in
  `AnnotatedRegion<SystemUiOverlayStyle>` with a transparent status bar, dark
  system icons and a transparent system navigation bar. The real OS icons stay
  visible; no fake status bar is drawn.
- The profile no longer uses a top `SafeArea`. The header container is the
  edge-to-edge element: it starts at y = 0, is `inset + 44` tall, paints the
  ivory background behind the status bar and pads its own row by the inset.
- The scroll view is padded by the status inset only, then a 44 px `SizedBox`
  holds the header's space, so there is no duplicated top padding.
- The cover height is `width / 3.4` (116 px at 393) instead of `width / 3`
  (131 px), matching the export's 115 px cover.
- The header row is 44 px instead of 56 px. Touch targets stay 40 px.
- Bottom handling is unchanged (`SafeArea(top: false)` around the fixed CTA and
  navigation), RTL is unchanged, and Customer Home keeps its existing `SafeArea`
  body — only its system overlay style was added.

**Result.** The cover now starts at `status inset + 44` instead of
`status inset + 56`, and the cover is 15 px shorter — 27 px of the previous gap
is recovered. The remaining difference against the Figma frame is the real
status inset, which the design frame does not include. Tests cover insets of 0,
24, 44 and 59 px and confirm the header covers the inset, the content starts
below it and nothing is clipped.

## 4. Typography — corrected to the reference family

The Phase 2 assumption was wrong. At 3× the export shows that **"Laila Ahmed",
"Design language", "Portfolio" and "Client love" are a bold grotesque without
serifs**, not the editorial serif. The letterforms (double-storey `a`, straight
`l`, open `g`, flat terminals) match the Inter used on Customer Home. The serif
is used only for expressive display copy: the featured piece title ("Tailored
Blazer") and the atelier banner headline.

No other font file exists locally and Figma MCP was unavailable, so the bundled
variable Inter is the exact available match for the export's grotesque:

| Element | Phase 2 | Phase 2.1 |
|---|---|---|
| Designer name | Cormorant Garamond 38 | Inter w600, 24 px (export ≈ 137 px wide) |
| Design language | Cormorant Garamond 25 | Inter w600, 15 px |
| Portfolio, Client love | Cormorant Garamond 25 | Inter w600, 15 px |
| Featured title | Cormorant Garamond 28 | Cormorant Garamond w600, 26 px, two lines |
| Atelier headline | Cormorant Garamond | unchanged |
| Specialty line | 12.5 | 11.5 |

Sizes were calibrated by measuring the rendered text bounding boxes against the
export at the same 1× scale, not by eye. The featured title now wraps onto two
lines like the export, is not hardcoded for Laila, and still comes from
`customerDesigners()` for Omar and Nour. Home typography is untouched.

## 5. Windows runtime verification

| Step | Result |
|---|---|
| `flutter devices` | Windows desktop and Edge detected; no Android device attached initially. |
| `flutter build windows --debug` | Built `build/windows/x64/runner/Debug/nasij.exe`. |
| Real app launch (`flutter run -d windows`, `lib/main.dart`) | Application window opened, synced and stayed running with no exception output; quit cleanly with `q`. |
| Real engine render of Home and Laila (`tool/visual_qa/phase21_runtime_main.dart`) | Mounted the real screens on the Windows engine in a 393 × 852 frame, captured `runtime/windows_home.png` and `runtime/windows_laila.png` at 2× (786 × 1704), then exited with `RUNTIME_CAPTURE_OK`. |
| Runtime checks | Images decoded (all garments, portraits, cover, featured blazer), fonts rendered, no layout exceptions, no missing-asset errors, no overflow. |

The runtime harness is a QA entry point under `tool/`, not a shipping route. It
uses the real screens, real assets and real fonts; it supplies a fake signed-in
session only because the customer area requires one. The shipping app itself was
also launched and verified to boot.

## 6. Mobile verification

- `flutter emulators` lists `Pixel_7a`; it was launched and detected as
  `emulator-5554` (Android 16 / API 36).
- The debug APK built, but installation failed with
  `INSTALL_FAILED_INSUFFICIENT_STORAGE` (`/data` is 93 % full, 427 MB free).
  Freeing space would mean clearing the user's emulator data, so it was not
  done and the emulator was shut down again.
- Therefore **mobile verification is simulated viewport verification**, not a
  physical-device result. The real widget tree was rendered at 320, 360, 375,
  393, 412 and 430 px with a 44 px top inset:
  `references/comparisons/customer-design-journey/phase-02.1/viewports/`.

## 7. Visual evidence

```
references/comparisons/customer-design-journey/phase-02.1/
  home/
    reference.png   original Home export
    before.png      Phase 2 state, captured before any 2.1 edit
    after.png       final top viewport (393 × 852 @ 3x)
    comparison.png  reference | after
    top.png, middle.png, bottom.png
  laila_profile/
    (same six files)
  runtime/
    windows_home.png, windows_laila.png   real Windows engine, 393 × 852 @ 2x
  viewports/
    home_320/360/375/412/430.png, laila_320/360/375/412/430.png
```

The before and after images come from the same harness, viewport and font set,
so the comparison is real. `reference.png` is the supplied export, never Flutter
output.

## 8. Verification results

| Command | Result |
|---|---|
| `dart format` on changed Dart files | clean |
| `flutter gen-l10n` | run after the EN specialty text change |
| `flutter analyze` | no issues found |
| `flutter test --reporter expanded` | **443 tests passed** (432 after Phase 2 + 11 new) |
| `flutter build windows --debug` | built successfully |
| `git diff --check` | no whitespace errors (pre-existing LF→CRLF notices only) |
| `git status --short` | branch `sallam`; nothing staged, committed or pushed; unrelated work preserved |

New tests in `test/customer_home_phase21_test.dart`: four hero pages and
synchronised dots, the fourth page reachable, reduced motion, the continue-card
image, Inter identity and section headings, serif featured title, Omar/Nour
unaffected, edge-to-edge header geometry, transparent status bar with dark
icons, four different top insets, no overflow at six widths, and Arabic RTL.

## 9. Remaining limitations

1. The fourth page's identity is inferred; the export only shows the centred
   page. It uses the remaining original cut-out, not a substitute.
2. The hero uses `BoxFit.contain` so garment proportions stay exact. The export's
   centred blazer is cropped tighter than ours, so it reads slightly wider.
3. The pagination keeps the tested width-animated indicator; the export shows
   four equal dots.
4. The Continue Project model photograph is still missing (see §2).
5. The profile content remains one real status inset lower than the Figma frame,
   by design; the header background now covers that inset.
6. Cormorant Garamond remains the only bundled display serif; the featured title
   uses it, as the export does.
7. Mobile verification is simulated; the Android emulator could not install the
   APK because its storage is full.

## 10. Phase 3 readiness

Customer Home and the Laila profile are complete for their scope: navigation,
scroll restoration, designer data, fixed CTA, bottom navigation and the account
sheet are unchanged and covered by tests. The journey rows owned by the other
developer were not touched. Phase 3 can start from this state.
