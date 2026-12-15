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

  /// Administrator role badge
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get roleAdmin;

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

  /// No description provided for @customerTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer type'**
  String get customerTypeLabel;

  /// No description provided for @customerTypeIndividual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get customerTypeIndividual;

  /// No description provided for @customerTypeBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get customerTypeBusiness;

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

  /// No description provided for @registrationConflict.
  ///
  /// In en, this message translates to:
  /// **'An account with these details already exists. Check your details or sign in.'**
  String get registrationConflict;

  /// No description provided for @registrationEmailConflict.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Sign in or use a different email address.'**
  String get registrationEmailConflict;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t create your account. Please try again.'**
  String get registrationFailed;

  /// No description provided for @registrationCustomerTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose Individual or Business to continue as a customer.'**
  String get registrationCustomerTypeRequired;

  /// No description provided for @reviewCustomerType.
  ///
  /// In en, this message translates to:
  /// **'Review customer type'**
  String get reviewCustomerType;

  /// No description provided for @registrationTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Registration took too long. Check your connection and try again.'**
  String get registrationTimedOut;

  /// No description provided for @registrationResponseInvalid.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t read the registration response. You can try again.'**
  String get registrationResponseInvalid;

  /// No description provided for @registrationNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name is too long. Use 100 characters or fewer.'**
  String get registrationNameTooLong;

  /// No description provided for @registrationPhoneConflict.
  ///
  /// In en, this message translates to:
  /// **'This mobile number is already registered. Sign in or use a different number.'**
  String get registrationPhoneConflict;

  /// No description provided for @registrationUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in and try again.'**
  String get registrationUnauthorized;

  /// No description provided for @registrationServerError.
  ///
  /// In en, this message translates to:
  /// **'The server couldn\'t create your account. Please try again.'**
  String get registrationServerError;

  /// No description provided for @registrationNetworkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect. Check your connection and try again.'**
  String get registrationNetworkFailed;

  /// No description provided for @reviewDetails.
  ///
  /// In en, this message translates to:
  /// **'Review your details'**
  String get reviewDetails;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordTooShort;

  /// No description provided for @passwordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Password must be 128 characters or fewer.'**
  String get passwordTooLong;

  /// No description provided for @passwordNeedsUppercase.
  ///
  /// In en, this message translates to:
  /// **'Password must include an uppercase letter.'**
  String get passwordNeedsUppercase;

  /// No description provided for @passwordNeedsLowercase.
  ///
  /// In en, this message translates to:
  /// **'Password must include a lowercase letter.'**
  String get passwordNeedsLowercase;

  /// No description provided for @passwordNeedsDigit.
  ///
  /// In en, this message translates to:
  /// **'Password must include a number.'**
  String get passwordNeedsDigit;

  /// No description provided for @passwordNeedsSpecial.
  ///
  /// In en, this message translates to:
  /// **'Password must include a special character.'**
  String get passwordNeedsSpecial;

  /// No description provided for @passwordRequirements.
  ///
  /// In en, this message translates to:
  /// **'Use a password with at least 8 characters, upper and lower case letters, a number, and a special character.'**
  String get passwordRequirements;

  /// No description provided for @designerDetailsSection.
  ///
  /// In en, this message translates to:
  /// **'Designer details'**
  String get designerDetailsSection;

  /// No description provided for @specializationLabel.
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get specializationLabel;

  /// No description provided for @enterSpecialization.
  ///
  /// In en, this message translates to:
  /// **'e.g. Fashion design'**
  String get enterSpecialization;

  /// No description provided for @specializationRequired.
  ///
  /// In en, this message translates to:
  /// **'Specialization is required.'**
  String get specializationRequired;

  /// No description provided for @specializationTooLong.
  ///
  /// In en, this message translates to:
  /// **'Specialization must be 150 characters or fewer.'**
  String get specializationTooLong;

  /// No description provided for @bioLabel.
  ///
  /// In en, this message translates to:
  /// **'Bio (optional)'**
  String get bioLabel;

  /// No description provided for @enterBio.
  ///
  /// In en, this message translates to:
  /// **'Tell clients about your work'**
  String get enterBio;

  /// No description provided for @bioTooLong.
  ///
  /// In en, this message translates to:
  /// **'Bio must be 2000 characters or fewer.'**
  String get bioTooLong;

  /// No description provided for @experienceYearsLabel.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get experienceYearsLabel;

  /// No description provided for @enterExperienceYears.
  ///
  /// In en, this message translates to:
  /// **'e.g. 3'**
  String get enterExperienceYears;

  /// No description provided for @experienceYearsRequired.
  ///
  /// In en, this message translates to:
  /// **'Years of experience is required.'**
  String get experienceYearsRequired;

  /// No description provided for @experienceYearsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter years of experience as a whole number of 0 or more.'**
  String get experienceYearsInvalid;

  /// No description provided for @factoryDetailsSection.
  ///
  /// In en, this message translates to:
  /// **'Factory details'**
  String get factoryDetailsSection;

  /// No description provided for @factoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Factory / business name'**
  String get factoryNameLabel;

  /// No description provided for @enterFactoryName.
  ///
  /// In en, this message translates to:
  /// **'Enter your factory or business name'**
  String get enterFactoryName;

  /// No description provided for @factoryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Factory name is required.'**
  String get factoryNameRequired;

  /// No description provided for @factoryNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Factory name must be 150 characters or fewer.'**
  String get factoryNameTooLong;

  /// No description provided for @countryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryLabel;

  /// No description provided for @enterCountry.
  ///
  /// In en, this message translates to:
  /// **'Enter your country'**
  String get enterCountry;

  /// No description provided for @countryRequired.
  ///
  /// In en, this message translates to:
  /// **'Country is required.'**
  String get countryRequired;

  /// No description provided for @countryTooLong.
  ///
  /// In en, this message translates to:
  /// **'Country must be 100 characters or fewer.'**
  String get countryTooLong;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @enterCity.
  ///
  /// In en, this message translates to:
  /// **'Enter your city'**
  String get enterCity;

  /// No description provided for @cityRequired.
  ///
  /// In en, this message translates to:
  /// **'City is required.'**
  String get cityRequired;

  /// No description provided for @cityTooLong.
  ///
  /// In en, this message translates to:
  /// **'City must be 100 characters or fewer.'**
  String get cityTooLong;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get addressLabel;

  /// No description provided for @enterAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter your factory address'**
  String get enterAddress;

  /// No description provided for @addressTooLong.
  ///
  /// In en, this message translates to:
  /// **'Address must be 300 characters or fewer.'**
  String get addressTooLong;

  /// No description provided for @productionCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly production capacity'**
  String get productionCapacityLabel;

  /// No description provided for @enterProductionCapacity.
  ///
  /// In en, this message translates to:
  /// **'e.g. 500'**
  String get enterProductionCapacity;

  /// No description provided for @productionCapacityRequired.
  ///
  /// In en, this message translates to:
  /// **'Monthly production capacity is required.'**
  String get productionCapacityRequired;

  /// No description provided for @productionCapacityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter monthly capacity as a whole number of 0 or more.'**
  String get productionCapacityInvalid;

  /// No description provided for @dashboardProfileLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading your profile…'**
  String get dashboardProfileLoading;

  /// No description provided for @dashboardRefreshProfile.
  ///
  /// In en, this message translates to:
  /// **'Refresh profile'**
  String get dashboardRefreshProfile;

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

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t sign you in. Please try again.'**
  String get signInFailed;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get invalidCredentials;

  /// No description provided for @signInTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Sign in timed out. Please try again.'**
  String get signInTimedOut;

  /// No description provided for @signInNetworkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect. Check your connection and try again.'**
  String get signInNetworkFailed;

  /// No description provided for @signInResponseInvalid.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t verify the sign-in response. Please try again.'**
  String get signInResponseInvalid;

  /// Sign in error when the account email is not verified
  ///
  /// In en, this message translates to:
  /// **'Your email address isn\'t verified yet. Check your inbox for the verification code.'**
  String get signInEmailNotVerified;

  /// Action to resend the email verification code
  ///
  /// In en, this message translates to:
  /// **'Resend verification code'**
  String get resendVerificationCode;

  /// No description provided for @verifyEmailFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t verify your email. Check the code and try again.'**
  String get verifyEmailFailed;

  /// No description provided for @verifyEmailTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Email verification timed out. Please try again.'**
  String get verifyEmailTimedOut;

  /// No description provided for @verifyEmailNetworkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect. Check your connection and try again.'**
  String get verifyEmailNetworkFailed;

  /// No description provided for @verifyEmailResponseInvalid.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t verify the response. Please try again.'**
  String get verifyEmailResponseInvalid;

  /// No description provided for @resendVerificationAccepted.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent.'**
  String get resendVerificationAccepted;

  /// No description provided for @resendVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t resend the verification code. Please try again.'**
  String get resendVerificationFailed;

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

  /// No description provided for @recoveryCodeRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not request a recovery code. Please try again.'**
  String get recoveryCodeRequestFailed;

  /// No description provided for @recoveryCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is incorrect. Check it and try again.'**
  String get recoveryCodeInvalid;

  /// No description provided for @recoveryCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'That code has expired. Request a new code and try again.'**
  String get recoveryCodeExpired;

  /// No description provided for @recoveryOtpFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t verify this code. Please try again.'**
  String get recoveryOtpFailed;

  /// No description provided for @recoveryOtpTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Code verification timed out. Please try again.'**
  String get recoveryOtpTimedOut;

  /// No description provided for @recoveryOtpNetworkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to verify the code. Check your connection and try again.'**
  String get recoveryOtpNetworkFailed;

  /// No description provided for @recoveryOtpResponseInvalid.
  ///
  /// In en, this message translates to:
  /// **'The verification response was invalid. Please try again.'**
  String get recoveryOtpResponseInvalid;

  /// No description provided for @recoveryTicketExpired.
  ///
  /// In en, this message translates to:
  /// **'Your recovery session expired. Request a new code to continue.'**
  String get recoveryTicketExpired;

  /// No description provided for @passwordResetFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete the password reset. Check the recovery details and try again.'**
  String get passwordResetFailed;

  /// No description provided for @passwordResetUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm whether your password changed. Try signing in with your new password.'**
  String get passwordResetUnconfirmed;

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

  /// Dashboard greeting for the signed-in user
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String dashboardGreeting(String name);

  /// No description provided for @dashboardAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get dashboardAccount;

  /// No description provided for @dashboardRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get dashboardRole;

  /// No description provided for @dashboardOtherRole.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get dashboardOtherRole;

  /// No description provided for @customerHomeMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get customerHomeMenu;

  /// No description provided for @customerHomeMenuSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your atelier account'**
  String get customerHomeMenuSubtitle;

  /// No description provided for @customerHomeOpenMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get customerHomeOpenMenu;

  /// No description provided for @customerHomeOpenAccount.
  ///
  /// In en, this message translates to:
  /// **'Open account'**
  String get customerHomeOpenAccount;

  /// No description provided for @customerHomeClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get customerHomeClose;

  /// No description provided for @customerHomeEyebrow.
  ///
  /// In en, this message translates to:
  /// **'YOUR PERSONAL ATELIER'**
  String get customerHomeEyebrow;

  /// No description provided for @customerHomeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Your idea deserves to be worn.'**
  String get customerHomeHeroTitle;

  /// No description provided for @customerHomeHeroSupport.
  ///
  /// In en, this message translates to:
  /// **'Bring your vision to life with the right designer.'**
  String get customerHomeHeroSupport;

  /// No description provided for @customerHomeHero360.
  ///
  /// In en, this message translates to:
  /// **'360°'**
  String get customerHomeHero360;

  /// No description provided for @customerHomeStartDesign.
  ///
  /// In en, this message translates to:
  /// **'Start your design'**
  String get customerHomeStartDesign;

  /// No description provided for @customerHomeContinueTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue your project'**
  String get customerHomeContinueTitle;

  /// No description provided for @customerHomeContinueProjectName.
  ///
  /// In en, this message translates to:
  /// **'Olive linen shirt'**
  String get customerHomeContinueProjectName;

  /// No description provided for @customerHomeContinueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your 3D preview is ready'**
  String get customerHomeContinueSubtitle;

  /// No description provided for @customerHomeDesignersHeading.
  ///
  /// In en, this message translates to:
  /// **'Meet our designers'**
  String get customerHomeDesignersHeading;

  /// No description provided for @customerHomeViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get customerHomeViewAll;

  /// No description provided for @customerHomeDesignerLaila.
  ///
  /// In en, this message translates to:
  /// **'Laila Ahmed'**
  String get customerHomeDesignerLaila;

  /// No description provided for @customerHomeDesignerOmar.
  ///
  /// In en, this message translates to:
  /// **'Omar Salim'**
  String get customerHomeDesignerOmar;

  /// No description provided for @customerHomeDesignerNour.
  ///
  /// In en, this message translates to:
  /// **'Nour Khaled'**
  String get customerHomeDesignerNour;

  /// No description provided for @customerHomeDesignerLailaSpecialty.
  ///
  /// In en, this message translates to:
  /// **'Contemporary · Custom Wear'**
  String get customerHomeDesignerLailaSpecialty;

  /// No description provided for @customerHomeDesignerOmarSpecialty.
  ///
  /// In en, this message translates to:
  /// **'Tailoring · Menswear'**
  String get customerHomeDesignerOmarSpecialty;

  /// No description provided for @customerHomeDesignerNourSpecialty.
  ///
  /// In en, this message translates to:
  /// **'Bridal · Eveningwear'**
  String get customerHomeDesignerNourSpecialty;

  /// Review count shown on a designer card
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String customerHomeReviews(int count);

  /// No description provided for @customerHomePortfolioQuote.
  ///
  /// In en, this message translates to:
  /// **'Portfolio & quote'**
  String get customerHomePortfolioQuote;

  /// No description provided for @customerHomeViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get customerHomeViewProfile;

  /// No description provided for @customerHomeCategoriesHeading.
  ///
  /// In en, this message translates to:
  /// **'Explore your style'**
  String get customerHomeCategoriesHeading;

  /// No description provided for @customerHomeCategoryShirts.
  ///
  /// In en, this message translates to:
  /// **'Shirts'**
  String get customerHomeCategoryShirts;

  /// No description provided for @customerHomeCategoryDresses.
  ///
  /// In en, this message translates to:
  /// **'Dresses'**
  String get customerHomeCategoryDresses;

  /// No description provided for @customerHomeCategoryJackets.
  ///
  /// In en, this message translates to:
  /// **'Jackets'**
  String get customerHomeCategoryJackets;

  /// No description provided for @customerHomeCategoryAbayas.
  ///
  /// In en, this message translates to:
  /// **'Abayas'**
  String get customerHomeCategoryAbayas;

  /// No description provided for @customerHomeCategoryTrousers.
  ///
  /// In en, this message translates to:
  /// **'Trousers'**
  String get customerHomeCategoryTrousers;

  /// No description provided for @customerHomeEditorialHeading.
  ///
  /// In en, this message translates to:
  /// **'Made from imagination'**
  String get customerHomeEditorialHeading;

  /// No description provided for @customerHomeEditorialOliveTitle.
  ///
  /// In en, this message translates to:
  /// **'Sculpted in olive'**
  String get customerHomeEditorialOliveTitle;

  /// No description provided for @customerHomeEditorialTailoringTitle.
  ///
  /// In en, this message translates to:
  /// **'A new take on tailoring'**
  String get customerHomeEditorialTailoringTitle;

  /// Editorial credit line
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String customerHomeByDesigner(String name);

  /// No description provided for @customerHomeStepsHeading.
  ///
  /// In en, this message translates to:
  /// **'From idea to final stitch'**
  String get customerHomeStepsHeading;

  /// No description provided for @customerHomeStepDesigner.
  ///
  /// In en, this message translates to:
  /// **'Choose your designer'**
  String get customerHomeStepDesigner;

  /// No description provided for @customerHomeStepVision.
  ///
  /// In en, this message translates to:
  /// **'Define your vision'**
  String get customerHomeStepVision;

  /// No description provided for @customerHomeStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review in 3D'**
  String get customerHomeStepReview;

  /// No description provided for @customerHomeStepLife.
  ///
  /// In en, this message translates to:
  /// **'Bring it to life'**
  String get customerHomeStepLife;

  /// No description provided for @customerHomeClosingTitle.
  ///
  /// In en, this message translates to:
  /// **'Something entirely yours.'**
  String get customerHomeClosingTitle;

  /// No description provided for @customerHomeFindDesigner.
  ///
  /// In en, this message translates to:
  /// **'Find your designer'**
  String get customerHomeFindDesigner;

  /// No description provided for @customerHomeNavHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get customerHomeNavHome;

  /// No description provided for @customerHomeNavDesigners.
  ///
  /// In en, this message translates to:
  /// **'Designers'**
  String get customerHomeNavDesigners;

  /// No description provided for @customerHomeNavProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get customerHomeNavProjects;

  /// No description provided for @customerHomeNavInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get customerHomeNavInbox;

  /// No description provided for @customerHomeNavCreate.
  ///
  /// In en, this message translates to:
  /// **'Start a new design'**
  String get customerHomeNavCreate;

  /// No description provided for @customerHomeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get customerHomeAll;

  /// No description provided for @customerHomeWomenswear.
  ///
  /// In en, this message translates to:
  /// **'Womenswear'**
  String get customerHomeWomenswear;

  /// No description provided for @customerHomeMenswear.
  ///
  /// In en, this message translates to:
  /// **'Menswear'**
  String get customerHomeMenswear;

  /// No description provided for @customerHomeContemporary.
  ///
  /// In en, this message translates to:
  /// **'Contemporary'**
  String get customerHomeContemporary;

  /// No description provided for @customerHomeCustomWear.
  ///
  /// In en, this message translates to:
  /// **'Custom Wear'**
  String get customerHomeCustomWear;

  /// No description provided for @customerHomeTailoring.
  ///
  /// In en, this message translates to:
  /// **'Tailoring'**
  String get customerHomeTailoring;

  /// No description provided for @customerHomeNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No results yet'**
  String get customerHomeNoResultsTitle;

  /// No description provided for @customerHomeNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or filter.'**
  String get customerHomeNoResultsBody;

  /// No description provided for @customerHomeSearchDesigners.
  ///
  /// In en, this message translates to:
  /// **'Search by name or specialty'**
  String get customerHomeSearchDesigners;

  /// No description provided for @customerHomeClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get customerHomeClearSearch;

  /// No description provided for @customerHomeAllDesignersTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover Designers'**
  String get customerHomeAllDesignersTitle;

  /// No description provided for @customerHomeAllDesignersDescription.
  ///
  /// In en, this message translates to:
  /// **'Meet the ateliers shaping the NASIJ wardrobe. Search by name or specialty, or narrow the roster by style.'**
  String get customerHomeAllDesignersDescription;

  /// No description provided for @customerHomeExploreStylesTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore All Styles'**
  String get customerHomeExploreStylesTitle;

  /// No description provided for @customerHomeExploreStylesDescription.
  ///
  /// In en, this message translates to:
  /// **'A considered wardrobe starts with a silhouette. Browse every category and find the designers who bring it to life.'**
  String get customerHomeExploreStylesDescription;

  /// No description provided for @customerHomeGarmentExamples.
  ///
  /// In en, this message translates to:
  /// **'Garment examples'**
  String get customerHomeGarmentExamples;

  /// No description provided for @customerHomeDesignersForStyle.
  ///
  /// In en, this message translates to:
  /// **'Designers for this style'**
  String get customerHomeDesignersForStyle;

  /// No description provided for @customerHomeExploreDesigners.
  ///
  /// In en, this message translates to:
  /// **'Explore designers'**
  String get customerHomeExploreDesigners;

  /// No description provided for @customerHomeCategoryDescriptionShirts.
  ///
  /// In en, this message translates to:
  /// **'Crisp lines and soft linen, cut for everyday ease.'**
  String get customerHomeCategoryDescriptionShirts;

  /// No description provided for @customerHomeCategoryDescriptionDresses.
  ///
  /// In en, this message translates to:
  /// **'Fluid silhouettes that move between day and evening.'**
  String get customerHomeCategoryDescriptionDresses;

  /// No description provided for @customerHomeCategoryDescriptionJackets.
  ///
  /// In en, this message translates to:
  /// **'Structured shoulders, softened with considered detail.'**
  String get customerHomeCategoryDescriptionJackets;

  /// No description provided for @customerHomeCategoryDescriptionAbayas.
  ///
  /// In en, this message translates to:
  /// **'Layered modesty with a modern, editorial hand.'**
  String get customerHomeCategoryDescriptionAbayas;

  /// No description provided for @customerHomeCategoryDescriptionTrousers.
  ///
  /// In en, this message translates to:
  /// **'Precision pleating and generous, floor-skimming lines.'**
  String get customerHomeCategoryDescriptionTrousers;

  /// No description provided for @customerHomeStyleExampleShirts.
  ///
  /// In en, this message translates to:
  /// **'Relaxed linen shirt'**
  String get customerHomeStyleExampleShirts;

  /// No description provided for @customerHomeStyleExampleDresses.
  ///
  /// In en, this message translates to:
  /// **'Draped wrap dress'**
  String get customerHomeStyleExampleDresses;

  /// No description provided for @customerHomeStyleExampleJackets.
  ///
  /// In en, this message translates to:
  /// **'Sculpted blazer'**
  String get customerHomeStyleExampleJackets;

  /// No description provided for @customerHomeStyleExampleAbayas.
  ///
  /// In en, this message translates to:
  /// **'Layered abaya robe'**
  String get customerHomeStyleExampleAbayas;

  /// No description provided for @customerHomeStyleExampleTrousers.
  ///
  /// In en, this message translates to:
  /// **'Pleated wide-leg trousers'**
  String get customerHomeStyleExampleTrousers;

  /// No description provided for @customerHomeStyleExampleLinen.
  ///
  /// In en, this message translates to:
  /// **'Linen, reimagined'**
  String get customerHomeStyleExampleLinen;

  /// No description provided for @customerHomeStyleExampleWideLeg.
  ///
  /// In en, this message translates to:
  /// **'The wide-leg edit'**
  String get customerHomeStyleExampleWideLeg;

  /// No description provided for @customerHomeInspirationTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspiration Gallery'**
  String get customerHomeInspirationTitle;

  /// No description provided for @customerHomeInspirationDescription.
  ///
  /// In en, this message translates to:
  /// **'Editorial stories, quiet details, and the silhouettes our designers are exploring now.'**
  String get customerHomeInspirationDescription;

  /// No description provided for @customerHomeSaveInspiration.
  ///
  /// In en, this message translates to:
  /// **'Save inspiration'**
  String get customerHomeSaveInspiration;

  /// No description provided for @customerHomeSavedInspiration.
  ///
  /// In en, this message translates to:
  /// **'Saved to your inspiration'**
  String get customerHomeSavedInspiration;

  /// No description provided for @customerHomeInspirationSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get customerHomeInspirationSave;

  /// No description provided for @customerHomeInspirationSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get customerHomeInspirationSaved;

  /// No description provided for @customerHomeViewDesigner.
  ///
  /// In en, this message translates to:
  /// **'View designer'**
  String get customerHomeViewDesigner;

  /// No description provided for @customerHomeDesignerProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Designer profile'**
  String get customerHomeDesignerProfileTitle;

  /// No description provided for @customerHomeAboutDesigner.
  ///
  /// In en, this message translates to:
  /// **'About the atelier'**
  String get customerHomeAboutDesigner;

  /// No description provided for @customerHomeSpecialties.
  ///
  /// In en, this message translates to:
  /// **'Specialties'**
  String get customerHomeSpecialties;

  /// No description provided for @customerHomePortfolio.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get customerHomePortfolio;

  /// No description provided for @customerHomePortfolioQuoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Portfolio & quote'**
  String get customerHomePortfolioQuoteTitle;

  /// No description provided for @customerHomePortfolioQuoteDescription.
  ///
  /// In en, this message translates to:
  /// **'A closer look at the atelier\'s work and a starting point for your custom piece.'**
  String get customerHomePortfolioQuoteDescription;

  /// No description provided for @customerHomeQuoteEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get customerHomeQuoteEstimate;

  /// No description provided for @customerHomeQuoteEstimateValue.
  ///
  /// In en, this message translates to:
  /// **'Custom pricing after a design consultation.'**
  String get customerHomeQuoteEstimateValue;

  /// No description provided for @customerHomeLeadTime.
  ///
  /// In en, this message translates to:
  /// **'Typical lead time'**
  String get customerHomeLeadTime;

  /// No description provided for @customerHomeLeadTimeValue.
  ///
  /// In en, this message translates to:
  /// **'2–4 weeks'**
  String get customerHomeLeadTimeValue;

  /// No description provided for @customerHomeRequestQuote.
  ///
  /// In en, this message translates to:
  /// **'Request a quote'**
  String get customerHomeRequestQuote;

  /// No description provided for @customerHomeQuoteRequestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Quote request prepared'**
  String get customerHomeQuoteRequestedTitle;

  /// No description provided for @customerHomeQuoteRequestedBody.
  ///
  /// In en, this message translates to:
  /// **'Your request has been saved locally. A designer would continue the conversation from here.'**
  String get customerHomeQuoteRequestedBody;

  /// No description provided for @customerHomeDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get customerHomeDone;

  /// No description provided for @customerHomeEditorialLinenTitle.
  ///
  /// In en, this message translates to:
  /// **'Linen in motion'**
  String get customerHomeEditorialLinenTitle;

  /// No description provided for @customerHomeEditorialStructureTitle.
  ///
  /// In en, this message translates to:
  /// **'Structure and ease'**
  String get customerHomeEditorialStructureTitle;

  /// No description provided for @customerHomeEditorialEveningTitle.
  ///
  /// In en, this message translates to:
  /// **'Evening, softened'**
  String get customerHomeEditorialEveningTitle;

  /// No description provided for @customerHomeEditorialAtelierTitle.
  ///
  /// In en, this message translates to:
  /// **'Inside the atelier'**
  String get customerHomeEditorialAtelierTitle;

  /// No description provided for @customerHomeDesignerLailaBio.
  ///
  /// In en, this message translates to:
  /// **'Laila works between structured tailoring and fluid drape, building a wardrobe of quietly sculptural pieces. Her studio is known for olive tones, hand-finished seams, and pieces that move with the body.'**
  String get customerHomeDesignerLailaBio;

  /// No description provided for @customerHomeDesignerOmarBio.
  ///
  /// In en, this message translates to:
  /// **'Omar approaches menswear through precision and restraint. Each garment begins with proportion, then opens into generous, modern tailoring made to be worn for years.'**
  String get customerHomeDesignerOmarBio;

  /// No description provided for @customerHomeDesignerNourBio.
  ///
  /// In en, this message translates to:
  /// **'Nour designs for the moments after dark, pairing clean lines with softness. Her atelier focuses on eveningwear and bridal pieces with a modern, understated hand.'**
  String get customerHomeDesignerNourBio;

  /// No description provided for @customerHomeCityDubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai'**
  String get customerHomeCityDubai;

  /// No description provided for @customerHomeCityAmman.
  ///
  /// In en, this message translates to:
  /// **'Amman'**
  String get customerHomeCityAmman;

  /// No description provided for @customerHomeCityRiyadh.
  ///
  /// In en, this message translates to:
  /// **'Riyadh'**
  String get customerHomeCityRiyadh;

  /// Designer location line
  ///
  /// In en, this message translates to:
  /// **'Based in {city}'**
  String customerHomeBasedIn(String city);

  /// Accessibility label for a designer card
  ///
  /// In en, this message translates to:
  /// **'Open {name}\'s profile'**
  String customerHomeOpenDesignerProfile(String name);

  /// No description provided for @customerHomeOpenForRequests.
  ///
  /// In en, this message translates to:
  /// **'Open for requests'**
  String get customerHomeOpenForRequests;

  /// No description provided for @customerHomeAtCapacity.
  ///
  /// In en, this message translates to:
  /// **'At capacity'**
  String get customerHomeAtCapacity;

  /// Number of designs a designer has published
  ///
  /// In en, this message translates to:
  /// **'{count} designs'**
  String customerHomeDesignsCount(int count);

  /// No description provided for @customerHomeStatYears.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get customerHomeStatYears;

  /// No description provided for @customerHomeStatClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get customerHomeStatClients;

  /// No description provided for @customerHomeStatCollections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get customerHomeStatCollections;

  /// No description provided for @customerHomeStatAwards.
  ///
  /// In en, this message translates to:
  /// **'Awards'**
  String get customerHomeStatAwards;

  /// No description provided for @customerHomeFeatured3dPiece.
  ///
  /// In en, this message translates to:
  /// **'FEATURED 3D PIECE'**
  String get customerHomeFeatured3dPiece;

  /// No description provided for @customerHomePreview360Action.
  ///
  /// In en, this message translates to:
  /// **'360° preview'**
  String get customerHomePreview360Action;

  /// No description provided for @customerHomeDesignLanguage.
  ///
  /// In en, this message translates to:
  /// **'Design language'**
  String get customerHomeDesignLanguage;

  /// No description provided for @customerHomeHerSignature.
  ///
  /// In en, this message translates to:
  /// **'HER SIGNATURE'**
  String get customerHomeHerSignature;

  /// No description provided for @customerHomeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get customerHomeSeeAll;

  /// No description provided for @customerHomeClientLove.
  ///
  /// In en, this message translates to:
  /// **'Client love'**
  String get customerHomeClientLove;

  /// No description provided for @customerHomeReadReviews.
  ///
  /// In en, this message translates to:
  /// **'Read reviews'**
  String get customerHomeReadReviews;

  /// No description provided for @customerHomeVerifiedClient.
  ///
  /// In en, this message translates to:
  /// **'Verified client'**
  String get customerHomeVerifiedClient;

  /// Sample client review for a designer
  ///
  /// In en, this message translates to:
  /// **'{name} understood my idea and turned every detail into something I truly love.'**
  String customerHomeDesignerReviewQuote(String name);

  /// No description provided for @customerHomeDesignerReviewerNour.
  ///
  /// In en, this message translates to:
  /// **'Nour M.'**
  String get customerHomeDesignerReviewerNour;

  /// No description provided for @customerHomeDesignerReviewerSara.
  ///
  /// In en, this message translates to:
  /// **'Sara K.'**
  String get customerHomeDesignerReviewerSara;

  /// No description provided for @customerHomeDesignerReviewerHala.
  ///
  /// In en, this message translates to:
  /// **'Hala R.'**
  String get customerHomeDesignerReviewerHala;

  /// No description provided for @customerHomeDesignerFeaturedBlazer.
  ///
  /// In en, this message translates to:
  /// **'Tailored Blazer'**
  String get customerHomeDesignerFeaturedBlazer;

  /// No description provided for @customerHomeDesignerFeaturedTrousers.
  ///
  /// In en, this message translates to:
  /// **'Tailored Trousers'**
  String get customerHomeDesignerFeaturedTrousers;

  /// No description provided for @customerHomeDesignerFeaturedEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening Dress'**
  String get customerHomeDesignerFeaturedEvening;

  /// No description provided for @customerHomeSignatureMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get customerHomeSignatureMinimal;

  /// No description provided for @customerHomeSignatureElegant.
  ///
  /// In en, this message translates to:
  /// **'Elegant'**
  String get customerHomeSignatureElegant;

  /// No description provided for @customerHomeSignatureSculptural.
  ///
  /// In en, this message translates to:
  /// **'Sculptural'**
  String get customerHomeSignatureSculptural;

  /// No description provided for @customerHomeSignatureEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get customerHomeSignatureEvening;

  /// No description provided for @customerHomeAtelierEyebrow.
  ///
  /// In en, this message translates to:
  /// **'NASIJ · THE ATELIER'**
  String get customerHomeAtelierEyebrow;

  /// No description provided for @customerHomeAtelierHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your idea deserves to be worn.'**
  String get customerHomeAtelierHeadline;

  /// Atelier banner supporting line
  ///
  /// In en, this message translates to:
  /// **'Create something personal with {name}.'**
  String customerHomeAtelierSupport(String name);

  /// No description provided for @customerHomeStartADesign.
  ///
  /// In en, this message translates to:
  /// **'Start a design'**
  String get customerHomeStartADesign;

  /// No description provided for @customerHomeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get customerHomeNotifications;

  /// No description provided for @customerHomeSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get customerHomeSettings;

  /// No description provided for @customerHomeNotificationsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Notifications are coming soon.'**
  String get customerHomeNotificationsComingSoon;

  /// No description provided for @customerHomeSettingsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Settings are coming soon.'**
  String get customerHomeSettingsComingSoon;

  /// No description provided for @customerHomePreviewComingSoon.
  ///
  /// In en, this message translates to:
  /// **'360° preview is coming soon.'**
  String get customerHomePreviewComingSoon;

  /// No description provided for @customerHomeReviewsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Full reviews are coming soon.'**
  String get customerHomeReviewsComingSoon;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @jrWelcome.
  ///
  /// In en, this message translates to:
  /// **'What will you wear?'**
  String get jrWelcome;

  /// No description provided for @jrIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a piece, then find your style.'**
  String get jrIntro;

  /// No description provided for @jrBegin.
  ///
  /// In en, this message translates to:
  /// **'Where shall we start?'**
  String get jrBegin;

  /// No description provided for @jrEasy.
  ///
  /// In en, this message translates to:
  /// **'Choose what feels easiest. Your designer can help.'**
  String get jrEasy;

  /// No description provided for @jrDirect.
  ///
  /// In en, this message translates to:
  /// **'Choose a piece'**
  String get jrDirect;

  /// No description provided for @jrPhoto.
  ///
  /// In en, this message translates to:
  /// **'I have a photo'**
  String get jrPhoto;

  /// No description provided for @jrDiscover.
  ///
  /// In en, this message translates to:
  /// **'Help me discover'**
  String get jrDiscover;

  /// No description provided for @jrIdea.
  ///
  /// In en, this message translates to:
  /// **'Describe my idea'**
  String get jrIdea;

  /// No description provided for @jrDesigners.
  ///
  /// In en, this message translates to:
  /// **'Browse designers'**
  String get jrDesigners;

  /// No description provided for @jrNext.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get jrNext;

  /// No description provided for @jrStart.
  ///
  /// In en, this message translates to:
  /// **'Let’s begin'**
  String get jrStart;

  /// No description provided for @jrSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get jrSave;

  /// No description provided for @jrPiece.
  ///
  /// In en, this message translates to:
  /// **'Choose your piece'**
  String get jrPiece;

  /// No description provided for @jrBlazer.
  ///
  /// In en, this message translates to:
  /// **'Blazer'**
  String get jrBlazer;

  /// No description provided for @jrDress.
  ///
  /// In en, this message translates to:
  /// **'Dress'**
  String get jrDress;

  /// No description provided for @jrShirt.
  ///
  /// In en, this message translates to:
  /// **'Shirt'**
  String get jrShirt;

  /// No description provided for @jrStyle.
  ///
  /// In en, this message translates to:
  /// **'Find your style'**
  String get jrStyle;

  /// No description provided for @jrClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get jrClassic;

  /// No description provided for @jrRelaxed.
  ///
  /// In en, this message translates to:
  /// **'Relaxed'**
  String get jrRelaxed;

  /// No description provided for @jrMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get jrMinimal;

  /// No description provided for @jrBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get jrBold;

  /// No description provided for @jrElegant.
  ///
  /// In en, this message translates to:
  /// **'Elegant'**
  String get jrElegant;

  /// No description provided for @jrStreetwear.
  ///
  /// In en, this message translates to:
  /// **'Streetwear'**
  String get jrStreetwear;

  /// No description provided for @jrPreview.
  ///
  /// In en, this message translates to:
  /// **'Your starting look'**
  String get jrPreview;

  /// No description provided for @jrEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap any choice to change it.'**
  String get jrEdit;

  /// No description provided for @jrStudio.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get jrStudio;

  /// No description provided for @jrTools.
  ///
  /// In en, this message translates to:
  /// **'Try a tool below or leave the details to your designer.'**
  String get jrTools;

  /// No description provided for @jrColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get jrColor;

  /// No description provided for @jrFabric.
  ///
  /// In en, this message translates to:
  /// **'Fabric'**
  String get jrFabric;

  /// No description provided for @jrDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get jrDetails;

  /// No description provided for @jrExtras.
  ///
  /// In en, this message translates to:
  /// **'Extras'**
  String get jrExtras;

  /// No description provided for @jrDecide.
  ///
  /// In en, this message translates to:
  /// **'Let my designer decide'**
  String get jrDecide;

  /// No description provided for @jrFit.
  ///
  /// In en, this message translates to:
  /// **'How should it fit?'**
  String get jrFit;

  /// No description provided for @jrFitHint.
  ///
  /// In en, this message translates to:
  /// **'Use the blazer as a guide to the amount of room.'**
  String get jrFitHint;

  /// No description provided for @jrFitted.
  ///
  /// In en, this message translates to:
  /// **'Fitted'**
  String get jrFitted;

  /// No description provided for @jrRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get jrRegular;

  /// No description provided for @jrOversized.
  ///
  /// In en, this message translates to:
  /// **'Oversized'**
  String get jrOversized;

  /// No description provided for @jrSize.
  ///
  /// In en, this message translates to:
  /// **'What size should we use?'**
  String get jrSize;

  /// No description provided for @jrSavedSize.
  ///
  /// In en, this message translates to:
  /// **'Saved measurements'**
  String get jrSavedSize;

  /// No description provided for @jrGlobal.
  ///
  /// In en, this message translates to:
  /// **'Global size'**
  String get jrGlobal;

  /// No description provided for @jrGuided.
  ///
  /// In en, this message translates to:
  /// **'Guide me step by step'**
  String get jrGuided;

  /// No description provided for @jrLater.
  ///
  /// In en, this message translates to:
  /// **'Add later'**
  String get jrLater;

  /// No description provided for @jrBoard.
  ///
  /// In en, this message translates to:
  /// **'Your design board'**
  String get jrBoard;

  /// No description provided for @jrPreferences.
  ///
  /// In en, this message translates to:
  /// **'Final touches'**
  String get jrPreferences;

  /// No description provided for @jrOptional.
  ///
  /// In en, this message translates to:
  /// **'Set the details you care about. Skip the rest.'**
  String get jrOptional;

  /// No description provided for @jrConfirm.
  ///
  /// In en, this message translates to:
  /// **'Ready to send?'**
  String get jrConfirm;

  /// No description provided for @jrSend.
  ///
  /// In en, this message translates to:
  /// **'Send demo request'**
  String get jrSend;

  /// No description provided for @jrDemo.
  ///
  /// In en, this message translates to:
  /// **'Local demo only. Nothing is sent to a designer.'**
  String get jrDemo;

  /// No description provided for @jrSent.
  ///
  /// In en, this message translates to:
  /// **'Your brief is ready'**
  String get jrSent;

  /// No description provided for @jrTrack.
  ///
  /// In en, this message translates to:
  /// **'Track request'**
  String get jrTrack;

  /// No description provided for @jrSummary.
  ///
  /// In en, this message translates to:
  /// **'View request details'**
  String get jrSummary;

  /// No description provided for @jrClose.
  ///
  /// In en, this message translates to:
  /// **'Back to profile'**
  String get jrClose;

  /// No description provided for @jrDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get jrDraft;

  /// No description provided for @jrSession.
  ///
  /// In en, this message translates to:
  /// **'Available until you sign out or close the app.'**
  String get jrSession;

  /// No description provided for @jrResume.
  ///
  /// In en, this message translates to:
  /// **'Resume design'**
  String get jrResume;

  /// No description provided for @jrCapture.
  ///
  /// In en, this message translates to:
  /// **'Add inspiration'**
  String get jrCapture;

  /// No description provided for @jrSample.
  ///
  /// In en, this message translates to:
  /// **'Interactive sample · no camera, upload or microphone'**
  String get jrSample;

  /// No description provided for @jrLibrary.
  ///
  /// In en, this message translates to:
  /// **'Photo library'**
  String get jrLibrary;

  /// No description provided for @jrCamera.
  ///
  /// In en, this message translates to:
  /// **'Try camera'**
  String get jrCamera;

  /// No description provided for @jrSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved inspiration'**
  String get jrSaved;

  /// No description provided for @jrReference.
  ///
  /// In en, this message translates to:
  /// **'What caught your eye?'**
  String get jrReference;

  /// No description provided for @jrShape.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get jrShape;

  /// No description provided for @jrAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get jrAll;

  /// No description provided for @jrMatch.
  ///
  /// In en, this message translates to:
  /// **'Is this the right piece?'**
  String get jrMatch;

  /// No description provided for @jrDifferent.
  ///
  /// In en, this message translates to:
  /// **'Choose another piece'**
  String get jrDifferent;

  /// No description provided for @jrOccasion.
  ///
  /// In en, this message translates to:
  /// **'What’s the occasion?'**
  String get jrOccasion;

  /// No description provided for @jrEveryday.
  ///
  /// In en, this message translates to:
  /// **'Everyday'**
  String get jrEveryday;

  /// No description provided for @jrWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get jrWork;

  /// No description provided for @jrWedding.
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get jrWedding;

  /// No description provided for @jrParty.
  ///
  /// In en, this message translates to:
  /// **'Party'**
  String get jrParty;

  /// No description provided for @jrVacation.
  ///
  /// In en, this message translates to:
  /// **'Vacation'**
  String get jrVacation;

  /// No description provided for @jrOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get jrOther;

  /// No description provided for @jrSuggest.
  ///
  /// In en, this message translates to:
  /// **'A suggestion for you'**
  String get jrSuggest;

  /// No description provided for @jrWrite.
  ///
  /// In en, this message translates to:
  /// **'Write my idea'**
  String get jrWrite;

  /// No description provided for @jrRecord.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get jrRecord;

  /// No description provided for @jrListen.
  ///
  /// In en, this message translates to:
  /// **'Review sample'**
  String get jrListen;

  /// No description provided for @jrExample.
  ///
  /// In en, this message translates to:
  /// **'A light blazer with room for layering.'**
  String get jrExample;

  /// No description provided for @jrDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get jrDeadline;

  /// No description provided for @jrFlexible.
  ///
  /// In en, this message translates to:
  /// **'Flexible'**
  String get jrFlexible;

  /// No description provided for @jrWeek.
  ///
  /// In en, this message translates to:
  /// **'Within a week'**
  String get jrWeek;

  /// No description provided for @jrMonth.
  ///
  /// In en, this message translates to:
  /// **'Within a month'**
  String get jrMonth;

  /// No description provided for @jrDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get jrDate;

  /// No description provided for @jrBudget.
  ///
  /// In en, this message translates to:
  /// **'Your design budget'**
  String get jrBudget;

  /// No description provided for @jrCost.
  ///
  /// In en, this message translates to:
  /// **'Design only. Production is quoted separately.'**
  String get jrCost;

  /// No description provided for @jrQuotes.
  ///
  /// In en, this message translates to:
  /// **'Open to quotes'**
  String get jrQuotes;

  /// No description provided for @jrAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get jrAmount;

  /// No description provided for @jrNotes.
  ///
  /// In en, this message translates to:
  /// **'A final note'**
  String get jrNotes;

  /// No description provided for @jrLight.
  ///
  /// In en, this message translates to:
  /// **'Light fabric, please'**
  String get jrLight;

  /// No description provided for @jrLayers.
  ///
  /// In en, this message translates to:
  /// **'Room for layering'**
  String get jrLayers;

  /// No description provided for @jrNone.
  ///
  /// In en, this message translates to:
  /// **'No extra notes'**
  String get jrNone;

  /// No description provided for @jrMore.
  ///
  /// In en, this message translates to:
  /// **'More color ideas'**
  String get jrMore;

  /// No description provided for @jrOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get jrOlive;

  /// No description provided for @jrSand.
  ///
  /// In en, this message translates to:
  /// **'Sand'**
  String get jrSand;

  /// No description provided for @jrRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get jrRose;

  /// No description provided for @jrMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get jrMidnight;

  /// No description provided for @jrIvory.
  ///
  /// In en, this message translates to:
  /// **'Ivory'**
  String get jrIvory;

  /// No description provided for @jrSage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get jrSage;

  /// No description provided for @jrTerra.
  ///
  /// In en, this message translates to:
  /// **'Terracotta'**
  String get jrTerra;

  /// No description provided for @jrBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get jrBlack;

  /// No description provided for @jrFeel.
  ///
  /// In en, this message translates to:
  /// **'How should it feel?'**
  String get jrFeel;

  /// No description provided for @jrSoft.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get jrSoft;

  /// No description provided for @jrWarm.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get jrWarm;

  /// No description provided for @jrBreathable.
  ///
  /// In en, this message translates to:
  /// **'Breathable'**
  String get jrBreathable;

  /// No description provided for @jrStructured.
  ///
  /// In en, this message translates to:
  /// **'Structured'**
  String get jrStructured;

  /// No description provided for @jrMaterial.
  ///
  /// In en, this message translates to:
  /// **'I know the fabric I want'**
  String get jrMaterial;

  /// No description provided for @jrLinen.
  ///
  /// In en, this message translates to:
  /// **'Linen'**
  String get jrLinen;

  /// No description provided for @jrCotton.
  ///
  /// In en, this message translates to:
  /// **'Cotton'**
  String get jrCotton;

  /// No description provided for @jrWool.
  ///
  /// In en, this message translates to:
  /// **'Wool'**
  String get jrWool;

  /// No description provided for @jrSilk.
  ///
  /// In en, this message translates to:
  /// **'Silk'**
  String get jrSilk;

  /// No description provided for @jrPocket.
  ///
  /// In en, this message translates to:
  /// **'Pockets'**
  String get jrPocket;

  /// No description provided for @jrSleeve.
  ///
  /// In en, this message translates to:
  /// **'Sleeves'**
  String get jrSleeve;

  /// No description provided for @jrCollar.
  ///
  /// In en, this message translates to:
  /// **'Collar'**
  String get jrCollar;

  /// No description provided for @jrButtons.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get jrButtons;

  /// No description provided for @jrLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get jrLength;

  /// No description provided for @jrBackside.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get jrBackside;

  /// No description provided for @jrFlap.
  ///
  /// In en, this message translates to:
  /// **'Flap pockets'**
  String get jrFlap;

  /// No description provided for @jrPatch.
  ///
  /// In en, this message translates to:
  /// **'Patch pockets'**
  String get jrPatch;

  /// No description provided for @jrHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get jrHidden;

  /// No description provided for @jrShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get jrShort;

  /// No description provided for @jrElbow.
  ///
  /// In en, this message translates to:
  /// **'Elbow length'**
  String get jrElbow;

  /// No description provided for @jrFull.
  ///
  /// In en, this message translates to:
  /// **'Full length'**
  String get jrFull;

  /// No description provided for @jrWide.
  ///
  /// In en, this message translates to:
  /// **'Wide lapels'**
  String get jrWide;

  /// No description provided for @jrOpen.
  ///
  /// In en, this message translates to:
  /// **'No collar'**
  String get jrOpen;

  /// No description provided for @jrMatching.
  ///
  /// In en, this message translates to:
  /// **'Matching'**
  String get jrMatching;

  /// No description provided for @jrGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get jrGold;

  /// No description provided for @jrContrast.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get jrContrast;

  /// No description provided for @jrStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get jrStandard;

  /// No description provided for @jrLong.
  ///
  /// In en, this message translates to:
  /// **'Longer'**
  String get jrLong;

  /// No description provided for @jrPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get jrPlain;

  /// No description provided for @jrPleated.
  ///
  /// In en, this message translates to:
  /// **'Pleated'**
  String get jrPleated;

  /// No description provided for @jrVented.
  ///
  /// In en, this message translates to:
  /// **'Vented'**
  String get jrVented;

  /// No description provided for @jrLogo.
  ///
  /// In en, this message translates to:
  /// **'Sample logo'**
  String get jrLogo;

  /// No description provided for @jrInitials.
  ///
  /// In en, this message translates to:
  /// **'Initials'**
  String get jrInitials;

  /// No description provided for @jrEmbroidery.
  ///
  /// In en, this message translates to:
  /// **'Embroidery'**
  String get jrEmbroidery;

  /// No description provided for @jrPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get jrPrint;

  /// No description provided for @jrPlace.
  ///
  /// In en, this message translates to:
  /// **'Choose placement'**
  String get jrPlace;

  /// No description provided for @jrLeft.
  ///
  /// In en, this message translates to:
  /// **'Left chest'**
  String get jrLeft;

  /// No description provided for @jrRight.
  ///
  /// In en, this message translates to:
  /// **'Right sleeve'**
  String get jrRight;

  /// No description provided for @jrUpper.
  ///
  /// In en, this message translates to:
  /// **'Upper back'**
  String get jrUpper;

  /// No description provided for @jrHem.
  ///
  /// In en, this message translates to:
  /// **'Hem'**
  String get jrHem;

  /// No description provided for @jrVerify.
  ///
  /// In en, this message translates to:
  /// **'Check measurements'**
  String get jrVerify;

  /// No description provided for @jrCm.
  ///
  /// In en, this message translates to:
  /// **'Sample values in cm. Adjust to your measurements.'**
  String get jrCm;

  /// No description provided for @jrChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get jrChest;

  /// No description provided for @jrWaist.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get jrWaist;

  /// No description provided for @jrShoulder.
  ///
  /// In en, this message translates to:
  /// **'Shoulder width'**
  String get jrShoulder;

  /// No description provided for @jrArm.
  ///
  /// In en, this message translates to:
  /// **'Sleeve length'**
  String get jrArm;

  /// No description provided for @jrHips.
  ///
  /// In en, this message translates to:
  /// **'Hips'**
  String get jrHips;

  /// No description provided for @jrHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get jrHeight;

  /// No description provided for @jrChestTip.
  ///
  /// In en, this message translates to:
  /// **'Wrap the tape around the fullest part of your chest.'**
  String get jrChestTip;

  /// No description provided for @jrWaistTip.
  ///
  /// In en, this message translates to:
  /// **'Measure around your natural waist.'**
  String get jrWaistTip;

  /// No description provided for @jrShoulderTip.
  ///
  /// In en, this message translates to:
  /// **'Measure between shoulder tips across your back.'**
  String get jrShoulderTip;

  /// No description provided for @jrArmTip.
  ///
  /// In en, this message translates to:
  /// **'Measure from shoulder tip to wrist.'**
  String get jrArmTip;

  /// No description provided for @jrHipsTip.
  ///
  /// In en, this message translates to:
  /// **'Measure around the fullest part of your hips.'**
  String get jrHipsTip;

  /// No description provided for @jrHeightTip.
  ///
  /// In en, this message translates to:
  /// **'Stand straight and measure from floor to crown.'**
  String get jrHeightTip;

  /// No description provided for @jrFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish later'**
  String get jrFinish;

  /// No description provided for @jrDesigner.
  ///
  /// In en, this message translates to:
  /// **'Designer'**
  String get jrDesigner;

  /// No description provided for @jrLaila.
  ///
  /// In en, this message translates to:
  /// **'Laila Ahmed'**
  String get jrLaila;

  /// No description provided for @jrOmar.
  ///
  /// In en, this message translates to:
  /// **'Omar Salim'**
  String get jrOmar;

  /// No description provided for @jrNour.
  ///
  /// In en, this message translates to:
  /// **'Nour'**
  String get jrNour;

  /// No description provided for @jrReview.
  ///
  /// In en, this message translates to:
  /// **'Review my brief'**
  String get jrReview;

  /// No description provided for @jrAtelier.
  ///
  /// In en, this message translates to:
  /// **'THE ATELIER   /   01'**
  String get jrAtelier;

  /// No description provided for @jrBy.
  ///
  /// In en, this message translates to:
  /// **'Designing with'**
  String get jrBy;

  /// No description provided for @jrLaunch.
  ///
  /// In en, this message translates to:
  /// **'Start your design'**
  String get jrLaunch;

  /// No description provided for @jrStartHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose what feels easiest. @ can help.'**
  String get jrStartHelp;

  /// No description provided for @jrDirectHelp.
  ///
  /// In en, this message translates to:
  /// **'Explore three silhouettes.'**
  String get jrDirectHelp;

  /// No description provided for @jrPhotoHelp.
  ///
  /// In en, this message translates to:
  /// **'Show us what caught your eye.'**
  String get jrPhotoHelp;

  /// No description provided for @jrDiscoverHelp.
  ///
  /// In en, this message translates to:
  /// **'Start with the occasion.'**
  String get jrDiscoverHelp;

  /// No description provided for @jrIdeaHelp.
  ///
  /// In en, this message translates to:
  /// **'Write a note or record it.'**
  String get jrIdeaHelp;

  /// No description provided for @jrPiecesHelp.
  ///
  /// In en, this message translates to:
  /// **'Swipe the piece or tap a side to browse.'**
  String get jrPiecesHelp;

  /// No description provided for @jrTailored.
  ///
  /// In en, this message translates to:
  /// **'Tailored blazer'**
  String get jrTailored;

  /// No description provided for @jrFlowing.
  ///
  /// In en, this message translates to:
  /// **'Flowing dress'**
  String get jrFlowing;

  /// No description provided for @jrDaily.
  ///
  /// In en, this message translates to:
  /// **'Everyday shirt'**
  String get jrDaily;

  /// No description provided for @jrBlazerHelp.
  ///
  /// In en, this message translates to:
  /// **'A sharp silhouette with a defined waist.'**
  String get jrBlazerHelp;

  /// No description provided for @jrDressHelp.
  ///
  /// In en, this message translates to:
  /// **'A full skirt with room to move.'**
  String get jrDressHelp;

  /// No description provided for @jrShirtHelp.
  ///
  /// In en, this message translates to:
  /// **'An easy layer for everyday wear.'**
  String get jrShirtHelp;

  /// No description provided for @jrPickPiece.
  ///
  /// In en, this message translates to:
  /// **'Choose this @'**
  String get jrPickPiece;

  /// No description provided for @jrStyleHelp.
  ///
  /// In en, this message translates to:
  /// **'Swipe through the looks. Pick one you love.'**
  String get jrStyleHelp;

  /// No description provided for @jrPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get jrPrevious;

  /// No description provided for @jrNextLook.
  ///
  /// In en, this message translates to:
  /// **'Next look'**
  String get jrNextLook;

  /// No description provided for @jrChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose @'**
  String get jrChoose;

  /// No description provided for @jrFirst.
  ///
  /// In en, this message translates to:
  /// **'YOUR FIRST PICKS'**
  String get jrFirst;

  /// No description provided for @jrPoint.
  ///
  /// In en, this message translates to:
  /// **'Your starting point'**
  String get jrPoint;

  /// No description provided for @jrPointHelp.
  ///
  /// In en, this message translates to:
  /// **'Two choices for @ to build on.'**
  String get jrPointHelp;

  /// No description provided for @jrPieceLabel.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get jrPieceLabel;

  /// No description provided for @jrStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get jrStyleLabel;

  /// No description provided for @jrPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personalize my piece'**
  String get jrPersonal;

  /// No description provided for @jrBrief.
  ///
  /// In en, this message translates to:
  /// **'Brief'**
  String get jrBrief;

  /// No description provided for @jrColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get jrColors;

  /// No description provided for @jrUnset.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get jrUnset;

  /// No description provided for @jrEmpty.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get jrEmpty;

  /// No description provided for @jrFitLabel.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get jrFitLabel;

  /// No description provided for @jrSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get jrSizeLabel;

  /// No description provided for @jrStudioHelp.
  ///
  /// In en, this message translates to:
  /// **'Try a tool below or leave the details to @.'**
  String get jrStudioHelp;

  /// No description provided for @jrChooseFit.
  ///
  /// In en, this message translates to:
  /// **'Choose your fit'**
  String get jrChooseFit;

  /// No description provided for @jrLeave.
  ///
  /// In en, this message translates to:
  /// **'Let @ decide'**
  String get jrLeave;

  /// No description provided for @jrSizeHelp.
  ///
  /// In en, this message translates to:
  /// **'You can always confirm it with your designer.'**
  String get jrSizeHelp;

  /// No description provided for @jrSavedSizeHelp.
  ///
  /// In en, this message translates to:
  /// **'Review your profile.'**
  String get jrSavedSizeHelp;

  /// No description provided for @jrGlobalHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose XS through XXL.'**
  String get jrGlobalHelp;

  /// No description provided for @jrGuidedHelp.
  ///
  /// In en, this message translates to:
  /// **'A tape measure is all you need.'**
  String get jrGuidedHelp;

  /// No description provided for @jrLaterBrief.
  ///
  /// In en, this message translates to:
  /// **'Add later · go to my brief'**
  String get jrLaterBrief;

  /// No description provided for @jrExtra.
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get jrExtra;

  /// No description provided for @jrLaterLabel.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get jrLaterLabel;

  /// No description provided for @jrReviewDetails.
  ///
  /// In en, this message translates to:
  /// **'Review details'**
  String get jrReviewDetails;

  /// No description provided for @jrInspire.
  ///
  /// In en, this message translates to:
  /// **'Inspiration'**
  String get jrInspire;

  /// No description provided for @jrAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get jrAny;

  /// No description provided for @jrOccasionLabel.
  ///
  /// In en, this message translates to:
  /// **'Occasion'**
  String get jrOccasionLabel;

  /// No description provided for @jrMoney.
  ///
  /// In en, this message translates to:
  /// **'Budget · EGP'**
  String get jrMoney;

  /// No description provided for @jrNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get jrNote;

  /// No description provided for @jrReviewDesigner.
  ///
  /// In en, this message translates to:
  /// **'Review with designer'**
  String get jrReviewDesigner;

  /// No description provided for @jrPrototype.
  ///
  /// In en, this message translates to:
  /// **'Prototype preview · No real request is sent.'**
  String get jrPrototype;

  /// No description provided for @jrSending.
  ///
  /// In en, this message translates to:
  /// **'Sending your idea…'**
  String get jrSending;

  /// No description provided for @jrSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Your idea is on its way'**
  String get jrSentTitle;

  /// No description provided for @jrWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a reply'**
  String get jrWaiting;

  /// No description provided for @jrReturnProfile.
  ///
  /// In en, this message translates to:
  /// **'Back to @'**
  String get jrReturnProfile;

  /// No description provided for @jrAnother.
  ///
  /// In en, this message translates to:
  /// **'Try another look'**
  String get jrAnother;

  /// No description provided for @jrChooseColor.
  ///
  /// In en, this message translates to:
  /// **'Choose a color'**
  String get jrChooseColor;

  /// No description provided for @jrColorHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose a swatch for your brief.'**
  String get jrColorHelp;

  /// No description provided for @jrFinishTool.
  ///
  /// In en, this message translates to:
  /// **'Done with details'**
  String get jrFinishTool;

  /// No description provided for @jrTrySage.
  ///
  /// In en, this message translates to:
  /// **'Surprise me · try sage'**
  String get jrTrySage;

  /// No description provided for @jrFeelHelp.
  ///
  /// In en, this message translates to:
  /// **'Start with comfort. Your designer can advise on fabrics.'**
  String get jrFeelHelp;

  /// No description provided for @jrExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore details'**
  String get jrExplore;

  /// No description provided for @jrTapPoint.
  ///
  /// In en, this message translates to:
  /// **'Tap a point to explore your options.'**
  String get jrTapPoint;

  /// No description provided for @jrTouches.
  ///
  /// In en, this message translates to:
  /// **'Personal touches'**
  String get jrTouches;

  /// No description provided for @jrPersonalHelp.
  ///
  /// In en, this message translates to:
  /// **'Add a personal detail if you like.'**
  String get jrPersonalHelp;

  /// No description provided for @jrUsual.
  ///
  /// In en, this message translates to:
  /// **'Your usual size'**
  String get jrUsual;

  /// No description provided for @jrUsualHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose the label you wear most often.'**
  String get jrUsualHelp;

  /// No description provided for @jrMeasure.
  ///
  /// In en, this message translates to:
  /// **'MEASUREMENT'**
  String get jrMeasure;

  /// No description provided for @jrMeasureNext.
  ///
  /// In en, this message translates to:
  /// **'Next measurement'**
  String get jrMeasureNext;

  /// No description provided for @jrDeadlineTitle.
  ///
  /// In en, this message translates to:
  /// **'When do you need it?'**
  String get jrDeadlineTitle;

  /// No description provided for @jrChooseHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose a preference or go back.'**
  String get jrChooseHelp;

  /// No description provided for @jrSkipPieces.
  ///
  /// In en, this message translates to:
  /// **'Skip to pieces'**
  String get jrSkipPieces;

  /// No description provided for @jrBring.
  ///
  /// In en, this message translates to:
  /// **'Bring a reference'**
  String get jrBring;

  /// No description provided for @jrReferenceHelp.
  ///
  /// In en, this message translates to:
  /// **'Start with one image. You can add notes later.'**
  String get jrReferenceHelp;

  /// No description provided for @jrClosest.
  ///
  /// In en, this message translates to:
  /// **'Pick the closest match.'**
  String get jrClosest;

  /// No description provided for @jrTell.
  ///
  /// In en, this message translates to:
  /// **'Tell us your idea'**
  String get jrTell;

  /// No description provided for @jrFew.
  ///
  /// In en, this message translates to:
  /// **'A few words are enough.'**
  String get jrFew;

  /// No description provided for @jrSource.
  ///
  /// In en, this message translates to:
  /// **'Change source'**
  String get jrSource;

  /// No description provided for @jrUsePhoto.
  ///
  /// In en, this message translates to:
  /// **'Use this photo'**
  String get jrUsePhoto;

  /// No description provided for @jrAttention.
  ///
  /// In en, this message translates to:
  /// **'Choose the detail you want your designer to notice.'**
  String get jrAttention;

  /// No description provided for @jrOption.
  ///
  /// In en, this message translates to:
  /// **'Select a preference for your designer.'**
  String get jrOption;

  /// No description provided for @jrPocketsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pocket style'**
  String get jrPocketsTitle;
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
