# Asset mapping and registration

Source root S is `D:\nasij_flow\nasij_flow\nasij_flow`. Target T is `D:\fluuter_projects\NASIJ`. Paths below resolve under the indicated root. The outer source project has no app assets directory. Platform launcher art and build caches are outside the runtime asset comparison.

## Findings

- S/assets/nasij/ contains 44 files, 12 SVG and 32 PNG-named rasters. Two have JFIF JPEG signatures. T/assets/ has 49 nonempty files plus three .gitkeep markers. Full SHA-256 comparison found no byte-identical overlap between S and T and no duplicates within S. Below, short hashes identify the compared versions. All 44 NA asset paths exist.
- **Likely alternate exports.** A read-only 20×20 normalized pixel sample with alpha composited over white gave mean absolute RGB differences on a 0–255 scale of 3.7 for look_blazer vs featured_blazer, 3.8 vs hero_blazer, 2.3 for portfolio_ivory vs hero_abaya, 1.2 for portfolio_shirting vs hero_linen and 11.0 for reviewer_avatar vs review_avatar. This is a similarity check only. Confirm full composition, alpha, crop and garment identity. A source Dress selection uses what appears close to the target abaya. A look name cannot determine the target garment.
- **Different or unconfirmed roles.** The source circular portrait includes padding, and about_laila is a square JPEG used as profile art. Keep the existing profile composition. The target Laila portfolio uses portfolio_abaya, portfolio_flatlay, portfolio_shirt and hero_linen. The demo uses four other labels and crops. The olive editorial assets are not proven substitutes for an olive look. The wide style_classic artwork and static measurement photos need crop review.
- **Target-only identical pairs.** `assets/images/onboarding_create_shirt.png` = `assets/images/customer/designer/portfolio_shirt.png`, `assets/images/onboarding_preview_model.png` = `assets/images/customer/omar_portrait.png`, `assets/images/onboarding_welcome_shorts.png` = `assets/images/role_designer_pattern.png`. Retain all paths and tests. The two editorial olive versions differ. No deletion or overwrite recommended.

## Complete source ledger

“Candidate” denotes an absent proposed file, subject to visual approval and actual use. “Hold” denotes a deferred or unresolved role. Reuse recommendations retain existing T paths. Shell usage includes all Flow and Tabs headers for logo and blazer, all Designer and App headers for logo. All six mannequin parts compose one figure. Dimensions are pixels for raster and viewBox units for SVG.

