# NASIJ design references

This folder is the single home for source material. It is **not** bundled into the Flutter app.

## Figma

- Approved mobile reference: **Page 8**, visual comparison size **390 × 844**. Build layouts to work at other phone sizes too.
- The supplied link in [`figma/links.md`](figma/links.md) lands on frame 10 (Verify email). Implementation starts at frame 01 (Splash).
- Export approved mobile frames into `figma/mobile-frames/`.
- Track screen status in [`figma/screen_index.md`](figma/screen_index.md).

## Naming screen exports

Keep the original Figma frame number as the prefix so any screen is easy to find:

- `references/figma/mobile-frames/01_splash.png`
- `references/figma/mobile-frames/02_onboarding_create.png`
- `references/figma/mobile-frames/10_verify_email.png`

Use lowercase `snake_case`, keep the two-digit frame number, and describe what the user sees.

## What goes where

| Folder | Use |
| --- | --- |
| `figma/mobile-frames/` | Approved full-screen mobile exports from Page 8 |
| `figma/links.md` | Figma and related design links |
| `figma/screen_index.md` | Screen tracking: frame, link, reference image, Dart path, status |
| `assets/logos/` | Original logo source files |
| `assets/illustrations/` | Original illustration source files |
| `assets/icons/` | Original icon source files |
| `assets/fonts/` | Original font source files |
| `product/` | Graduation book and presentation |
| `data/` | Database schema and related diagrams |

## Using an asset in the app

Reference documents, full-screen exports, and unused assets stay here. When a screen needs an asset, copy the runtime version into the matching root `assets/` folder (for example `assets/logos/`, `assets/images/`, `assets/icons/`, or `assets/fonts/`) and register only existing assets the app uses in `pubspec.yaml`. Do not bundle full-screen reference screenshots.
