# NASIJ customer presentation

## Entry points

The original authentication and onboarding entry is lib/main.dart. The isolated lib/main_demo.dart opens Laila over Customer Home with an in-memory profile fixture. Use Flutter 3.44.8 and Dart 3.12.2 with the supplied lockfile.

```sh
flutter pub get
flutter analyze
flutter test -r expanded
flutter run -d chrome -t lib/main_demo.dart
flutter build web --no-web-resources-cdn --no-wasm-dry-run -t lib/main_demo.dart
```

The presentation package contains the built web directory and two loopback launchers. Its Windows command file selects Dart or Python. Keep the console open. Refresh clears progress. Use ?lang=ar or ?theme=dark for the demo. The main app uses its existing settings.

## Scope and evidence

The source is the attached main archive. The integration notes describe a separate handoff. Its independent Flutter app was absent. The requested full journey uses local feature editors implementing the typed outcome contracts. No second app, dependency update or production endpoint was added.

The Figma page 1034:2246 in file Z4wr2no7s7Vum04j8edY7S supplied the artwork and measurements. figma-layout.json records frame names and child layer names with rounded x, y, width, height from the 393×852 frames below the header. The shell uses 24 px gutters, 5 progress segments, a 25 px title, 13 px hint and a 58 px action. Safe areas, scrolling, two-column controls, typography and animation adapt to runtime constraints. This is a responsive implementation and does not establish exact pixel equivalence. The style and fit cards are reference photography. Tinting is illustrative. Featured garments use a zoomable still. There is no 3D reconstruction.

## Ownership

- The app owns DesignJourneyController through JourneyScope. Session and role changes clear active and saved data. One saved snapshot with navigation history is available within the session.
- screens/journey_screen.dart owns navigation and typed route completion. discovery.dart handles the four starts. studio.dart owns style, fit and tool selection. editors.dart and measurements.dart stage changes until a result is accepted. brief.dart renders review, local submission and tracking.
- widgets/atelier.dart holds shared layout and motion. ARB files supply English and Arabic. The existing Home, designer routes and portfolio remain in customer_home. atelier_destinations.dart supplies the supporting destinations.
- Samples stand in for camera, gallery, saved inspiration, audio transcript, logo, saved fit, suggestions and tracking. No audio is recorded or played. No upload or remote send occurs. Budget is for design only. The saved measurement fixture is in cm. Shirt uses the blazer's four fields provisionally. Dress adds hips and height. The same tools use illustrative choices across garments. A change of garment clears construction-dependent choices.
- The supporting Settings, Inbox and Notifications are local journey destinations. They do not replace the account settings system or provide messaging. Project history is limited to the active state and one draft. Editing a specific construction option returns to its origin. Reopen Details or Extras to add another choice. The extended date picker replaces the fixed sample dates with a calendar.

## Verification

Flutter analysis reported no issues. All 485 tests passed on Linux, comprising 443 existing cases, 38 widget paths from the designer through the local receipt and tracking, and 4 additional regression cases for motion, swiping, tool switching, navigation, draft recovery, cancellation, calendar and invalid input. The detailed route uses Arabic, dark theme and 320×640. The paths in test/journey_scenarios_test.dart cover the scenario families in 02_ALL_38_SCENARIOS.md. The tests sample branches, not the entire cross product. The release build was clicked through in headless Chromium at 393×852, including saved measurements and the return from tracking. No Android SDK, physical device, native Windows build or iOS runtime was used.

The uploaded archive initially had three failing tests on Linux. A missing comparisons directory was restored. Two password screen goldens showed platform text differences (2.22% and 1.00%). The unmodified archive was separately extracted and rendered on this Linux SDK. Its two rendered PNGs matched the corresponding edited-project renders byte for byte. Only Linux uses these additional fixtures. The original reference images remain unchanged, with no tolerance relaxation or skipped tests.

- Frame 15 SHA-256 2629c80605ca7f7f1981bff95d72fd28b1915b1c54b75d715f4e27f56553f2ce
- Frame 16 SHA-256 1a893d4e02b92167a261c0f64f66894372ded0b95bbfd73de0377517567413f6

## Atelier visual revision

The frame helpers place interactive Flutter elements using 393 × 852 reference coordinates, scaled as one layout. Native insets substitute for simulated status and gesture bars. Short windows can scroll. Large-text preferences and unusual aspect ratios need further device QA. Form screens retain responsive text entry and keyboard scroll. No screenshot is used as an app screen.

Measured Figma timing includes a 150 ms delay and a repeating 1450 ms ease-in-out float, 420 ms for garment and look selection, 380 ms for screen and fit changes, and 450 ms before an 800 ms envelope expansion. The motion approximates Figma Smart Animate with Flutter controllers, implicit transitions and cross-fades. Reduced motion disables the float and shortens transitions.

The review flow uses real session values, a date picker and editable fields. The thumbnail and brief action opens the board, where Save takes a snapshot. Tap the envelope for the local summary. Track offers a restart or return to the designer. Color preview uses a tint. Some secondary controls, form layouts and supporting destinations differ from the Figma prototype. The isolated demo provides no server-side receipt or native recording.