| S path | NA key | Size or viewBox · bytes · hash prefix | Used by (NR keys) | T destination or decision |
| --- | --- | --- | --- | --- |
| `assets/nasij/about_laila.png` | about | JPEG 1080×1080 · 200130 · DFE451481CA7 | home, designer, aboutLaila | Keep assets/images/customer/designer/cover.png for profile. About photo candidate assets/images/customer/designer/about_laila.jpg |
| `assets/nasij/arrow_right.svg` | arrowRight | 0 0 24 24 · 158 · 6EBE5ED53D97 | wearChoice, pieceCarousel, styleCarousel | Use directional Material arrow_forward |
| `assets/nasij/editorial_21.png` | ed21 | 415x145 · 112754 · 35E719E62192 | startOptions, customColor, materials | Candidate assets/images/design_request/editorial_21.png |
| `assets/nasij/editorial_22.png` | ed22 | 140x85 · 17847 · EE969CEE1AB2 | board, fabric, materials | Candidate assets/images/design_request/editorial_22.png |
| `assets/nasij/editorial_23.png` | ed23 | 140x85 · 16410 · 4D386EF64F3B | fabric, materials | Candidate assets/images/design_request/editorial_23.png |
| `assets/nasij/editorial_24.png` | ed24 | 140x85 · 18618 · 6F11B3E4A7A5 | fabric, materials | Candidate assets/images/design_request/editorial_24.png |
| `assets/nasij/editorial_25.png` | ed25 | 140x85 · 16561 · CB1F09834B9B | fabric, materials | Candidate assets/images/design_request/editorial_25.png |
| `assets/nasij/editorial_30.png` | ed30 | 190x116 · 38730 · 278499FA6BED | pocket | Candidate assets/images/design_request/editorial_30.png |
| `assets/nasij/editorial_31.png` | ed31 | 190x116 · 37472 · 7B59FC9C93E3 | pocket | Candidate assets/images/design_request/editorial_31.png |
| `assets/nasij/editorial_32.png` | ed32 | 190x116 · 40905 · 9B8AA92754E9 | pocket | Candidate assets/images/design_request/editorial_32.png |
| `assets/nasij/editorial_36.png` | ed36 | 410x235 · 150754 · 19DB3580B3CC | sizeChoice, savedFit, verify | Candidate assets/images/design_request/editorial_36.png |
| `assets/nasij/editorial_37.png` | ed37 | 400x320 · 196514 · D039056E8194 | sizeChoice, global | Candidate assets/images/design_request/editorial_37.png |
| `assets/nasij/editorial_40.png` | ed40 | 390x230 · 122453 · 25B42D3A55DC | deadline, date | Candidate assets/images/design_request/editorial_40.png |
| `assets/nasij/editorial_41.png` | ed41 | 396x320 · 221943 · BEDD9DF506E4 | welcome, startOptions, budget, amount | Candidate assets/images/design_request/editorial_41.png |
| `assets/nasij/editorial_45.png` | ed45 | 325x290 · 140153 · FF6523A733EB | startOptions, board, note, backside | Candidate assets/images/design_request/editorial_45.png |
| `assets/nasij/envelope_confirmation.png` | envelopeConfirmation | 278x282 · 91737 · 6B7EDE1191B8 | sent | Distinct from assets/icons/verify_email_envelope.png. Hold assets/images/design_request/envelope_confirmation.png |
| `assets/nasij/favorite.svg` | favorite | 0 0 24 24 · 262 · A6A0E1985308 | wearChoice, pieceCarousel, styleCarousel | Use Material favorite_border if approved |
| `assets/nasij/favorite_filled.svg` | favoriteFilled | 0 0 24 24 · 182 · 27AFCE86ED9B | wearChoice, pieceCarousel, styleCarousel | Use Material favorite if approved |
| `assets/nasij/fit_fitted.png` | fitFitted | 115x313 · 30934 · 482684E84DA3 | fit | Candidate assets/images/design_request/fit_fitted.png |
| `assets/nasij/fit_regular.png` | fitRegular | 128x311 · 30225 · 73E08D6D4BCB | fit | Candidate assets/images/design_request/fit_regular.png |
| `assets/nasij/fit_relaxed.png` | fitRelaxed | 160x317 · 31727 · 2DF0D3DBDDCA | fit | Candidate assets/images/design_request/fit_relaxed.png |
| `assets/nasij/floor.svg` | floor | 0 0 198 36 · 651 · F6C232FC72C2 | studio, colors, fabric, details, extras | Candidate assets/images/design_request/floor.svg |
| `assets/nasij/halo.svg` | halo | 0 0 281 265 · 665 · 64D2F66BFF39 | studio, colors, fabric, details, extras | Candidate assets/images/design_request/halo.svg |
| `assets/nasij/laila_profile.png` | lailaProfile | 170x130 · 24942 · 4C0D5D67BE21 | designer, ready | Use assets/images/customer/designer/avatar.png |
| `assets/nasij/look_blazer.png` | lookBlazer | 1218x1291 · 2486127 · F5B99AC1DA2A | home, designer, wearChoice, startOptions, pieceCarousel, startingPoint, studio, board, colors, fabric, details, extras, logo, text, place, sleeve, collar, buttons, length, featured + shells | Prefer assets/images/customer/designer/featured_blazer.png or assets/images/customer/hero_blazer.png |
| `assets/nasij/mannequin_head.svg` | head | 0 0 35.1 45.1 · 689 · 041978533ED8 | chest, waist, shoulder, arm, hips, height | Candidate assets/images/design_request/mannequin_head.svg |
| `assets/nasij/mannequin_left_arm.svg` | leftArm | 0 0 34.5892 117.647 · 1192 · DA235968C671 | chest, waist, shoulder, arm, hips, height | Candidate assets/images/design_request/mannequin_left_arm.svg |
| `assets/nasij/mannequin_legs.svg` | legs | 0 0 59.1 142.238 · 1684 · DC3AC435FADF | chest, waist, shoulder, arm, hips, height | Candidate assets/images/design_request/mannequin_legs.svg |
| `assets/nasij/mannequin_neck.svg` | neck | 0 0 37.1 27.6 · 606 · 63E6EB2AC4BD | chest, waist, shoulder, arm, hips, height | Candidate assets/images/design_request/mannequin_neck.svg |
| `assets/nasij/mannequin_right_arm.svg` | rightArm | 0 0 34.5892 117.647 · 1193 · 2BDFE3B9E58A | chest, waist, shoulder, arm, hips, height | Candidate assets/images/design_request/mannequin_right_arm.svg |
| `assets/nasij/mannequin_torso.svg` | torso | 0 0 62.0365 120.461 · 2279 · 1198D7B16BB7 | chest, waist, shoulder, arm, hips, height | Candidate assets/images/design_request/mannequin_torso.svg |
| `assets/nasij/measurement_photo.png` | measurementPhoto | 247x225 · 68817 · C8EB0665124C | sizeChoice | Candidate assets/images/design_request/measurement_photo.png |
| `assets/nasij/nasij_logo.svg` | logo | 0 0 96 24.1287 · 4358 · 22A7455BF09A | welcome, sent + shells | Use NasijHeaderLogo in lib/features/onboarding/widgets/nasij_header_logo.dart |
| `assets/nasij/portfolio_ivory.png` | ivory | 1024x1536 · 2125112 · FA7801E0C61F | home, designer, wearChoice, pieceCarousel, startingPoint, studio, board, savedInspiration, portfolio, lookA | Compare assets/images/customer/hero_abaya.png. Hold assets/images/design_request/portfolio_ivory.png for approved role only |
| `assets/nasij/portfolio_olive.png` | olive | 1166x1349 · 1887616 · 77106C0B95C1 | designer, savedInspiration, portfolio, lookC | No confirmed match. Hold assets/images/customer/designer/portfolio_olive.png |
| `assets/nasij/portfolio_shirting.png` | shirting | 1199x1312 · 1712035 · 0720F8704799 | home, designer, wearChoice, pieceCarousel, startingPoint, studio, board, savedInspiration, portfolio, lookD | Prefer assets/images/customer/hero_linen.png after role check |
| `assets/nasij/portfolio_soft.png` | soft | JPEG 736×920 · 55450 · 847AE059CD0B | designer, savedInspiration, portfolio, lookB | Compare assets/images/customer/designer/portfolio_flatlay.png. Hold assets/images/customer/designer/portfolio_soft.jpg |
| `assets/nasij/reviewer_avatar.png` | avatar | 76x76 · 11373 · 9F615A11BC4E | reviews | Use assets/images/customer/designer/review_avatar.png |
| `assets/nasij/sending_idea.png` | sendingIdea | 386x367 · 183360 · 7961BC42EFDA | sending | Hold assets/images/design_request/sending_idea.png |
| `assets/nasij/style_bold.png` | styleBold | 356x232 · 55612 · 9436F86B225E | styleCarousel | Candidate assets/images/design_request/style_bold.png |
| `assets/nasij/style_classic.png` | styleClassic | 1043x330 · 183340 · 73E94A6682D4 | styleCarousel | Candidate assets/images/design_request/style_classic.png |
| `assets/nasij/style_elegant.png` | styleElegant | 413x291 · 90418 · 386AC4BE0318 | styleCarousel | Candidate assets/images/design_request/style_elegant.png |
| `assets/nasij/style_minimal.png` | styleMinimal | 370x237 · 51306 · BB114A0796A5 | styleCarousel | Candidate assets/images/design_request/style_minimal.png |
| `assets/nasij/style_relaxed.png` | styleRelaxed | 317x250 · 64033 · 388808BBC52D | styleCarousel | Candidate assets/images/design_request/style_relaxed.png |

