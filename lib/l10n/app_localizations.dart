import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'NASIJ'**
  String get appTitle;

  /// Caption shown on the splash screen after the logo animation completes
  ///
  /// In en, this message translates to:
  /// **'Every thread has a beginning.'**
  String get splashCaption;

  /// First line of the create onboarding title
  ///
  /// In en, this message translates to:
  /// **'Bring your ideas'**
  String get createTitleLine1;

  /// Second line of the create onboarding title
  ///
  /// In en, this message translates to:
  /// **'to life.'**
  String get createTitleLine2;

  /// First line of the create onboarding description
  ///
  /// In en, this message translates to:
  /// **'Start with a sketch or reference.'**
  String get createDescriptionLine1;

  /// Second line of the create onboarding description
  ///
  /// In en, this message translates to:
  /// **'Develop it with a designer.'**
  String get createDescriptionLine2;

  /// Skip action
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// Continue action
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// Sign in action
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// First line of the preview onboarding title
  ///
  /// In en, this message translates to:
  /// **'See it before'**
  String get previewTitleLine1;

  /// Second line of the preview onboarding title
  ///
  /// In en, this message translates to:
  /// **'you make it.'**
  String get previewTitleLine2;

  /// First line of the preview onboarding description
  ///
  /// In en, this message translates to:
  /// **'Explore shape, fabric and fit'**
  String get previewDescriptionLine1;

  /// Second line of the preview onboarding description
  ///
  /// In en, this message translates to:
  /// **'in 3D before the first stitch.'**
  String get previewDescriptionLine2;

  /// Badge label on preview model
  ///
  /// In en, this message translates to:
  /// **'Virtual fitting'**
  String get virtualFitting;

  /// First line of the together onboarding title
  ///
  /// In en, this message translates to:
  /// **'Create with'**
  String get togetherTitleLine1;

  /// Second line of the together onboarding title
  ///
  /// In en, this message translates to:
  /// **'the right people.'**
  String get togetherTitleLine2;

  /// First line of the together onboarding description
  ///
  /// In en, this message translates to:
  /// **'Connect with designers and'**
  String get togetherDescriptionLine1;

  /// Second line of the together onboarding description
  ///
  /// In en, this message translates to:
  /// **'makers in one place.'**
  String get togetherDescriptionLine2;

  /// Customer role badge
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get roleCustomer;

  /// Designer role badge
  ///
  /// In en, this message translates to:
  /// **'Designer'**
  String get roleDesigner;

  /// Maker role badge
  ///
  /// In en, this message translates to:
  /// **'Maker'**
  String get roleMaker;

  /// Welcome screen title first line
  ///
  /// In en, this message translates to:
  /// **'Your next creation'**
  String get welcomeTitleLine1;

  /// Welcome screen title second line
  ///
  /// In en, this message translates to:
  /// **'starts here.'**
  String get welcomeTitleLine2;

  /// Welcome screen description first line
  ///
  /// In en, this message translates to:
  /// **'Design, develop and produce'**
  String get welcomeDescriptionLine1;

  /// Welcome screen description second line
  ///
  /// In en, this message translates to:
  /// **'custom pieces in one place.'**
  String get welcomeDescriptionLine2;

  /// Create account action
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// Legal footer first line
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our'**
  String get legalPrefix;

  /// Legal footer second line
  ///
  /// In en, this message translates to:
  /// **'Terms of Service and Privacy Policy.'**
  String get termsAndPrivacy;

  /// No description provided for @chooseRoleTitleLine1.
  ///
  /// In en, this message translates to:
  /// **'Find your place'**
  String get chooseRoleTitleLine1;

  /// No description provided for @chooseRoleTitleLine2.
  ///
  /// In en, this message translates to:
  /// **'in NASIJ.'**
  String get chooseRoleTitleLine2;

  /// No description provided for @chooseRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how you\'ll use the platform.'**
  String get chooseRoleSubtitle;

  /// No description provided for @roleCardCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get roleCardCustomerTitle;

  /// No description provided for @roleCardCustomerDescription.
  ///
  /// In en, this message translates to:
  /// **'Bring your ideas\nto life.'**
  String get roleCardCustomerDescription;

  /// No description provided for @roleCardDesignerTitle.
  ///
  /// In en, this message translates to:
  /// **'Designer'**
  String get roleCardDesignerTitle;

  /// No description provided for @roleCardDesignerDescription.
  ///
  /// In en, this message translates to:
  /// **'Review here.\nCreate on the web.'**
  String get roleCardDesignerDescription;

  /// No description provided for @roleCardFactoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Factory / Tailor'**
  String get roleCardFactoryTitle;

  /// No description provided for @roleCardFactoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage requests\nand production.'**
  String get roleCardFactoryDescription;

  /// Registration progress label
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 3'**
  String get registrationStep1Of3;

  /// Action to change selected role during registration
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get changeRole;

  /// Registration name screen title
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get whatsYourNameTitle;

  /// Registration name screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Let\'s start with the basics.'**
  String get letsStartWithBasics;

  /// First name field label
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// First name hint
  ///
  /// In en, this message translates to:
  /// **'Enter your first name'**
  String get enterFirstName;

  /// Last name field label
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastName;

  /// Last name hint
  ///
  /// In en, this message translates to:
  /// **'Enter your last name'**
  String get enterLastName;

  /// Validation when first name empty
  ///
  /// In en, this message translates to:
  /// **'First name is required'**
  String get firstNameRequired;

  /// Validation when last name empty
  ///
  /// In en, this message translates to:
  /// **'Last name is required'**
  String get lastNameRequired;

  /// Footer sign in prompt
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get alreadyHaveAccountSignIn;

  /// Registration contact progress label
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 3'**
  String get registrationStep2Of3;

  /// No description provided for @addYourContactDetailsTitleLine1.
  ///
  /// In en, this message translates to:
  /// **'Add your'**
  String get addYourContactDetailsTitleLine1;

  /// No description provided for @verificationCodeSentByEmailLine1.
  ///
  /// In en, this message translates to:
  /// **'Your verification code will be'**
  String get verificationCodeSentByEmailLine1;

  /// No description provided for @addYourContactDetailsTitleLine2.
  ///
  /// In en, this message translates to:
  /// **'contact details.'**
  String get addYourContactDetailsTitleLine2;

  /// No description provided for @selectCallingCode.
  ///
  /// In en, this message translates to:
  /// **'Select calling code'**
  String get selectCallingCode;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get emailInvalid;

  /// No description provided for @mobileRequired.
  ///
  /// In en, this message translates to:
  /// **'Mobile number is required'**
  String get mobileRequired;

  /// No description provided for @verificationCodeSentByEmailLine2.
  ///
  /// In en, this message translates to:
  /// **'sent by email.'**
  String get verificationCodeSentByEmailLine2;

  /// No description provided for @mobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number'**
  String get mobileInvalid;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @enterEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get enterEmailAddress;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @enterMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number'**
  String get enterMobileNumber;

  /// No description provided for @registrationStep3Of3.
  ///
  /// In en, this message translates to:
  /// **'Step 3 of 3'**
  String get registrationStep3Of3;

  /// No description provided for @createPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a password.'**
  String get createPasswordTitle;

  /// No description provided for @createPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use a strong, unique password.'**
  String get createPasswordSubtitle;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @enterConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get enterConfirmPassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @showConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Show confirm password'**
  String get showConfirmPassword;

  /// No description provided for @hideConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Hide confirm password'**
  String get hideConfirmPassword;

  /// No description provided for @iAgreeTo.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get iAgreeTo;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @andTerms.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get andTerms;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @confirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm password is required'**
  String get confirmPasswordRequired;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @termsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms of Service and Privacy Policy'**
  String get termsRequired;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email.'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailSubtitleLine1.
  ///
  /// In en, this message translates to:
  /// **'Enter the six-digit code sent'**
  String get verifyEmailSubtitleLine1;

  /// No description provided for @verifyEmailSubtitleLine2.
  ///
  /// In en, this message translates to:
  /// **'to your email.'**
  String get verifyEmailSubtitleLine2;

  /// No description provided for @editEmail.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editEmail;

  /// No description provided for @verifyEmailAction.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get verifyEmailAction;

  /// Resend countdown label
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}'**
  String resendCodeIn(String seconds);

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// Account ready title first line
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get accountReadyTitleLine1;

  /// Account ready title second line
  ///
  /// In en, this message translates to:
  /// **'is ready.'**
  String get accountReadyTitleLine2;

  /// Account ready subtitle
  ///
  /// In en, this message translates to:
  /// **'Let your next creation begin.'**
  String get accountReadySubtitle;

  /// Go to home action
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get goToHome;

  /// Sign in screen title
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get signInTitle;

  /// Sign in screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Pick up where your ideas left off.'**
  String get signInSubtitle;

  /// Forgot password action
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// Forgot password screen title
  ///
  /// In en, this message translates to:
  /// **'Reset your password.'**
  String get forgotPasswordTitle;

  /// Forgot password subtitle first line
  ///
  /// In en, this message translates to:
  /// **'Enter the email linked'**
  String get forgotPasswordSubtitleLine1;

  /// Forgot password subtitle second line
  ///
  /// In en, this message translates to:
  /// **'to your account.'**
  String get forgotPasswordSubtitleLine2;

  /// Forgot password send code action
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// Forgot password back action
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// Sign in screen create account prompt
  ///
  /// In en, this message translates to:
  /// **'New to NASIJ? Create account'**
  String get newToNasijCreateAccount;

  /// Password recovery verify code context pill
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get passwordResetPill;

  /// Password recovery verify code screen title
  ///
  /// In en, this message translates to:
  /// **'Check your inbox.'**
  String get recoveryVerifyTitle;

  /// Password recovery verify code action
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get verifyCodeAction;

  /// New password screen title first line
  ///
  /// In en, this message translates to:
  /// **'Create a new'**
  String get newPasswordTitleLine1;

  /// New password screen title second line
  ///
  /// In en, this message translates to:
  /// **'password.'**
  String get newPasswordTitleLine2;

  /// New password field label
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// Confirm new password field label
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPasswordLabel;

  /// New password field hint
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get enterNewPassword;

  /// Confirm new password field hint
  ///
  /// In en, this message translates to:
  /// **'Re-enter new password'**
  String get reenterNewPassword;

  /// Update password action
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get updatePassword;

  /// Visible error when password update fails
  ///
  /// In en, this message translates to:
  /// **'Could not update password. Try again.'**
  String get updatePasswordFailed;

  /// Password updated confirmation title
  ///
  /// In en, this message translates to:
  /// **'Password updated.'**
  String get passwordUpdatedTitle;

  /// Password updated confirmation subtitle
  ///
  /// In en, this message translates to:
  /// **'Sign in with your new password.'**
  String get passwordUpdatedSubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
