import 'package:nasij/l10n/app_localizations.dart';

import 'registration_api_client.dart';

/// Maps backend registration failures to actionable, localized copy.
///
/// The backend returns English validation text. We never display it verbatim;
/// the field name chooses a local message instead.
class RegistrationErrorMessages {
  const RegistrationErrorMessages._();

  static String general(RegistrationApiException error, AppLocalizations l10n) {
    if (error.isDuplicateEmail) return l10n.registrationEmailConflict;
    if (error.isDuplicatePhone) return l10n.registrationPhoneConflict;
    return switch (error.kind) {
      RegistrationFailureKind.conflict => l10n.registrationConflict,
      RegistrationFailureKind.validationError => l10n.registrationFailed,
      RegistrationFailureKind.unauthorized => l10n.registrationUnauthorized,
      RegistrationFailureKind.server => l10n.registrationServerError,
      RegistrationFailureKind.network => l10n.registrationNetworkFailed,
      RegistrationFailureKind.timeout => l10n.registrationTimedOut,
      RegistrationFailureKind.unreadableResponse =>
        l10n.registrationResponseInvalid,
      RegistrationFailureKind.request => l10n.registrationFailed,
    };
  }

  static List<String> fieldMessages(
    RegistrationApiException error,
    AppLocalizations l10n,
  ) {
    final messages = <String>[];
    for (final fieldError in error.fieldErrors) {
      final message = fieldMessage(fieldError, l10n);
      if (message != null && !messages.contains(message)) {
        messages.add(message);
      }
    }
    return messages;
  }

  static bool hasField(
    RegistrationApiException error,
    Set<String> normalizedFields,
  ) {
    return error.fieldErrors.any(
      (fieldError) => normalizedFields.contains(fieldError.normalizedField),
    );
  }

  static String? fieldMessage(
    RegistrationFieldError error,
    AppLocalizations l10n,
  ) {
    final text = error.messages.join(' ').toLowerCase();
    switch (error.normalizedField) {
      case 'specialization':
        if (_isLength(text)) return l10n.specializationTooLong;
        return _isRequired(text)
            ? l10n.specializationRequired
            : l10n.specializationTooLong;
      case 'bio':
        return l10n.bioTooLong;
      case 'experienceyears':
        return _isRequired(text)
            ? l10n.experienceYearsRequired
            : l10n.experienceYearsInvalid;
      case 'factoryname':
        if (_isLength(text)) return l10n.factoryNameTooLong;
        return _isRequired(text)
            ? l10n.factoryNameRequired
            : l10n.factoryNameTooLong;
      case 'country':
        if (_isLength(text)) return l10n.countryTooLong;
        return _isRequired(text) ? l10n.countryRequired : l10n.countryTooLong;
      case 'city':
        if (_isLength(text)) return l10n.cityTooLong;
        return _isRequired(text) ? l10n.cityRequired : l10n.cityTooLong;
      case 'address':
        return l10n.addressTooLong;
      case 'productioncapacitypermonth':
        return _isRequired(text)
            ? l10n.productionCapacityRequired
            : l10n.productionCapacityInvalid;
      case 'name':
        return l10n.registrationNameTooLong;
      case 'email':
        return l10n.emailInvalid;
      case 'password':
        if (text.contains('uppercase')) return l10n.passwordNeedsUppercase;
        if (text.contains('lowercase')) return l10n.passwordNeedsLowercase;
        if (text.contains('digit')) return l10n.passwordNeedsDigit;
        if (text.contains('special')) return l10n.passwordNeedsSpecial;
        if (text.contains('at least')) return l10n.passwordTooShort;
        if (text.contains('fewer')) return l10n.passwordTooLong;
        return l10n.passwordRequirements;
      case 'confirmpassword':
        return l10n.passwordsDoNotMatch;
      case 'customertype':
        return l10n.registrationCustomerTypeRequired;
      default:
        return null;
    }
  }

  static bool _isRequired(String text) {
    return text.contains('must not be empty') ||
        text.contains('required') ||
        text.contains('must not be null');
  }

  static bool _isLength(String text) {
    return text.contains('length') ||
        text.contains('characters or fewer') ||
        text.contains('characters or more');
  }
}