## Registration, icons and fonts

S registers assets/nasij/ wholesale and uses Material icons (menu, notifications_none, settings_outlined, home_outlined, person_outline, add, layers_outlined, chat_bubble_outline, arrow_forward_ios and chevron_right). Its Inter font declarations are commented out. T uses Material icons, explicit auth/onboarding/logo assets, separate assets/images/customer/ and assets/images/customer/designer/ entries and two variable fonts. Keep the exact nasig spelling of existing logo files and preserve the splash GIF. NasijHeaderLogo uses a custom painter with path_parsing. The carousel hearts and arrow may use accessible target icons. If exact SVG exports are required, proposed alternative paths are `assets/icons/design_request/favorite.svg`, `assets/icons/design_request/favorite_filled.svg` and `assets/icons/design_request/arrow_right.svg`. Retain existing customer nav PNGs.

In a later approved change, register only used files or their precise directories in T/pubspec.yaml, including assets/images/design_request/ if adopted. Register nested folders separately. Keep display-size decode limits and run bundle/render checks at target widths. Check SVG support with the current locked renderer and normalize JPEG filenames in any approved import. No fonts, auth icons, reference exports, generated build assets or platform launchers should be imported. No script download is necessary.

## Target ledger

| Existing T path | Dimensions or type | Bytes | SHA-256 prefix |
| --- | --- | --- | --- |
| `assets/fonts/CormorantGaramond-Variable.ttf` | ttf | 1195560 | B20B7D9626DD |
| `assets/fonts/Inter-VariableFont_opsz,wght.ttf` | ttf | 874708 | 0BE2399EA925 |
| `assets/icons/account_ready_badge.png` | 246x246 | 62747 | 622CB2EB4422 |
| `assets/icons/forgot_password_padlock.png` | 159x159 | 25080 | CFF19907AF82 |
| `assets/icons/verify_email_envelope.png` | 190x190 | 39880 | 3CA9B53F49FE |
| `assets/images/nasij_glow_lower.png` | 222x476 | 65775 | 05B7C8E0D2DF |
| `assets/images/nasij_glow_upper.png` | 204x452 | 57909 | 1FBBFFBEE204 |
| `assets/images/onboarding_create_shirt.png` | 480x480 | 180540 | E7EE7D72AEA2 |
| `assets/images/onboarding_create_sketch.png` | 360x410 | 13142 | 1ADA07B795AB |
| `assets/images/onboarding_preview_model.png` | 162x358 | 50080 | 47C556C67E68 |
| `assets/images/onboarding_sign_in_rack_mannequin.png` | 214x214 | 45642 | DA3EDDD88C84 |
| `assets/images/onboarding_together_machine.png` | 291x291 | 81645 | 7C3C2DCA0562 |
| `assets/images/onboarding_welcome_shorts.png` | 142x142 | 29225 | 5D10E7434836 |
| `assets/images/role_customer_export_dress_form.png` | 1254x1254 | 1012759 | C77B215FFD7C |
| `assets/images/role_designer_pattern.png` | 142x142 | 29225 | 5D10E7434836 |
| `assets/images/role_factory_tailor_dress_form.png` | 1254x1254 | 1227840 | 68008F2DE08C |
| `assets/images/customer/category_abayas.png` | 560x560 | 146676 | 8176A617DF8E |
| `assets/images/customer/category_dresses.png` | 560x560 | 174831 | 76E9690DDEE0 |
| `assets/images/customer/category_jackets.png` | 560x560 | 228605 | B77729DD61AB |
| `assets/images/customer/category_shirts.png` | 560x560 | 194435 | 5FB7CCBDA453 |
| `assets/images/customer/category_trousers.png` | 560x560 | 151587 | 66E191A85715 |
| `assets/images/customer/editorial_olive.png` | 296x225 | 83384 | 0C77F56EDBD0 |
| `assets/images/customer/editorial_olive_fixed.png` | 260x225 | 77124 | B6638FA87E37 |
| `assets/images/customer/hero_abaya.png` | 533x800 | 359028 | CD7A3A0E2CBD |
| `assets/images/customer/hero_blazer.png` | 755x800 | 650143 | 035048F12EE1 |
| `assets/images/customer/hero_linen.png` | 731x800 | 509233 | 3A9D8F720F07 |
| `assets/images/customer/hero_trousers.png` | 533x800 | 320094 | 12865D6E98E3 |
| `assets/images/customer/laila_portrait.png` | 300x136 | 75230 | E19A6EC4550E |
| `assets/images/customer/nav_create.png` | 24x24 | 433 | ABA7ABC4AAE1 |
| `assets/images/customer/nav_designers.png` | 22x22 | 535 | A86C9739D0A3 |
| `assets/images/customer/nav_home.png` | 22x22 | 543 | 6D2EEB7281C8 |
| `assets/images/customer/nav_inbox.png` | 22x22 | 471 | 4A2F73CAB47F |
| `assets/images/customer/nav_projects.png` | 22x22 | 589 | 3832A99E0766 |
| `assets/images/customer/nour_portrait.png` | 300x136 | 48813 | AE5D0F736CB8 |
| `assets/images/customer/omar_portrait.png` | 162x358 | 50080 | 47C556C67E68 |
| `assets/images/customer/step_designer.png` | 560x560 | 158867 | FB88FC2B7F85 |
| `assets/images/customer/step_life.png` | 560x560 | 202923 | 742322078992 |
| `assets/images/customer/step_review.png` | 560x560 | 160708 | 879775A4C24B |
| `assets/images/customer/step_vision.png` | 560x560 | 197074 | 3BF281119E4F |
| `assets/images/customer/designer/atelier_art.png` | 347x120 | 19271 | 5117ED080D3C |
| `assets/images/customer/designer/avatar.png` | 134x134 | 32334 | 0B62664802FA |
| `assets/images/customer/designer/cover.png` | 1200x675 | 888259 | 70B2BAA80F18 |
| `assets/images/customer/designer/featured_blazer.png` | 679x720 | 507792 | 6924B0D929F9 |
| `assets/images/customer/designer/portfolio_abaya.png` | 180x206 | 29298 | E8F9ED6FB06A |
| `assets/images/customer/designer/portfolio_flatlay.png` | 170x112 | 17866 | 89B7E58280A0 |
| `assets/images/customer/designer/portfolio_shirt.png` | 480x480 | 180540 | E7EE7D72AEA2 |
| `assets/images/customer/designer/review_avatar.png` | 38x38 | 3831 | B305E7598CF1 |
| `assets/logos/nasig_logo_transparent.gif` | gif | 726151 | 83D70958805C |
| `assets/logos/nasig_logo_transparent.png` | 1080x1920 | 3732074 | B6D8DD326549 |
