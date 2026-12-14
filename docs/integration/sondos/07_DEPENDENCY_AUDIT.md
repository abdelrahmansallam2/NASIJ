# Dependency audit

Manifests and lockfiles were compared statically. No resolver, SDK upgrade, build, network or package installation was run. **No new runtime dependency is needed for the delivered local UI.** Retain the target resolution and lint policy.

| Item | Target nasij 1.0.0+1 | Outer nasij_flow 1.0.0+1 | Nested nasij_flow 0.1.0 | Decision |
| --- | --- | --- | --- | --- |
| Dart SDK | ^3.12.2 | ^3.12.2 | >=3.0.0 <4.0.0 | Target constraints fit declared range |
| Flutter | SDK | SDK | SDK >=3.10.0 | Keep target SDK |
| flutter_svg | ^2.5.0 | absent | ^2.0.10 | Compatible ranges, keep target 2.5.0 and test SVGs |
| cupertino_icons | ^1.0.8 | ^1.0.8 | absent | No extra dependency |
| flutter_localizations, intl | SDK, ^0.20.2 | absent | absent | Use target ARBs and formatters |
| http | ^1.6.0 | absent | transitive only | Use target clients for approved services |
| shared_preferences | ^2.5.6 | absent | absent | Existing settings only, no personal draft storage |
| path_parsing | ^1.1.0 | absent | transitive only | Keep target header painter |
| flutter_test | SDK dev | SDK dev | absent | Nested stale test lacks declared dependency |
| fake_async | ^1.3.3 dev | absent | absent | Use target test utilities |
| flutter_lints | ^6.0.0 dev | ^6.0.0 dev | ^5.0.0 dev | Different majors. Retain 6 and adapt code to target lints |

All projects enable Material icons. Only T enables localization generation. No source-only package name appears even in the nested lock absent from the target. The nested runtime imports Flutter, flutter_svg, Dart libraries and local files. O and S have the same package name, so never link either via a path dependency or import their entry points.

## Resolved versions

T/O/S lock package counts are 61/27/28. T requires Dart >=3.12.2 <4.0.0 and Flutter >=3.44.0 in its lock. O records Dart >=3.12.2 <4.0.0 and Flutter >=3.18.0-18.0.pre.54. S records Dart >=3.12.0 <4.0.0 and Flutter >=3.44.0. These lock constraints are narrower than some manifests. They do not establish the installed SDK version. Every shared O version matches T. All S differences follow.

| Package | T lock | S lock | Action |
| --- | --- | --- | --- |
| cli_util | 0.6.1 | 0.6.2 | Exercise source vectors with target lock first |
| flutter_lints | 6.0.0 | 5.0.0 | Keep target dev tooling |
| flutter_svg | 2.5.0 | 2.6.0 | Exercise source vectors with target lock first |
| http | 1.6.0 | 1.7.0 | No source service uses this version |
| http_parser | 4.1.2 | 4.1.3 | No source service uses this version |
| lints | 6.1.0 | 5.1.1 | Keep target dev tooling |
| vector_graphics | 1.3.1 | 1.3.2 | Exercise source vectors with target lock first |
| vector_graphics_compiler | 1.3.7 | 1.3.8 | Exercise source vectors with target lock first |

Keep file-level registration separate from package changes. Existing Flutter facilities cover PageView, sliders, dates, animations, Navigator, ChangeNotifier and testing. Avoid introducing provider, a router package, remote fonts, a networking replacement or a second preference store. No delivered implementation captures audio, opens a camera/gallery, performs AI work or streams notifications. Evaluate device plugins only for separately approved capability requirements and platform support.
