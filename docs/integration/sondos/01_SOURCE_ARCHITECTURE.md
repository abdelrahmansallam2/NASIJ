# Sondos source architecture

**Outer root** `D:\nasij_flow\nasij_flow` (O). **Nested application** `D:\nasij_flow\nasij_flow\nasij_flow` (S). Both declare package name nasij_flow. Neither is a Git worktree, so no branch, HEAD or authorship history can be inferred. The baseline covers all 448 source files, including hidden files and build output. The source was inspected in place.

## Entry points and scope

- O/lib/main.dart launches MyApp → MyHomePage and _MyHomePageState. This is a stock purple counter app, with a Windows runner. O/README.md is starter documentation. Its counter smoke test targets that app.
- S/lib/main.dart launches NasijDemoApp with MaterialApp, Inter requested, fixed background and initialRoute /nasij/home. S/example/main_demo.dart launches another MaterialApp starting at /nasij/colors. Only commented examples populate the override map. Android and web scaffolds belong to the demo. No entry point from either package should be imported.
- S/README.md in Arabic describes 42 screens and treats several routes as external. Actual builders cover **15 customization + 14 measurement/review + 14 designer/navigation = 43**, plus **22** in screens_flow.dart. This matches the target's expected 43 by count. There are 65 NR values, 65 builders, 61 distinct route widgets, one unmatched-name fallback and the outer counter. CarouselChoiceScreen and BriefOptionScreen each serve three variants. No assumption of visual completion follows from this count.
- All named screens and constructor configurations are indexed in [02](02_COMPLETE_SCREEN_INVENTORY.md). The router first checks NNav.external, then its builder map, then _Placeholder. It returns MaterialPageRoute with the original settings. The app has no auth, role check, session, backend client, repository, upload, device adapter, or durable storage.

## Non-route declarations

Under S/lib/nasij_flow/. Numbers indicate declaration lines. Route classes are in the screen report.

| File | Types, widget helpers and state objects |
| --- | --- |
| nasij_core.dart | NC (6), NT (32), NA (56), NR (106), NasijBrief (179), NNav (225) |
| nasij_router.dart | NasijRouter (10), _Placeholder (153) |
| nasij_widgets.dart | fixedScene (11), NasijLogo (25), ShadowImage (33), BackBtn (66), BriefPill (97), FlowPage (126), DesignerPage (206), PrimaryButton (274), TonalButton (309), Tile (330), TabPills (407), HeroImage (451), CropPhoto (465), Hotspot (498), Stage (505), SwatchButton (561), _Part (594), Mannequin (603), MeasureScene (647), StepperCard (720), SizeTile (766), StatTile (797), PortfolioCard (824), SummaryRow (852), row06 (870), gap (874) |
| screens_flow.dart | _pieceAsset (10), _FitScreenState (78), _VoiceNoteScreenState (577), _AppHeader (664), _AppBottomNav (692), _StyleShortcut (904), _ProfileStat (1082), _ProfileTag (1099), _ProfileWork (1111), _CarouselChoiceScreenState (1172), _StartOptionTile (1407), _SendingScreenState (1507) |
| screens_customization.dart | _OptionScreen (208), _toStudio (260), _toDetails (261), _toPlace (262) |
| screens_measurements.dart | _FitProfile (56), _MeasureScreen (128), _ChoiceScreen (267) |
| screens_designer.dart | _LookScreen (140), _RowsScreen (213) |

## Data and behavior

NC defines fixed light colors, NT constructs Inter styles, NA centralizes asset names and NR route strings. NNav handles push, maybePop, name-based unwind and global restart. NasijBrief.I is the only business-state ChangeNotifier. It combines an exposed string picks map, cm map and integer EGP budget. There are no separate domain entities, serializers or API integrations. Options and rows use inline records, labels, route strings and callbacks. No server identity is attached to “Laila”.

- Picks include piece, style, occasion, color, fabricFeel, fabric, six construction fields, extra, logo, text, place, fit, size, deadline, budgetMode, note, inspiration and voiceNote. Summary fallbacks can display choices never entered. There is no typed distinction between empty, skipped and designer-decides states.
- Chest 88, waist 70, shoulder 39, arm 58, hips 96 and height 168 cm are initialized before input. setCm clamps every field to 20–250. Budget starts at 1,000 EGP, clamps below at zero and switches to amount on change. There is no server validation. reset clears picks and restores these samples.
- Ordinary selections notify immediately. Several screens use ListenableBuilder. Carousel and Fit dispose PageControllers and maintain local indices, carousel favorites are local sets. VoiceNoteScreen disposes its TextEditingController and stores text only. Sending cancels its two-second timer on dispose. Sent discloses simulation. Tracking, projects, messages and alerts have no live data or error/retry logic.
- FlowPage supplies progress, Brief and back controls. DesignerPage supplies a profile link and reset CTA. Home and DesignerProfile use a third custom header and bottom strip. _OptionScreen handles option lists, _FitProfile and _MeasureScreen share fit/measurement layouts, _ChoiceScreen handles preference menus, _RowsScreen and _LookScreen render static designer-area variants. _pieceAsset uses ivory artwork for Dress, shirting for Shirt and defaults to blazer.
- Stage, mannequin and measuring ruler use fixedScene with a centered 393-wide OverflowBox and absolute positions. Mannequin composites six SVG parts. MeasureScene has 33 ticks and a fixed denominator of six. Fixed left/right positions, embedded arrow glyphs, hardcoded English semantics and captions, and fixed heights need RTL, scaling and touch review. No ARB, translations, localization delegates, persisted locale, dark variant or reduced-motion policy was found. Fit uses 320 ms page movement and the carousel uses 300 ms. Default MaterialPageRoute transitions differ from NASIJ.
- S/tool/fetch_assets.sh is a design export downloader, outside runtime. No script was run. S/assets/nasij/ has 44 distinct assets. Neither test suite tests the flow. The nested stale counter test imports flutter_test without declaring it and instantiates MyApp absent from its own main.dart.

For exact transitions, including tab replacement, unreachable screens and reset semantics, see [06](06_NAVIGATION_MAPPING.md).
