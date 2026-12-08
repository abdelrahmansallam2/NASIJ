# Page 8 mobile screen index

Single source of truth for NASIJ mobile screen tracking. Approved reference: Page 8, 390 × 844 comparison size. The supplied Figma link lands on frame 10 (Verify email); implementation starts at frame 01 (Splash).

| Frame | Screen | Figma link | Reference image | Intended Dart path | Status |
| --- | --- | --- | --- | --- | --- |
| 01 | Splash | Pending | `references/figma/mobile-frames/01_splash.png` | `lib/features/onboarding/screens/splash_screen.dart` | Implemented — awaiting visual review |
| 02 | Onboarding – Create | Pending | `references/figma/mobile-frames/02_Create.png` | `lib/features/onboarding/screens/` (TBD: shared pager/page widget if structure matches) | Planned |
| 03 | Onboarding – Preview | Pending | `references/figma/mobile-frames/03_Preview.png` | `lib/features/onboarding/screens/` (TBD: shared pager/page widget if structure matches) | Planned |
| 04 | Onboarding – Together | Pending | `references/figma/mobile-frames/04_Together.png` | `lib/features/onboarding/screens/` (TBD: shared pager/page widget if structure matches) | Planned |
| 05 | Welcome | Pending | `references/figma/mobile-frames/05_Welcome.png` | `lib/features/onboarding/screens/welcome_screen.dart` | Planned |
| 06 | Choose role | Pending | `references/figma/mobile-frames/06_Choose_Role.png` | `lib/features/auth/registration/screens/choose_role_screen.dart` | Planned |
| 07 | Registration – Name | Pending | `references/figma/mobile-frames/07_Registration_Name.png` | `lib/features/auth/registration/screens/registration_name_screen.dart` | Planned |
| 08 | Registration – Contact | Pending | `references/figma/mobile-frames/08_Registration_contact.png` | `lib/features/auth/registration/screens/registration_contact_screen.dart` | Planned |
| 09 | Registration – Password | Pending | `references/figma/mobile-frames/09_Registration_Password.png` | `lib/features/auth/registration/screens/registration_password_screen.dart` | Implemented — awaiting visual review |
| 10 | Verify email | https://www.figma.com/design/Z4wr2no7s7Vum04j8edY7S/NASIJ?node-id=49-2737 | `references/figma/mobile-frames/10_Verify_Email.png` | `lib/features/auth/registration/screens/verify_email_screen.dart` | Implemented — awaiting visual review |
| 11 | Account ready | Pending | `references/figma/mobile-frames/11_Account_Ready.png` | `lib/features/auth/registration/screens/account_ready_screen.dart` | Implemented — awaiting visual review |
| 12 | Sign in | Pending | `references/figma/mobile-frames/12_Sign_in.png` | `lib/features/auth/sign_in/screens/sign_in_screen.dart` | Implemented — awaiting visual review |
| 13 | Forgot password | Pending | `references/figma/mobile-frames/13_Forfot_Password.png` | `lib/features/auth/password_recovery/screens/forgot_password_screen.dart` | Implemented — awaiting visual review |
| 14 | Recovery – Verify code | Pending | `references/figma/mobile-frames/14_Recovery_Verify_Code.png` | `lib/features/auth/password_recovery/screens/recovery_verify_code_screen.dart` | Implemented — awaiting visual review |
| 15 | New password | Pending | `references/figma/mobile-frames/15_New_Password.png` | `lib/features/auth/password_recovery/screens/new_password_screen.dart` | Implemented — awaiting visual review |
| 16 | Password updated | Pending | `references/figma/mobile-frames/16_Password_Updated.png` | `lib/features/auth/password_recovery/screens/password_updated_screen.dart` | Implemented — awaiting visual review |

## Notes

- Frames 01–05: `features/onboarding/`. Frames 06–11: `features/auth/registration/`. Frame 12: `features/auth/sign_in/`. Frames 13–16: `features/auth/password_recovery/`.
- Related onboarding frames may share one pager and reusable page widget if their structure matches; update rows to the actual implementation path when built.
- Direct frame links are added only when verified; unknown links remain `Pending`.
