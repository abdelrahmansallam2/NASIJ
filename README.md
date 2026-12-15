> Customer journey delivery and presentation instructions are in [14_FLUTTER_DELIVERY.md](docs/customer-design-journey/14_FLUTTER_DELIVERY.md). Earlier planning files describe the baseline.

# NASIJ

NASIJ mobile app (Flutter). This workspace targets the approved mobile design from Figma Page 8 (390 × 844 visual comparison; layouts must adapt to other phone sizes). Desktop, backend, database, AI, and 3D are out of scope.

## Run

```bash
flutter pub get
flutter gen-l10n
flutter run
```

Regenerate localizations after editing ARB files: `flutter gen-l10n`.

## Key locations

- **Screen index (source of truth):** `references/figma/screen_index.md`
- **App shell:** `lib/main.dart`, `lib/app/app.dart`
- **Settings:** `lib/app/settings/app_settings_controller.dart` (locale + theme, persisted via SharedPreferences; default en/system)
- **Theme:** `lib/app/theme/app_theme.dart`
- **Localization:** `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb`, `l10n.yaml`

## Where do I change this?

| What | Where | Notes |
| --- | --- | --- |
| Colors / theme roles | `lib/app/theme/app_theme.dart` | Semantic `ColorScheme`/`TextTheme`; dark palette is provisional until approved dark design |
| Typography | `lib/app/theme/app_theme.dart` | Use Inter when approved asset is available; Arabic-capable system fallback until approved Arabic font supplied; never declare missing fonts in `pubspec.yaml` |
| Translations / user-visible copy | `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` | Matching descriptive keys; keep copy out of widgets; run `flutter gen-l10n` |
| Language/theme settings | `lib/app/settings/app_settings_controller.dart` | Exposes locale/theme for future screens/tests; no visible debug toggles in approved design |
| Screen code | `lib/features/<feature>/screens/` | Descriptive snake_case names; frame numbers live in references/index |
| Feature widgets | `lib/features/<feature>/widgets/` | Move to `lib/shared/widgets/` only when reused across features |
| Screen references / exports | `references/figma/mobile-frames/` | Full-screen exports, not bundled |
| Original design assets | `references/assets/` | Source files, not bundled |
| Flutter runtime assets | `assets/logos/`, `assets/images/`, `assets/icons/`, `assets/fonts/` | Copy needed assets and register existing used assets in `pubspec.yaml` |
| Product/data refs | `references/product/`, `references/data/` | Book/presentation/schema |

## Foundation status

- Light/dark themes wired via `MaterialApp.theme/darkTheme/themeMode`; default `ThemeMode.system`.
- English/Arabic localization wired via `flutter_localizations` + gen_l10n; default English; runtime switching and persisted restore supported.
- LTR/RTL derived from active locale. Use `EdgeInsetsDirectional`/`AlignmentDirectional`/start-end in screens; keep logos/garment artwork orientation unchanged; keep email/OTP natural direction in forms.
- No settings/debug UI added to approved mobile design. No routing/state-management/backend/repository layers added.

## Phase 2 (after reference confirmation)

Implement only Page 8 frame 01 Splash at `lib/features/onboarding/screens/splash_screen.dart`, make it first launch screen, match approved frame, and stop for visual review before frame 02.
